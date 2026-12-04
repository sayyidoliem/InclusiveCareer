import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inclusive_career/app.dart';
import 'package:inclusive_career/data/job_repository.dart';
import 'package:inclusive_career/data/sample_jobs.dart';
import 'package:inclusive_career/models/company.dart';
import 'package:inclusive_career/models/disability.dart';
import 'package:inclusive_career/models/facility.dart';
import 'package:inclusive_career/models/job.dart';
import 'package:inclusive_career/models/location_report.dart';
import 'package:inclusive_career/models/saved_job_search.dart';
import 'package:inclusive_career/state/accessibility_controller.dart';
import 'package:inclusive_career/state/job_catalog.dart';
import 'package:inclusive_career/state/user_data_controller.dart';
import 'package:inclusive_career/theme/app_theme.dart';
import 'package:inclusive_career/utils/job_compatibility.dart';
import 'package:inclusive_career/utils/application_email.dart';
import 'package:inclusive_career/utils/job_filter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Memasang aplikasi dengan ukuran layar ponsel dan data kosong.
Future<void> _pumpApp(
  WidgetTester tester, {
  SavedJobSearch? savedSearch,
}) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({
    if (savedSearch != null)
      'userData.savedJobSearch': jsonEncode(savedSearch.toJson()),
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccessibilityController(prefs)),
        ChangeNotifierProvider(create: (_) => UserDataController(prefs)),
        ChangeNotifierProvider(
          create: (_) => JobCatalog(const SampleJobRepository())..load(),
        ),
      ],
      child: const InclusiveCareerApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pencari kerja'));
  await tester.pumpAndSettle();
}

Future<void> _scrollToEnd(WidgetTester tester, String listKey) async {
  final scrollable = find
      .descendant(
        of: find.byKey(ValueKey(listKey)),
        matching: find.byType(Scrollable),
      )
      .first;
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(state.position.maxScrollExtent);
  await tester.pumpAndSettle();
}

/// Menggulir target ke area tengah layar agar tidak tertutup bottom bar.
Future<void> _tapAboveBottomBar(WidgetTester tester, Finder target) async {
  Scrollable.ensureVisible(tester.element(target), alignment: 0.3);
  await tester.pumpAndSettle();
  await tester.tap(target);
}

void main() {
  // google_fonts mencoba fetch font via HTTP saat runtime.
  // Di environment test, semua HTTP request diblokir (status 400).
  // Gunakan helper untuk nonaktifkan google_fonts dan pakai system font fallback.
  setUpAll(() => disableGoogleFontsInTests());

  test('teks tebal aman untuk gaya teks tanpa bobot bawaan', () {
    final theme = buildAppTheme(const AccessibilitySettings(boldText: true));

    expect(theme.textTheme.bodyMedium?.fontWeight, FontWeight.w700);
  });

  group('logika filter dan kecocokan', () {
    test('filter jenis disabilitas dan cara kerja', () {
      final result = filterJobs(
        sampleJobs,
        disabilities: {DisabilityType.visual},
        workArrangements: {'Jarak jauh'},
      );
      expect(result.map((job) => job.id), ['job-001', 'job-006']);
    });

    test('kecocokan menjelaskan kebutuhan yang belum terpenuhi', () {
      final hotel = sampleJobs.firstWhere((job) => job.id == 'job-005');
      final result = evaluateJobCompatibility(
        hotel,
        disabilities: {DisabilityType.hearing},
        facilities: {Facility.signLanguage, Facility.remoteWork},
      );
      expect(result.score, 67);
      expect(result.label, 'Sebagian sesuai');
      expect(result.missingItems, isEmpty);
      expect(result.unknownItems, ['Kerja jarak jauh belum diketahui']);
    });

    test('kebutuhan yang belum dicantumkan tidak dianggap tidak tersedia', () {
      final hotel = sampleJobs.firstWhere((job) => job.id == 'job-005');
      final result = evaluateJobCompatibility(
        hotel,
        disabilities: {DisabilityType.visual},
        facilities: {Facility.remoteWork},
      );
      expect(result.label, 'Informasi belum cukup');
      expect(result.unknownItems, hasLength(2));
    });

    test('kebutuhan yang diketahui tidak tersedia ditandai belum sesuai', () {
      final job = Job(
        id: 'known-gap',
        title: 'Pekerjaan contoh',
        company: 'Perusahaan contoh',
        location: 'Jakarta',
        employmentType: 'Penuh waktu',
        salaryText: 'Rp5 juta per bulan',
        description: 'Contoh',
        requirements: const [],
        facilities: const {},
        accessibilityNote: 'Contoh',
        unsupportedDisabilities: {DisabilityType.visual},
        unavailableFacilities: {Facility.ramp},
      );
      final result = evaluateJobCompatibility(
        job,
        disabilities: {DisabilityType.visual},
        facilities: {Facility.ramp},
      );

      expect(result.label, 'Belum sesuai');
      expect(result.missingItems, hasLength(2));
      expect(result.unknownItems, isEmpty);
    });

    test(
      'filter fasilitas hanya menampilkan lowongan dengan semua pilihan',
      () {
        final result = filterJobs(
          sampleJobs,
          facilities: {Facility.signLanguage},
        );
        expect(result.map((job) => job.id), ['job-005']);
      },
    );

    test('filter gaji menolak gaji per proyek dan nominal di bawah batas', () {
      final result = filterJobs(sampleJobs, minimumSalaryRupiah: 4000000);
      expect(result.map((job) => job.id), ['job-001', 'job-003', 'job-006']);
    });

    test(
      'filter rute tidak menganggap data akses yang belum diketahui cocok',
      () {
        final result = filterJobs(
          sampleJobs,
          wheelchairAccessibleOnly: true,
          nearPublicTransportOnly: true,
        );
        expect(result.map((job) => job.id), ['job-002', 'job-003', 'job-005']);
      },
    );

    test(
      'pencarian tersimpan dapat dipulihkan dari penyimpanan lokal',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final search = SavedJobSearch(
          query: 'customer service',
          facilities: {Facility.screenReaderFriendly},
          disabilities: {DisabilityType.visual},
          workArrangements: {'Jarak jauh'},
          employmentTypes: {'Penuh waktu'},
          onlyVerified: true,
          onlyProfileMatch: false,
          minimumSalaryRupiah: 4500000,
          educationRequirements: {'SMA/SMK atau sederajat.'},
          experienceRequirements: {'Tidak wajib memiliki pengalaman kerja.'},
          wheelchairAccessibleOnly: true,
          stairsFreeOnly: true,
          nearPublicTransportOnly: true,
        );

        await UserDataController(prefs).saveJobSearch(search);
        final restored = UserDataController(prefs).savedJobSearch;

        expect(restored?.query, 'customer service');
        expect(restored?.facilities, {Facility.screenReaderFriendly});
        expect(restored?.disabilities, {DisabilityType.visual});
        expect(restored?.workArrangements, {'Jarak jauh'});
        expect(restored?.employmentTypes, {'Penuh waktu'});
        expect(restored?.onlyVerified, isTrue);
        expect(restored?.minimumSalaryRupiah, 4500000);
        expect(restored?.educationRequirements, {'SMA/SMK atau sederajat.'});
        expect(restored?.experienceRequirements, {
          'Tidak wajib memiliki pengalaman kerja.',
        });
        expect(restored?.wheelchairAccessibleOnly, isTrue);
        expect(restored?.stairsFreeOnly, isTrue);
        expect(restored?.nearPublicTransportOnly, isTrue);
      },
    );

    test('titik awal perjalanan disimpan dan dipulihkan', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = UserDataController(prefs);

      await controller.saveTravelOrigin('Stasiun Bandung');

      expect(UserDataController(prefs).travelOrigin, 'Stasiun Bandung');
    });

    test('laporan lokasi dapat disimpan dan dipulihkan', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = UserDataController(prefs);
      final report = LocationReport(
        jobId: 'job-002',
        wheelchairFriendly: true,
        stairsFree: false,
        facilities: {Facility.ramp, Facility.accessibleToilet},
        photosByArea: const {'Pintu masuk': '/local/entry.jpg'},
        comment: 'Jalur masuk rata dan dapat dilewati.',
        reportedAt: DateTime(2026, 2, 1),
      );

      expect(await controller.addLocationReport(report), isTrue);
      final restored = UserDataController(
        prefs,
      ).locationReportsForJob('job-002');

      expect(restored, hasLength(1));
      expect(restored.single.wheelchairFriendly, isTrue);
      expect(restored.single.stairsFree, isFalse);
      expect(restored.single.facilities, {
        Facility.ramp,
        Facility.accessibleToilet,
      });
      expect(restored.single.photosByArea, {'Pintu masuk': '/local/entry.jpg'});
    });

    test('filter tersimpan memakai semua kriteria saat mencari lowongan', () {
      final result = filterSavedJobSearch(
        sampleJobs,
        search: const SavedJobSearch(
          query: 'flutter',
          facilities: {},
          disabilities: {},
          workArrangements: {},
          employmentTypes: {},
          onlyVerified: false,
          onlyProfileMatch: false,
        ),
      );
      expect(result.map((job) => job.id), ['job-006']);
    });

    test(
      'pencarian kata kunci mencocokkan judul, perusahaan, dan deskripsi',
      () {
        final result = filterJobs(sampleJobs, query: 'flutter');
        expect(result.map((job) => job.id), ['job-006']);
      },
    );

    test('jawaban survei kategori tersimpan dan dapat dibaca kembali', () {
      final review = CompanyReview(
        companyName: 'Perusahaan contoh',
        reviewerType: 'Pelamar',
        reviewerLabel: 'Anonim',
        supportedNeeds: {DisabilityType.hearing},
        overallRating: 4,
        accessibilityRating: 3,
        recruitmentRating: 5,
        recommend: true,
        comment: 'Proses wawancara berlangsung dengan baik.',
        submittedAt: DateTime(2026, 1, 1),
        accommodationProvided: true,
        recruitmentAccessible: true,
        facilitiesAccessible: false,
        managerSupport: null,
        discriminationExperienced: false,
        complaintHandled: true,
        jobInformationAccurate: true,
        companyResponded: false,
      );
      final restored = CompanyReview.fromJson(review.toJson());

      expect(restored.accommodationProvided, isTrue);
      expect(restored.recruitmentAccessible, isTrue);
      expect(restored.facilitiesAccessible, isFalse);
      expect(restored.managerSupport, isNull);
      expect(restored.discriminationExperienced, isFalse);
      expect(restored.complaintHandled, isTrue);
      expect(restored.jobInformationAccurate, isTrue);
      expect(restored.companyResponded, isFalse);
    });

    test('filter gabungan mencocokkan semua kriteria', () {
      final result = filterJobs(
        sampleJobs,
        query: 'admin',
        facilities: {Facility.wheelchairAccess},
      );
      expect(result.map((job) => job.id), ['job-003']);
    });

    test('draf email berisi posisi, isi lamaran, dan kebutuhan akomodasi', () {
      final job = sampleJobs.firstWhere((job) => job.id == 'job-001');
      final draft = buildApplicationEmailDraft(
        job,
        applicantName: 'Nama Pengguna',
        applicantEmail: 'user@example.com',
        message: 'Saya ingin melamar posisi ini.',
        accommodationNeeds: 'Wawancara dengan format teks.',
      );

      expect(draft?.scheme, 'mailto');
      expect(draft?.path, job.companyProfile?.recruitmentContact);
      expect(draft?.queryParameters['subject'], 'Lamaran: ${job.title}');
      expect(draft?.queryParameters['body'], contains('Nama: Nama Pengguna'));
      expect(
        draft?.queryParameters['body'],
        contains('Wawancara dengan format teks.'),
      );
    });
  });

  testWidgets('menampilkan halaman pencarian dengan lowongan', (tester) async {
    await _pumpApp(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Cari Kerja'),
      ),
      findsOneWidget,
    );
    expect(find.text('Menampilkan 6 dari 6 lowongan'), findsOneWidget);
    expect(find.text('Filter lengkap'), findsOneWidget);
    expect(find.byTooltip('Cari dengan suara'), findsOneWidget);
  });

  testWidgets('mode bahasa sederhana menampilkan ringkasan di detail', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pengaturan'),
      ),
    );
    await tester.pumpAndSettle();
    final simpleLanguageSwitch = find.widgetWithText(
      SwitchListTile,
      'Bahasa lebih sederhana',
    );
    await tester.scrollUntilVisible(
      simpleLanguageSwitch,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(simpleLanguageSwitch);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Cari Kerja'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Customer Service Online'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Customer Service Online'));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan bahasa sederhana'), findsOneWidget);
    expect(find.textContaining('Tugas utama:'), findsOneWidget);
  });

  testWidgets('filter fasilitas memperbarui hasil', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Filter lengkap'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Pilih fasilitas'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Pilih fasilitas'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Juru bahasa isyarat'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(
      find.widgetWithText(CheckboxListTile, 'Juru bahasa isyarat'),
    );
    await tester.tap(find.text('Simpan pilihan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(find.text('Menampilkan 1 dari 6 lowongan'), findsOneWidget);
  });

  testWidgets('filter lengkap menerapkan gaji minimum bulanan', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Filter lengkap'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Gaji minimum per bulan (rupiah)'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(find.byType(TextField).last, '4000000');
    await tester.scrollUntilVisible(
      find.text('Terapkan filter'),
      350,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(find.text('Menampilkan 3 dari 6 lowongan'), findsOneWidget);
  });

  testWidgets('notifikasi dalam aplikasi membuka lowongan yang cocok', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      savedSearch: const SavedJobSearch(
        query: 'flutter',
        facilities: {},
        disabilities: {},
        workArrangements: {},
        employmentTypes: {},
        onlyVerified: false,
        onlyProfileMatch: false,
      ),
    );

    await tester.tap(find.byTooltip('1 lowongan cocok dari filter tersimpan'));
    await tester.pumpAndSettle();

    expect(find.text('Lowongan yang cocok'), findsOneWidget);
    expect(find.text('1 lowongan cocok saat ini'), findsOneWidget);
    expect(find.text('Pengembang Aplikasi Flutter Junior'), findsOneWidget);
  });

  testWidgets('pencarian kata kunci memperbarui hasil', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pumpAndSettle();

    expect(find.text('Menampilkan 1 dari 6 lowongan'), findsOneWidget);
  });

  testWidgets('detail dan survei menampilkan informasi per kategori', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Customer Service Online'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Customer Service Online'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Lowongan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Aktivitas fisik'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Aktivitas fisik'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Syarat wajib'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Syarat wajib'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lihat pengalaman dan isi survei'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Lihat pengalaman dan isi survei'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Bukti per kategori'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bukti per kategori'), findsOneWidget);
    expect(find.text('Akomodasi kerja disediakan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cari kata dalam pengalaman'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField).last, 'Tes dapat dikerjakan');
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2 pengalaman'), findsOneWidget);
    await tester.tap(find.text('Isi survei anonim'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pengalaman berdasarkan kategori'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pengalaman berdasarkan kategori'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Perusahaan menyediakan akomodasi kerja yang dibutuhkan?'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Perusahaan menyediakan akomodasi kerja yang dibutuhkan?'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Simpan survei'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Simpan survei'));
    await tester.pumpAndSettle();
    expect(
      find.text('Setujui penggunaan survei anonim sebelum menyimpan.'),
      findsOneWidget,
    );
  });

  testWidgets('detail menampilkan tahap seleksi dan bentuk tes', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Customer Service Online'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Customer Service Online'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Tahapan rekrutmen dan bentuk tes'),
      500,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Tahapan rekrutmen dan bentuk tes'), findsOneWidget);
    expect(find.textContaining('Bentuk tes:'), findsOneWidget);
  });

  testWidgets('detail lowongan menampilkan peta lokasi kerja', (tester) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Staf Pengarsipan Data'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Staf Pengarsipan Data'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Peta lokasi kerja'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('job-detail-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.text('Peta lokasi kerja'), findsOneWidget);
    expect(
      find.textContaining('Peta hanya menunjukkan area perkiraan'),
      findsOneWidget,
    );
  });

  testWidgets('titik awal perjalanan dapat diisi dan disimpan', (tester) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Staf Pengarsipan Data'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Staf Pengarsipan Data'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lihat cara ke lokasi'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('job-detail-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await _tapAboveBottomBar(tester, find.text('Lihat cara ke lokasi'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Peta lokasi kerja'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('location-page-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Peta lokasi kerja'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(TextField),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('location-page-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(find.byType(TextField), 'Stasiun Bandung');
    await tester.scrollUntilVisible(
      find.text('Simpan titik awal'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('location-page-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Simpan titik awal'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('userData.travelOrigin'), 'Stasiun Bandung');
  });

  testWidgets('laporan akses lokasi tersimpan dan tampil sebagai lokal', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Staf Pengarsipan Data'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Staf Pengarsipan Data'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lihat cara ke lokasi'),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('job-detail-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await _tapAboveBottomBar(tester, find.text('Lihat cara ke lokasi'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('location-page-list')), findsOneWidget);
    expect(
      find
          .descendant(
            of: find.byKey(const ValueKey('location-page-list')),
            matching: find.byType(Scrollable),
          )
          .first,
      findsOneWidget,
    );
    await _scrollToEnd(tester, 'location-page-list');
    await tester.ensureVisible(find.text('Laporkan akses dan unggah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laporkan akses dan unggah foto'));
    await tester.pumpAndSettle();

    await _scrollToEnd(tester, 'location-report-form-list');
    await tester.ensureVisible(find.text('Catatan tambahan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Jalur masuk rata dan dapat dilewati.',
    );
    await tester.tap(find.text('Simpan laporan di perangkat'));
    await tester.pumpAndSettle();
    await _scrollToEnd(tester, 'location-page-list');
    await tester.ensureVisible(
      find.text('Catatan: Jalur masuk rata dan dapat dilewati.'),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('belum dikirim atau diverifikasi'),
      findsOneWidget,
    );
    expect(
      find.text('Catatan: Jalur masuk rata dan dapat dilewati.'),
      findsOneWidget,
    );
  });

  testWidgets('pembersihan filter menampilkan semua lowongan kembali', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Filter lengkap'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Pilih fasilitas'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Pilih fasilitas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Akses kursi roda'));
    await tester.tap(find.text('Simpan pilihan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();
    expect(find.text('Menampilkan 3 dari 6 lowongan'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Hapus filter'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Hapus filter'));
    await tester.pumpAndSettle();
    expect(find.text('Menampilkan 6 dari 6 lowongan'), findsOneWidget);
  });

  testWidgets('lamaran tersimpan dan lowongan dapat dibuka kembali', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Customer Service Online'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Customer Service Online'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan lowongan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lamar sekarang'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Nama Pengguna');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'user@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Saya tertarik dengan posisi ini dan memiliki keterampilan yang sesuai.',
    );
    await tester.tap(find.text('Ajukan lamaran'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Lamaran disimpan di perangkat ini. Perusahaan belum menerima lamaran.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Lamaran'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Customer Service Online'), findsOneWidget);
    expect(
      find.text(
        'Status: tersimpan di perangkat ini; belum diterima perusahaan',
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tersimpan'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Customer Service Online'), findsOneWidget);
  });

  testWidgets('aksesibilitas profil dapat disimpan di pengaturan', (
    tester,
  ) async {
    await _pumpApp(tester);

    // Ketuk tab Pengaturan
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pengaturan'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil kebutuhan saya'), findsOneWidget);
    await tester.tap(find.text('Jenis kebutuhan').first);
    await tester.pumpAndSettle();

    expect(find.text('Pilih jenis kebutuhan'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(CheckboxListTile, 'Netra atau low vision'),
    );
    await tester.tap(find.text('Simpan pilihan'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('userData.profileDisabilities'), ['visual']);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Cari Kerja'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Pencarian otomatis mengikuti'), findsOneWidget);
  });

  testWidgets('tema menetapkan warna teks eksplisit pada chip dan ListTile', (
    tester,
  ) async {
    final lightTheme = buildAppTheme(const AccessibilitySettings());
    expect(
      lightTheme.listTileTheme.titleTextStyle?.color,
      lightTheme.colorScheme.onSurface,
    );
    expect(
      lightTheme.chipTheme.labelStyle?.color,
      isNotNull,
    );
    final chipUnselectedColor = WidgetStateProperty.resolveAs<Color?>(
      lightTheme.chipTheme.labelStyle?.color,
      <WidgetState>{},
    );
    final chipSelectedColor = WidgetStateProperty.resolveAs<Color?>(
      lightTheme.chipTheme.labelStyle?.color,
      <WidgetState>{WidgetState.selected},
    );
    expect(chipUnselectedColor, lightTheme.colorScheme.onSurface);
    expect(chipSelectedColor, lightTheme.colorScheme.onSecondaryContainer);
    expect(chipUnselectedColor, isNot(Colors.white));

    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              const Chip(label: Text('Chip Biasa')),
              FilterChip(
                label: const Text('Filter Terpilih'),
                selected: true,
                onSelected: (_) {},
              ),
              const ListTile(title: Text('Judul ListTile')),
            ],
          ),
        ),
      ),
    );

    final chipTextContext = tester.element(find.text('Chip Biasa'));
    expect(
      DefaultTextStyle.of(chipTextContext).style.color,
      lightTheme.colorScheme.onSurface,
    );
    final selectedChipContext = tester.element(find.text('Filter Terpilih'));
    expect(
      DefaultTextStyle.of(selectedChipContext).style.color,
      lightTheme.colorScheme.onSecondaryContainer,
    );

    final darkTheme = buildAppTheme(const AccessibilitySettings(darkMode: true));
    expect(
      darkTheme.listTileTheme.titleTextStyle?.color,
      darkTheme.colorScheme.onSurface,
    );
  });

  testWidgets('peta lokasi memiliki tombol zoom in, zoom out, dan Google Maps', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.scrollUntilVisible(
      find.text('Staf Pengarsipan Data'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Staf Pengarsipan Data'));
    await tester.pumpAndSettle();

    final detailScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('job-detail-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Buka di Google Maps'),
      300,
      scrollable: detailScrollable,
    );

    expect(find.byTooltip('Perbesar peta'), findsOneWidget);
    expect(find.byTooltip('Perkecil peta'), findsOneWidget);
    expect(find.text('Buka di Google Maps'), findsOneWidget);

    await _tapAboveBottomBar(tester, find.byTooltip('Perbesar peta'));
    await tester.pumpAndSettle();
    await _tapAboveBottomBar(tester, find.byTooltip('Perkecil peta'));
    await tester.pumpAndSettle();

    // Pastikan tombol zoom tidak memicu navigasi ke halaman lokasi.
    expect(find.text('Detail Lowongan'), findsOneWidget);
  });
}

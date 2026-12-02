import '../models/company.dart';
import '../models/disability.dart';
import '../models/facility.dart';
import '../models/job.dart';
import '../models/location_access.dart';

/// Data contoh. Nama perusahaan dan lowongan dalam daftar ini bersifat fiktif.
/// Struktur datanya sudah mencakup gambaran kerja, akses lokasi, dan survei.
final _sinarProfile = CompanyProfile(
  name: 'PT Sinar Komunikasi Digital',
  about:
      'Perusahaan layanan pelanggan digital dengan tim yang bekerja dari beberapa kota di Indonesia.',
  inclusivePolicy:
      'Perusahaan menerima permintaan akomodasi, menyediakan proses seleksi berbasis teks, dan mengadakan pelatihan inklusi untuk atasan.',
  recruitmentContact: 'rekrutmen@sinar-komunikasi.example',
  verified: true,
  lastAccessibilityReview: DateTime(2026, 1, 12),
  reviews: [
    CompanyReview(
      companyName: 'PT Sinar Komunikasi Digital',
      reviewerType: 'Karyawan',
      reviewerLabel: 'Karyawan terverifikasi',
      supportedNeeds: {DisabilityType.hearing, DisabilityType.physical},
      overallRating: 4.5,
      accessibilityRating: 4.5,
      recruitmentRating: 4.0,
      recommend: true,
      comment:
          'Komunikasi kerja banyak dilakukan lewat chat. Atasan membantu menyesuaikan jadwal ketika ada kebutuhan kesehatan.',
      submittedAt: DateTime(2026, 1, 18),
      verified: true,
    ),
    CompanyReview(
      companyName: 'PT Sinar Komunikasi Digital',
      reviewerType: 'Pelamar',
      reviewerLabel: 'Pelamar anonim',
      supportedNeeds: {DisabilityType.visual},
      overallRating: 4.0,
      accessibilityRating: 4.0,
      recruitmentRating: 4.5,
      recommend: true,
      comment:
          'Tes dapat dikerjakan dengan pembaca layar dan tim rekrutmen menjawab pertanyaan aksesibilitas dengan jelas.',
      submittedAt: DateTime(2025, 12, 4),
    ),
  ],
);

final _arsipProfile = CompanyProfile(
  name: 'CV Arsip Nusantara',
  about:
      'Penyedia layanan digitalisasi dan pengelolaan dokumen untuk organisasi publik.',
  inclusivePolicy:
      'Kantor menyediakan akses lantai dasar, jalur landai, dan penyesuaian meja kerja berdasarkan kebutuhan karyawan.',
  recruitmentContact: 'karier@arsip-nusantara.example',
  verified: true,
  lastAccessibilityReview: DateTime(2025, 11, 20),
  reviews: [
    CompanyReview(
      companyName: 'CV Arsip Nusantara',
      reviewerType: 'Karyawan',
      reviewerLabel: 'Karyawan anonim',
      supportedNeeds: {DisabilityType.physical},
      overallRating: 4.0,
      accessibilityRating: 4.0,
      recruitmentRating: 3.5,
      recommend: true,
      comment:
          'Akses lantai dasar sesuai informasi. Sebaiknya meminta konfirmasi ukuran ruang sebelum mulai bekerja.',
      submittedAt: DateTime(2025, 12, 10),
      verified: true,
    ),
  ],
);

final _sejahteraProfile = CompanyProfile(
  name: 'PT Sejahtera Niaga Abadi',
  about:
      'Perusahaan distribusi dan perdagangan dengan kantor administrasi di Surabaya.',
  inclusivePolicy:
      'Perusahaan menyediakan perangkat bantu dasar dan menerima pengaturan jam masuk melalui kesepakatan dengan atasan.',
  recruitmentContact: 'people@sejahtera-niaga.example',
  verified: true,
  lastAccessibilityReview: DateTime(2026, 1, 7),
  reviews: [
    CompanyReview(
      companyName: 'PT Sejahtera Niaga Abadi',
      reviewerType: 'Karyawan',
      reviewerLabel: 'Karyawan terverifikasi',
      supportedNeeds: {DisabilityType.visual},
      overallRating: 3.5,
      accessibilityRating: 3.5,
      recruitmentRating: 4.0,
      recommend: true,
      comment:
          'Lift dan parkir tersedia. Perangkat pembaca layar perlu diminta sebelum hari pertama.',
      submittedAt: DateTime(2026, 1, 22),
      verified: true,
    ),
  ],
);

final _lenteraProfile = CompanyProfile(
  name: 'Studio Lentera Kreatif',
  about:
      'Studio desain yang membantu UMKM membuat materi visual dan identitas merek.',
  inclusivePolicy:
      'Tim bekerja secara fleksibel dan memakai komunikasi tertulis agar informasi proyek dapat dibaca ulang.',
  recruitmentContact: 'halo@lentera-kreatif.example',
  reviews: [
    CompanyReview(
      companyName: 'Studio Lentera Kreatif',
      reviewerType: 'Pekerja lepas',
      reviewerLabel: 'Pekerja lepas anonim',
      supportedNeeds: {DisabilityType.hearing, DisabilityType.psychosocial},
      overallRating: 4.0,
      accessibilityRating: 4.0,
      recruitmentRating: 4.0,
      recommend: true,
      comment:
          'Rapat dapat memakai caption dan sebagian besar pekerjaan dilakukan dari rumah.',
      submittedAt: DateTime(2025, 10, 8),
    ),
  ],
);

final _hotelProfile = CompanyProfile(
  name: 'Hotel Bahari Indah',
  about:
      'Hotel dan pusat acara yang melayani tamu domestik serta internasional.',
  inclusivePolicy:
      'Hotel menyediakan akses kursi roda di area tamu dan dapat menyediakan juru bahasa isyarat untuk proses seleksi dengan pemberitahuan.',
  recruitmentContact: 'hr@hotel-bahari.example',
  verified: true,
  lastAccessibilityReview: DateTime(2025, 12, 14),
  reviews: [
    CompanyReview(
      companyName: 'Hotel Bahari Indah',
      reviewerType: 'Pelamar',
      reviewerLabel: 'Pelamar anonim',
      supportedNeeds: {DisabilityType.hearing},
      overallRating: 3.5,
      accessibilityRating: 3.5,
      recruitmentRating: 4.0,
      recommend: true,
      comment:
          'Juru bahasa isyarat dapat diminta saat wawancara. Beberapa area staf masih perlu ditanyakan secara langsung.',
      submittedAt: DateTime(2025, 12, 20),
    ),
  ],
);

final _lintasProfile = CompanyProfile(
  name: 'Lintas Kode Teknologi',
  about:
      'Perusahaan pengembang produk digital dengan tim yang bekerja jarak jauh.',
  inclusivePolicy:
      'Perusahaan menggunakan proses kerja async, menyediakan perangkat bantu, dan memberi waktu tambahan untuk tes teknis.',
  recruitmentContact: 'talent@lintas-kode.example',
  verified: true,
  lastAccessibilityReview: DateTime(2026, 1, 25),
  reviews: [
    CompanyReview(
      companyName: 'Lintas Kode Teknologi',
      reviewerType: 'Karyawan',
      reviewerLabel: 'Karyawan terverifikasi',
      supportedNeeds: {
        DisabilityType.physical,
        DisabilityType.visual,
        DisabilityType.hearing,
        DisabilityType.psychosocial,
      },
      overallRating: 4.8,
      accessibilityRating: 4.7,
      recruitmentRating: 4.8,
      recommend: true,
      comment:
          'Kerja remote dan komunikasi tertulis membantu. Tim terbuka membahas kebutuhan aksesibilitas sejak proses rekrutmen.',
      submittedAt: DateTime(2026, 1, 28),
      verified: true,
    ),
    CompanyReview(
      companyName: 'Lintas Kode Teknologi',
      reviewerType: 'Pelamar',
      reviewerLabel: 'Pelamar anonim',
      supportedNeeds: {DisabilityType.cognitive},
      overallRating: 4.0,
      accessibilityRating: 4.0,
      recruitmentRating: 4.0,
      recommend: true,
      comment:
          'Instruksi tes cukup jelas dan ada waktu tambahan setelah kebutuhan disampaikan.',
      submittedAt: DateTime(2025, 11, 29),
    ),
  ],
);

final List<Job> sampleJobs = [
  Job(
    id: 'job-001',
    title: 'Customer Service Online',
    company: 'PT Sinar Komunikasi Digital',
    location: 'Remote (seluruh Indonesia)',
    employmentType: 'Penuh waktu',
    salaryText: 'Rp4,5 juta - Rp6 juta per bulan',
    minimumSalaryRupiah: 4500000,
    description:
        'Melayani pertanyaan pelanggan lewat chat dan email. Kandidat perlu teliti, sabar, dan nyaman berkomunikasi secara tertulis.',
    requirements: [
      'Lulusan SMA/SMK atau sederajat',
      'Mengetik minimal 30 kata per menit',
      'Memiliki koneksi internet yang stabil',
    ],
    facilities: {
      Facility.remoteWork,
      Facility.flexibleHours,
      Facility.assistiveTech,
      Facility.screenReaderFriendly,
      Facility.writtenCommunication,
      Facility.accessibleSelection,
      Facility.workAccommodation,
      Facility.extraTime,
      Facility.antiDiscrimination,
      Facility.equalOpportunity,
      Facility.supportPerson,
    },
    accessibilityNote:
        'Tes seleksi tersedia dalam format teks yang bisa dibaca pembaca layar. Waktu tambahan dapat diajukan saat melamar.',
    workArrangement: WorkArrangement.remote,
    dailyTasks: [
      'Menjawab pertanyaan pelanggan melalui chat dan email.',
      'Mencatat masalah pelanggan ke sistem tiket.',
      'Mengikuti pengarahan tim melalui dokumen dan rapat daring.',
    ],
    workEnvironment: [
      'Bekerja dari rumah dengan komputer dan koneksi internet sendiri.',
      'Sebagian besar komunikasi dilakukan secara tertulis.',
    ],
    physicalActivity: 'Sebagian besar bekerja sambil duduk di depan komputer.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText:
        'Senin-Jumat, 8 jam per hari. Jadwal dapat dibicarakan dengan tim.',
    educationRequirement: 'SMA/SMK atau sederajat.',
    experienceRequirement: 'Pengalaman layanan pelanggan tidak wajib.',
    preferredRequirements: [
      'Pengalaman layanan pelanggan menjadi nilai tambah.',
    ],
    recruitmentStages: [
      'Kirim formulir dan riwayat pengalaman.',
      'Kerjakan simulasi membalas pesan pelanggan.',
      'Wawancara daring dengan tim rekrutmen.',
    ],
    assessmentFormat:
        'Tes berupa membaca contoh pesan dan menulis balasan. Tes dilakukan secara daring dan dapat memakai pembaca layar.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.visual,
      DisabilityType.hearing,
      DisabilityType.cognitive,
      DisabilityType.psychosocial,
      DisabilityType.speech,
    },
    locationAccess: LocationAccess(
      address: 'Remote. Tidak perlu datang ke kantor untuk pekerjaan ini.',
      mapQuery: '',
      entranceDescription:
          'Pekerjaan dilakukan dari lokasi yang dipilih pengguna.',
      accessibleFeatures: [
        'Tidak ada perjalanan kantor rutin',
        'Bisa memakai perangkat bantu sendiri',
      ],
      travelNotes: ['Tidak perlu melakukan perjalanan ke lokasi kantor.'],
      verificationStatus: VerificationStatus.verified,
      lastVerified: DateTime(2026, 1, 12),
    ),
    companyProfile: _sinarProfile,
    postedAt: DateTime(2026, 2, 2),
  ),
  Job(
    id: 'job-002',
    title: 'Staf Pengarsipan Data',
    company: 'CV Arsip Nusantara',
    location: 'Bandung, Jawa Barat',
    employmentType: 'Penuh waktu',
    salaryText: 'Rp3,5 juta - Rp4,2 juta per bulan',
    minimumSalaryRupiah: 3500000,
    description:
        'Memindai, mengelola, dan mengarsipkan dokumen kantor secara rapi. Pekerjaan dilakukan di ruang kerja yang tenang.',
    requirements: [
      'Lulusan SMA/SMK atau sederajat',
      'Teliti dan rapi',
      'Menguasai Microsoft Excel dasar',
    ],
    facilities: {
      Facility.wheelchairAccess,
      Facility.ramp,
      Facility.accessibleToilet,
      Facility.quietEnvironment,
      Facility.screenReaderFriendly,
      Facility.accessibleSelection,
      Facility.workAccommodation,
      Facility.antiDiscrimination,
      Facility.accessibleEntrance,
      Facility.accessibleWorkstation,
      Facility.equalOpportunity,
      Facility.supportPerson,
    },
    accessibilityNote:
        'Kantor berada di lantai dasar dengan jalur landai dan toilet aksesibel. Wawancara dapat dilakukan di lantai dasar.',
    workArrangement: WorkArrangement.onSite,
    dailyTasks: [
      'Memindai dokumen menggunakan mesin pemindai.',
      'Memberi nama file dan menyimpan dokumen sesuai kategori.',
      'Memeriksa kelengkapan arsip dan memasukkan data ke spreadsheet.',
    ],
    workEnvironment: [
      'Ruang kerja tenang di lantai dasar.',
      'Pekerjaan dilakukan sambil duduk dengan perpindahan pendek ke area pemindai.',
    ],
    physicalActivity: 'Banyak duduk dengan berjalan singkat ke area pemindai.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText:
        'Senin-Jumat, pukul 08.00-17.00 dengan waktu istirahat satu jam.',
    educationRequirement: 'SMA/SMK atau sederajat.',
    experienceRequirement: 'Tidak wajib memiliki pengalaman kerja.',
    recruitmentStages: [
      'Kirim formulir dan riwayat pengalaman.',
      'Ikuti tes ketelitian dan Excel dasar.',
      'Wawancara di kantor lantai dasar atau secara daring.',
    ],
    assessmentFormat:
        'Tes menggunakan dokumen dan spreadsheet. Hubungi rekrutmen jika perlu format aksesibel.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.visual,
      DisabilityType.hearing,
      DisabilityType.cognitive,
    },
    locationAccess: LocationAccess(
      address: 'Jl. Terusan Buah Batu No. 18, Bandung, Jawa Barat',
      mapQuery: 'Jl. Terusan Buah Batu No. 18 Bandung Jawa Barat',
      entranceDescription:
          'Masuk melalui pintu utama di sisi utara. Jalur landai berada di sebelah pintu utama.',
      accessibleFeatures: [
        'Jalur landai dari trotoar ke pintu utama',
        'Kantor dan ruang wawancara di lantai dasar',
        'Toilet aksesibel',
      ],
      transportOptions: [
        'Halte bus Buah Batu berjarak sekitar 600 meter.',
        'Tersedia area turun penumpang di depan pintu utama.',
      ],
      nearbyTransitDistanceMeters: 600,
      travelNotes: [
        'Trotoar di sisi jalan utama cukup rata, tetapi ada bagian yang sempit.',
        'Hubungi perusahaan jika membutuhkan bantuan saat tiba.',
      ],
      wheelchairFriendly: true,
      stairsFree: true,
      verificationStatus: VerificationStatus.verified,
      lastVerified: DateTime(2025, 11, 20),
    ),
    companyProfile: _arsipProfile,
    postedAt: DateTime(2026, 1, 29),
  ),
  Job(
    id: 'job-003',
    title: 'Admin Keuangan',
    company: 'PT Sejahtera Niaga Abadi',
    location: 'Surabaya, Jawa Timur',
    employmentType: 'Kontrak 1 tahun',
    salaryText: 'Rp4 juta - Rp5 juta per bulan',
    minimumSalaryRupiah: 4000000,
    description:
        'Mencatat transaksi, membantu rekonsiliasi bank, dan menyiapkan laporan keuangan bulanan.',
    requirements: [
      'Pendidikan minimal D3 Akuntansi atau sederajat',
      'Menguasai Microsoft Excel tingkat menengah',
    ],
    facilities: {
      Facility.wheelchairAccess,
      Facility.lift,
      Facility.accessibleParking,
      Facility.flexibleHours,
      Facility.assistiveTech,
      Facility.workAccommodation,
      Facility.screenReaderFriendly,
      Facility.accessibleSelection,
      Facility.antiDiscrimination,
      Facility.accessibleEntrance,
      Facility.accessibleWorkstation,
      Facility.equalOpportunity,
    },
    accessibilityNote:
        'Gedung dilengkapi lift dan area parkir khusus. Perangkat pembaca layar disediakan bagi karyawan yang membutuhkan.',
    workArrangement: WorkArrangement.onSite,
    dailyTasks: [
      'Memasukkan transaksi penjualan dan pembelian ke sistem.',
      'Mencocokkan bukti transaksi dengan laporan bank.',
      'Menyiapkan laporan keuangan bulanan untuk pemeriksaan atasan.',
    ],
    workEnvironment: [
      'Kantor administrasi dengan meja kerja tetap.',
      'Pekerjaan membutuhkan penggunaan komputer dalam waktu lama.',
    ],
    physicalActivity: 'Banyak duduk dan menggunakan komputer dalam waktu lama.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText:
        'Senin-Jumat, pukul 08.30-17.30. Perubahan jam masuk dapat dibicarakan.',
    educationRequirement: 'Minimal D3 Akuntansi atau bidang terkait.',
    experienceRequirement: 'Pengalaman administrasi keuangan tidak wajib.',
    preferredRequirements: [
      'Pengalaman administrasi keuangan selama 1 tahun menjadi nilai tambah.',
    ],
    recruitmentStages: [
      'Kirim formulir dan riwayat pendidikan.',
      'Ikuti tes pencatatan transaksi.',
      'Wawancara dengan tim keuangan dan rekrutmen.',
    ],
    assessmentFormat:
        'Tes memakai spreadsheet. Penyesuaian waktu dan teknologi bantu dapat dibicarakan sebelumnya.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.visual,
      DisabilityType.hearing,
      DisabilityType.cognitive,
      DisabilityType.psychosocial,
    },
    locationAccess: LocationAccess(
      address: 'Jl. Raya Darmo No. 72, Surabaya, Jawa Timur',
      mapQuery: 'Jl. Raya Darmo No. 72 Surabaya Jawa Timur',
      entranceDescription:
          'Pintu masuk aksesibel berada di sisi timur gedung, dekat area parkir khusus.',
      accessibleFeatures: [
        'Lift menuju seluruh lantai kerja',
        'Parkir aksesibel dekat pintu masuk',
        'Meja kerja dapat disesuaikan',
      ],
      transportOptions: [
        'Halte bus Darmo berjarak sekitar 350 meter.',
        'Area untuk kendaraan antar-jemput tersedia di lobi timur.',
      ],
      nearbyTransitDistanceMeters: 350,
      travelNotes: [
        'Mintalah petugas keamanan mengarahkan ke pintu timur.',
        'Lift dapat digunakan tanpa melewati tangga.',
      ],
      wheelchairFriendly: true,
      stairsFree: true,
      verificationStatus: VerificationStatus.verified,
      lastVerified: DateTime(2026, 1, 7),
    ),
    companyProfile: _sejahteraProfile,
    postedAt: DateTime(2026, 1, 26),
  ),
  Job(
    id: 'job-004',
    title: 'Desainer Grafis Lepas',
    company: 'Studio Lentera Kreatif',
    location: 'Yogyakarta (hybrid)',
    employmentType: 'Lepas (per proyek)',
    salaryText: 'Rp2 juta - Rp8 juta per proyek',
    description:
        'Membuat materi media sosial, poster, dan identitas visual untuk klien UMKM. Sebagian besar pekerjaan dapat dikerjakan dari rumah.',
    requirements: [
      'Memiliki portofolio daring',
      'Menguasai Figma atau Adobe Illustrator',
    ],
    facilities: {
      Facility.remoteWork,
      Facility.hybridWork,
      Facility.flexibleHours,
      Facility.captions,
      Facility.writtenCommunication,
      Facility.quietEnvironment,
    },
    accessibilityNote:
        'Komunikasi proyek dilakukan lewat pesan tertulis atau panggilan video dengan caption. Jadwal rapat dapat disesuaikan.',
    workArrangement: WorkArrangement.hybrid,
    dailyTasks: [
      'Membuat konsep visual berdasarkan brief klien.',
      'Menyusun desain untuk media sosial dan materi promosi.',
      'Menerima umpan balik dan memperbarui desain melalui platform proyek.',
    ],
    workEnvironment: [
      'Sebagian besar pekerjaan dilakukan dari rumah.',
      'Pertemuan tatap muka di studio dilakukan sesuai kebutuhan proyek.',
    ],
    physicalActivity:
        'Banyak bekerja sambil duduk. Kunjungan studio hanya saat diperlukan.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText: 'Jam kerja fleksibel. Rapat proyek dijadwalkan bersama tim.',
    educationRequirement:
        'Pendidikan desain tidak wajib jika portofolio sesuai.',
    experienceRequirement: 'Portofolio desain wajib.',
    preferredRequirements: [
      'Pengalaman bekerja dengan klien menjadi nilai tambah.',
    ],
    recruitmentStages: [
      'Kirim formulir dan tautan portofolio.',
      'Kerjakan contoh desain singkat.',
      'Wawancara daring dengan tim kreatif.',
    ],
    assessmentFormat:
        'Tes berupa tugas desain. Waktu dan format penyerahan dapat dibicarakan dengan perusahaan.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.hearing,
      DisabilityType.cognitive,
      DisabilityType.psychosocial,
      DisabilityType.speech,
    },
    locationAccess: LocationAccess(
      address: 'Studio Lentera, Jl. Kaliurang Km 5, Sleman, Yogyakarta',
      mapQuery: 'Studio Lentera Jl. Kaliurang Km 5 Sleman Yogyakarta',
      entranceDescription:
          'Studio berada di lantai dasar. Pekerja dapat memilih bekerja dari rumah jika kebutuhan akses tidak sesuai.',
      accessibleFeatures: [
        'Area kerja lantai dasar',
        'Rapat daring sebagai alternatif kunjungan',
      ],
      transportOptions: [
        'Halte Trans Jogja Kaliurang berjarak sekitar 500 meter.',
      ],
      nearbyTransitDistanceMeters: 500,
      travelNotes: [
        'Konfirmasi kondisi trotoar dan titik turun kendaraan sebelum datang.',
      ],
      wheelchairFriendly: false,
      stairsFree: true,
      verificationStatus: VerificationStatus.communityReported,
      lastVerified: DateTime(2025, 10, 8),
    ),
    companyProfile: _lenteraProfile,
    postedAt: DateTime(2026, 2, 1),
  ),
  Job(
    id: 'job-005',
    title: 'Resepsionis Hotel',
    company: 'Hotel Bahari Indah',
    location: 'Denpasar, Bali',
    employmentType: 'Penuh waktu',
    salaryText: 'Rp3,8 juta - Rp4,5 juta per bulan',
    description:
        'Menyambut tamu, mengatur proses check-in dan check-out, serta melayani permintaan tamu.',
    requirements: ['Komunikasi yang baik', 'Terbiasa dengan sistem reservasi'],
    facilities: {
      Facility.signLanguage,
      Facility.wheelchairAccess,
      Facility.ramp,
      Facility.accessibleToilet,
      Facility.captions,
      Facility.accessibleSelection,
      Facility.antiDiscrimination,
      Facility.accessibleEntrance,
      Facility.accessibleWorkstation,
      Facility.equalOpportunity,
    },
    accessibilityNote:
        'Juru bahasa isyarat tersedia saat wawancara dan pelatihan awal. Lobi hotel memiliki jalur kursi roda.',
    workArrangement: WorkArrangement.onSite,
    dailyTasks: [
      'Menyambut tamu dan memeriksa data reservasi.',
      'Membantu proses check-in dan check-out.',
      'Meneruskan permintaan tamu kepada bagian terkait.',
    ],
    workEnvironment: [
      'Bekerja di meja resepsionis dengan interaksi langsung bersama tamu.',
      'Lingkungan dapat ramai pada jam kedatangan dan keberangkatan tamu.',
    ],
    physicalActivity:
        'Berdiri dan berjalan di area resepsionis selama melayani tamu.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText:
        'Sistem shift, termasuk kemungkinan akhir pekan dan hari libur.',
    educationRequirement: 'SMA/SMK atau sederajat.',
    experienceRequirement:
        'Pengalaman hotel atau layanan pelanggan tidak wajib.',
    preferredRequirements: [
      'Bahasa Inggris dasar menjadi nilai tambah.',
      'Pengalaman hotel atau layanan pelanggan menjadi nilai tambah.',
    ],
    recruitmentStages: [
      'Kirim formulir dan riwayat kerja.',
      'Ikuti simulasi melayani tamu.',
      'Wawancara dengan tim hotel.',
    ],
    assessmentFormat:
        'Tes berupa simulasi percakapan langsung. Juru bahasa isyarat dapat diminta sebelum wawancara.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.hearing,
      DisabilityType.speech,
    },
    locationAccess: LocationAccess(
      address: 'Jl. Pantai Sanur No. 10, Denpasar, Bali',
      mapQuery: 'Hotel Bahari Indah Jl. Pantai Sanur No. 10 Denpasar Bali',
      entranceDescription:
          'Gunakan pintu lobi utama. Jalur landai tersedia dari area drop-off ke lobi.',
      accessibleFeatures: [
        'Jalur landai dari area drop-off',
        'Meja resepsionis dengan bagian rendah',
        'Toilet aksesibel di lobi',
      ],
      transportOptions: [
        'Halte bus Sanur berjarak sekitar 800 meter.',
        'Tersedia area drop-off di depan lobi.',
      ],
      nearbyTransitDistanceMeters: 800,
      travelNotes: [
        'Area depan hotel ramai pada sore hari.',
        'Hubungi HR untuk meminta pendampingan menuju ruang wawancara.',
      ],
      wheelchairFriendly: true,
      stairsFree: true,
      verificationStatus: VerificationStatus.verified,
      lastVerified: DateTime(2025, 12, 14),
    ),
    companyProfile: _hotelProfile,
    postedAt: DateTime(2026, 1, 21),
  ),
  Job(
    id: 'job-006',
    title: 'Pengembang Aplikasi Flutter Junior',
    company: 'Lintas Kode Teknologi',
    location: 'Remote (seluruh Indonesia)',
    employmentType: 'Penuh waktu',
    salaryText: 'Rp6 juta - Rp9 juta per bulan',
    minimumSalaryRupiah: 6000000,
    description:
        'Mengembangkan dan memelihara aplikasi mobile dan web menggunakan Flutter bersama tim lintas fungsi.',
    requirements: [
      'Memahami dasar Dart dan Flutter',
      'Memiliki proyek pribadi atau portofolio di GitHub',
    ],
    facilities: {
      Facility.remoteWork,
      Facility.flexibleHours,
      Facility.assistiveTech,
      Facility.screenReaderFriendly,
      Facility.captions,
      Facility.writtenCommunication,
      Facility.quietEnvironment,
      Facility.accessibleSelection,
      Facility.workAccommodation,
      Facility.extraTime,
      Facility.antiDiscrimination,
      Facility.training,
      Facility.equalOpportunity,
    },
    accessibilityNote:
        'Perusahaan menyediakan monitor tambahan dan perangkat pembaca layar bila dibutuhkan. Tes teknis dapat dikerjakan dengan waktu fleksibel.',
    workArrangement: WorkArrangement.remote,
    dailyTasks: [
      'Membangun fitur Flutter berdasarkan tiket pekerjaan.',
      'Menulis dan meninjau kode bersama anggota tim.',
      'Memperbaiki bug dan menambahkan pengujian untuk fitur baru.',
    ],
    workEnvironment: [
      'Bekerja jarak jauh dengan komunikasi async dan rapat daring terjadwal.',
      'Dokumentasi teknis tersedia dalam bentuk teks.',
    ],
    physicalActivity: 'Sebagian besar bekerja sambil duduk di depan komputer.',
    liftingRequirement: 'Aktivitas mengangkat barang belum dicantumkan.',
    scheduleText:
        'Jam inti pukul 10.00-15.00. Di luar jam inti dapat disesuaikan.',
    educationRequirement:
        'Tidak wajib memiliki gelar; kemampuan teknis dan portofolio dinilai.',
    experienceRequirement: 'Proyek pribadi Flutter atau pengalaman setara.',
    recruitmentStages: [
      'Kirim tautan portofolio atau proyek.',
      'Ikuti tes teknis yang dapat dikerjakan dari rumah.',
      'Wawancara daring dengan tim pengembang.',
    ],
    assessmentFormat:
        'Tes teknis dapat dikerjakan dengan waktu fleksibel. Format teks dan penyesuaian akses dapat diminta.',
    supportedDisabilities: {
      DisabilityType.physical,
      DisabilityType.visual,
      DisabilityType.hearing,
      DisabilityType.cognitive,
      DisabilityType.psychosocial,
      DisabilityType.speech,
    },
    locationAccess: LocationAccess(
      address:
          'Remote. Tidak ada kantor yang wajib didatangi untuk posisi ini.',
      mapQuery: '',
      entranceDescription: 'Pekerjaan dilakukan dari lokasi pengguna.',
      accessibleFeatures: [
        'Kerja remote',
        'Dokumentasi teks',
        'Perangkat bantu dapat dipinjamkan',
      ],
      travelNotes: ['Tidak ada perjalanan kantor rutin.'],
      verificationStatus: VerificationStatus.verified,
      lastVerified: DateTime(2026, 1, 25),
    ),
    companyProfile: _lintasProfile,
    postedAt: DateTime(2026, 2, 3),
  ),
];

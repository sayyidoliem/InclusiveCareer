import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/disability.dart';
import '../models/facility.dart';
import '../models/job.dart';
import '../models/saved_job_search.dart';
import '../state/job_catalog.dart';
import '../state/user_data_controller.dart';
import '../utils/job_filter.dart';
import '../widgets/job_card.dart';
import '../widgets/message_view.dart';
import '../widgets/multi_select_dialog.dart';
import 'job_detail_page.dart';
import 'saved_search_alerts_page.dart';

/// Halaman pencarian lowongan dengan filter kebutuhan, cara kerja, dan lokasi.
class JobSearchPage extends StatefulWidget {
  const JobSearchPage({super.key});

  @override
  State<JobSearchPage> createState() => _JobSearchPageState();
}

class _JobSearchPageState extends State<JobSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final Set<Facility> _selectedFacilities = <Facility>{};
  final Set<DisabilityType> _selectedDisabilities = <DisabilityType>{};
  final Set<String> _selectedWorkArrangements = <String>{};
  final Set<String> _selectedEmploymentTypes = <String>{};
  final Set<String> _selectedEducationRequirements = <String>{};
  final Set<String> _selectedExperienceRequirements = <String>{};
  String _query = '';
  bool _onlyVerified = false;
  bool _onlyProfileMatch = false;
  bool _wheelchairAccessibleOnly = false;
  bool _stairsFreeOnly = false;
  bool _nearPublicTransportOnly = false;
  int? _minimumSalaryRupiah;
  bool _speechInitialized = false;
  bool _speechAvailable = false;
  bool _isListening = false;
  Set<Facility> _profileFacilitiesSnapshot = <Facility>{};
  Set<DisabilityType> _profileDisabilitiesSnapshot = <DisabilityType>{};
  bool _profileSnapshotInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userData = context.read<UserDataController>();
    final profileChanged =
        !_profileSnapshotInitialized ||
        !_sameSet(_profileFacilitiesSnapshot, userData.profileFacilities) ||
        !_sameSet(_profileDisabilitiesSnapshot, userData.profileDisabilities);
    if (!profileChanged) return;

    _profileSnapshotInitialized = true;
    _profileFacilitiesSnapshot = Set.of(userData.profileFacilities);
    _profileDisabilitiesSnapshot = Set.of(userData.profileDisabilities);
    _selectedFacilities
      ..clear()
      ..addAll(userData.profileFacilities);
    _selectedDisabilities
      ..clear()
      ..addAll(userData.profileDisabilities);
    _onlyProfileMatch = userData.hasAccessibilityProfile;
  }

  @override
  void dispose() {
    if (_speechToText.isListening) unawaited(_speechToText.cancel());
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceSearch() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
      if (!mounted) return;
      setState(() => _isListening = false);
      return;
    }

    if (!_speechInitialized) {
      _speechAvailable = await _speechToText.initialize(
        onStatus: (status) {
          if (!mounted) return;
          final listening = status == 'listening';
          if (_isListening != listening) {
            setState(() => _isListening = listening);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pencarian suara gagal: ${error.errorMsg}')),
          );
        },
      );
      _speechInitialized = true;
      if (!mounted) return;
    }

    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengenalan suara tidak tersedia. Periksa izin mikrofon dan layanan suara perangkat.',
          ),
        ),
      );
      return;
    }

    await _speechToText.listen(
      listenOptions: SpeechListenOptions(localeId: 'id_ID'),
      onResult: (result) {
        if (!mounted) return;
        final words = result.recognizedWords;
        _searchController.value = TextEditingValue(
          text: words,
          selection: TextSelection.collapsed(offset: words.length),
        );
        setState(() => _query = words);
      },
    );
    if (mounted) setState(() => _isListening = _speechToText.isListening);
  }

  bool get _hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _selectedFacilities.isNotEmpty ||
      _selectedDisabilities.isNotEmpty ||
      _selectedWorkArrangements.isNotEmpty ||
      _selectedEmploymentTypes.isNotEmpty ||
      _selectedEducationRequirements.isNotEmpty ||
      _selectedExperienceRequirements.isNotEmpty ||
      _minimumSalaryRupiah != null ||
      _onlyVerified ||
      _onlyProfileMatch ||
      _wheelchairAccessibleOnly ||
      _stairsFreeOnly ||
      _nearPublicTransportOnly;

  int get _filterCount =>
      _selectedFacilities.length +
      _selectedDisabilities.length +
      _selectedWorkArrangements.length +
      _selectedEmploymentTypes.length +
      _selectedEducationRequirements.length +
      _selectedExperienceRequirements.length +
      (_minimumSalaryRupiah == null ? 0 : 1) +
      (_onlyVerified ? 1 : 0) +
      (_onlyProfileMatch ? 1 : 0) +
      (_wheelchairAccessibleOnly ? 1 : 0) +
      (_stairsFreeOnly ? 1 : 0) +
      (_nearPublicTransportOnly ? 1 : 0);

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _selectedFacilities.clear();
      _selectedDisabilities.clear();
      _selectedWorkArrangements.clear();
      _selectedEmploymentTypes.clear();
      _selectedEducationRequirements.clear();
      _selectedExperienceRequirements.clear();
      _minimumSalaryRupiah = null;
      _onlyVerified = false;
      _onlyProfileMatch = false;
      _wheelchairAccessibleOnly = false;
      _stairsFreeOnly = false;
      _nearPublicTransportOnly = false;
    });
  }

  void _openDetail(Job job) {
    Navigator.of(context).push(JobDetailPage.route(job));
  }

  Future<void> _selectFacilities(Set<Facility> currentSelection) async {
    final selected = await showMultiSelectDialog<Facility>(
      context: context,
      title: 'Pilih fasilitas yang diperlukan',
      options: Facility.values,
      selected: currentSelection,
      labelFor: (facility) => facility.label,
      iconFor: (facility) => facility.icon,
    );
    if (!mounted || selected == null) return;
    setState(() {
      _selectedFacilities
        ..clear()
        ..addAll(selected);
    });
  }

  Future<void> _openAdvancedFilters(
    List<String> employmentTypes,
    List<String> educationRequirements,
    List<String> experienceRequirements,
    UserDataController userData,
  ) async {
    final selection = await showModalBottomSheet<_AdvancedFilterSelection>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AdvancedFilterSheet(
        query: _query,
        facilities: _selectedFacilities,
        disabilities: _selectedDisabilities,
        workArrangements: _selectedWorkArrangements,
        employmentTypes: _selectedEmploymentTypes,
        availableEmploymentTypes: employmentTypes,
        availableEducationRequirements: educationRequirements,
        availableExperienceRequirements: experienceRequirements,
        minimumSalaryRupiah: _minimumSalaryRupiah,
        educationRequirements: _selectedEducationRequirements,
        experienceRequirements: _selectedExperienceRequirements,
        onlyVerified: _onlyVerified,
        onlyProfileMatch: _onlyProfileMatch,
        wheelchairAccessibleOnly: _wheelchairAccessibleOnly,
        stairsFreeOnly: _stairsFreeOnly,
        nearPublicTransportOnly: _nearPublicTransportOnly,
        savedSearch: userData.savedJobSearch,
        onSaveSearch: userData.saveJobSearch,
        onClearSavedSearch: userData.clearSavedJobSearch,
      ),
    );
    if (!mounted || selection == null) return;
    setState(() {
      _query = selection.query;
      _searchController.value = TextEditingValue(
        text: selection.query,
        selection: TextSelection.collapsed(offset: selection.query.length),
      );
      _selectedFacilities
        ..clear()
        ..addAll(selection.facilities);
      _selectedDisabilities
        ..clear()
        ..addAll(selection.disabilities);
      _selectedWorkArrangements
        ..clear()
        ..addAll(selection.workArrangements);
      _selectedEmploymentTypes
        ..clear()
        ..addAll(selection.employmentTypes);
      _selectedEducationRequirements
        ..clear()
        ..addAll(selection.educationRequirements);
      _selectedExperienceRequirements
        ..clear()
        ..addAll(selection.experienceRequirements);
      _minimumSalaryRupiah = selection.minimumSalaryRupiah;
      _onlyVerified = selection.onlyVerified;
      _onlyProfileMatch = selection.onlyProfileMatch;
      _wheelchairAccessibleOnly = selection.wheelchairAccessibleOnly;
      _stairsFreeOnly = selection.stairsFreeOnly;
      _nearPublicTransportOnly = selection.nearPublicTransportOnly;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<JobCatalog>();
    final userData = context.watch<UserDataController>();
    final employmentTypes = {
      for (final job in catalog.jobs) job.employmentType,
    }.toList();
    final educationRequirements = {
      for (final job in catalog.jobs) job.educationRequirement,
    }.toList();
    final experienceRequirements = {
      for (final job in catalog.jobs) job.experienceRequirement,
    }.toList();
    final savedSearch = userData.savedJobSearch;
    final savedMatchCount = savedSearch == null
        ? 0
        : filterSavedJobSearch(
            catalog.jobs,
            search: savedSearch,
            profileDisabilities: userData.profileDisabilities,
            profileFacilities: userData.profileFacilities,
          ).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Kerja'),
        actions: [
          IconButton(
            tooltip: savedMatchCount == 0
                ? 'Lowongan yang cocok dari filter tersimpan'
                : '$savedMatchCount lowongan cocok dari filter tersimpan',
            onPressed: () =>
                Navigator.of(context).push(SavedSearchAlertsPage.route()),
            icon: Badge(
              isLabelVisible: savedMatchCount > 0,
              label: Text('$savedMatchCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: _buildBody(
        catalog,
        userData,
        employmentTypes,
        educationRequirements,
        experienceRequirements,
      ),
    );
  }

  Widget _buildBody(
    JobCatalog catalog,
    UserDataController userData,
    List<String> employmentTypes,
    List<String> educationRequirements,
    List<String> experienceRequirements,
  ) {
    if (catalog.isLoading && catalog.jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.error != null) {
      return MessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Lowongan belum bisa dimuat',
        message: 'Periksa koneksi Anda, lalu coba lagi.',
        actionLabel: 'Coba lagi',
        onAction: catalog.load,
      );
    }

    final results = filterJobs(
      catalog.jobs,
      query: _query,
      facilities: _selectedFacilities,
      disabilities: _selectedDisabilities,
      workArrangements: _selectedWorkArrangements,
      employmentTypes: _selectedEmploymentTypes,
      educationRequirements: _selectedEducationRequirements,
      experienceRequirements: _selectedExperienceRequirements,
      minimumSalaryRupiah: _minimumSalaryRupiah,
      wheelchairAccessibleOnly: _wheelchairAccessibleOnly,
      stairsFreeOnly: _stairsFreeOnly,
      nearPublicTransportOnly: _nearPublicTransportOnly,
      onlyVerified: _onlyVerified,
      onlyProfileMatch: _onlyProfileMatch,
      profileDisabilities: userData.profileDisabilities,
      profileFacilities: userData.profileFacilities,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: _buildSearchHeader(
                  shownCount: results.length,
                  totalCount: catalog.jobs.length,
                  employmentTypes: employmentTypes,
                  educationRequirements: educationRequirements,
                  experienceRequirements: experienceRequirements,
                  hasProfile: userData.hasAccessibilityProfile,
                  userData: userData,
                ),
              ),
            ),
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: MessageView(
                  icon: Icons.search_off,
                  title: 'Tidak ada lowongan yang cocok',
                  message:
                      'Coba kata kunci lain atau kurangi filter yang dipilih.',
                  actionLabel: _hasActiveFilters ? 'Hapus filter' : null,
                  onAction: _hasActiveFilters ? _clearFilters : null,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final job = results[index];
                    return JobCard(job: job, onTap: () => _openDetail(job));
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader({
    required int shownCount,
    required int totalCount,
    required List<String> employmentTypes,
    required List<String> educationRequirements,
    required List<String> experienceRequirements,
    required bool hasProfile,
    required UserDataController userData,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (value) {
            setState(() => _query = value);
          },
          decoration: InputDecoration(
            labelText: 'Cari posisi, perusahaan, atau lokasi',
            hintText: 'Contoh: customer service, Bandung, Flutter',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_query.isNotEmpty)
                  IconButton(
                    tooltip: 'Hapus kata kunci',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _query = '';
                      });
                    },
                  ),
                IconButton(
                  tooltip: _isListening
                      ? 'Hentikan pencarian suara'
                      : 'Cari dengan suara',
                  onPressed: _toggleVoiceSearch,
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openAdvancedFilters(
                  employmentTypes,
                  educationRequirements,
                  experienceRequirements,
                  userData,
                ),
                icon: const Icon(Icons.tune),
                label: Text(
                  _filterCount == 0
                      ? 'Filter lengkap'
                      : 'Filter lengkap ($_filterCount)',
                ),
              ),
            ),
            if (_onlyProfileMatch) ...[
              const SizedBox(width: 8),
              const Chip(
                avatar: Icon(Icons.person_outline, size: 18),
                label: Text('Profil saya'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            'Kebutuhan aksesibilitas',
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _selectFacilities(_selectedFacilities),
          icon: const Icon(Icons.accessibility_new),
          label: Text(
            _selectedFacilities.isEmpty
                ? 'Pilih fasilitas yang dibutuhkan'
                : 'Fasilitas dipilih (${_selectedFacilities.length})',
          ),
        ),
        const SizedBox(height: 12),
        if (hasProfile)
          Text(
            'Pencarian otomatis mengikuti ${_selectedDisabilities.length} jenis kebutuhan dan ${_selectedFacilities.length} fasilitas dari profil Anda. Lowongan tanpa kecocokan yang tercatat tidak ditampilkan.',
            style: theme.textTheme.bodySmall,
          )
        else
          Text(
            'Simpan kebutuhan Anda di Pengaturan agar aplikasi dapat menghitung kecocokan setiap lowongan.',
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'Menampilkan $shownCount dari $totalCount lowongan',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
            if (_hasActiveFilters)
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Hapus filter'),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _AdvancedFilterSelection {
  const _AdvancedFilterSelection({
    required this.query,
    required this.facilities,
    required this.disabilities,
    required this.workArrangements,
    required this.employmentTypes,
    required this.educationRequirements,
    required this.experienceRequirements,
    required this.minimumSalaryRupiah,
    required this.onlyVerified,
    required this.onlyProfileMatch,
    required this.wheelchairAccessibleOnly,
    required this.stairsFreeOnly,
    required this.nearPublicTransportOnly,
  });

  final String query;
  final Set<Facility> facilities;
  final Set<DisabilityType> disabilities;
  final Set<String> workArrangements;
  final Set<String> employmentTypes;
  final Set<String> educationRequirements;
  final Set<String> experienceRequirements;
  final int? minimumSalaryRupiah;
  final bool onlyVerified;
  final bool onlyProfileMatch;
  final bool wheelchairAccessibleOnly;
  final bool stairsFreeOnly;
  final bool nearPublicTransportOnly;
}

class _AdvancedFilterSheet extends StatefulWidget {
  const _AdvancedFilterSheet({
    required this.query,
    required this.facilities,
    required this.disabilities,
    required this.workArrangements,
    required this.employmentTypes,
    required this.availableEmploymentTypes,
    required this.educationRequirements,
    required this.experienceRequirements,
    required this.availableEducationRequirements,
    required this.availableExperienceRequirements,
    required this.minimumSalaryRupiah,
    required this.onlyVerified,
    required this.onlyProfileMatch,
    required this.wheelchairAccessibleOnly,
    required this.stairsFreeOnly,
    required this.nearPublicTransportOnly,
    required this.savedSearch,
    required this.onSaveSearch,
    required this.onClearSavedSearch,
  });

  final String query;
  final Set<Facility> facilities;
  final Set<DisabilityType> disabilities;
  final Set<String> workArrangements;
  final Set<String> employmentTypes;
  final List<String> availableEmploymentTypes;
  final Set<String> educationRequirements;
  final Set<String> experienceRequirements;
  final List<String> availableEducationRequirements;
  final List<String> availableExperienceRequirements;
  final int? minimumSalaryRupiah;
  final bool onlyVerified;
  final bool onlyProfileMatch;
  final bool wheelchairAccessibleOnly;
  final bool stairsFreeOnly;
  final bool nearPublicTransportOnly;
  final SavedJobSearch? savedSearch;
  final Future<void> Function(SavedJobSearch search) onSaveSearch;
  final Future<void> Function() onClearSavedSearch;

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  late final String _query = widget.query;
  late final Set<Facility> _facilities = {...widget.facilities};
  late final Set<DisabilityType> _disabilities = {...widget.disabilities};
  late final Set<String> _workArrangements = {...widget.workArrangements};
  late final Set<String> _employmentTypes = {...widget.employmentTypes};
  late final Set<String> _educationRequirements = {
    ...widget.educationRequirements,
  };
  late final Set<String> _experienceRequirements = {
    ...widget.experienceRequirements,
  };
  late final TextEditingController _salaryController = TextEditingController(
    text: widget.minimumSalaryRupiah?.toString() ?? '',
  );
  late bool _onlyVerified = widget.onlyVerified;
  late bool _onlyProfileMatch = widget.onlyProfileMatch;
  late bool _wheelchairAccessibleOnly = widget.wheelchairAccessibleOnly;
  late bool _stairsFreeOnly = widget.stairsFreeOnly;
  late bool _nearPublicTransportOnly = widget.nearPublicTransportOnly;

  int? get _minimumSalaryRupiah {
    final value = _salaryController.text.trim();
    return value.isEmpty ? null : int.tryParse(value);
  }

  @override
  void dispose() {
    _salaryController.dispose();
    super.dispose();
  }

  void _apply() {
    Navigator.of(context).pop(
      _AdvancedFilterSelection(
        query: _query,
        facilities: _facilities,
        disabilities: _disabilities,
        workArrangements: _workArrangements,
        employmentTypes: _employmentTypes,
        educationRequirements: _educationRequirements,
        experienceRequirements: _experienceRequirements,
        minimumSalaryRupiah: _minimumSalaryRupiah,
        onlyVerified: _onlyVerified,
        onlyProfileMatch: _onlyProfileMatch,
        wheelchairAccessibleOnly: _wheelchairAccessibleOnly,
        stairsFreeOnly: _stairsFreeOnly,
        nearPublicTransportOnly: _nearPublicTransportOnly,
      ),
    );
  }

  Future<void> _saveSearch() async {
    await widget.onSaveSearch(
      SavedJobSearch(
        query: widget.query,
        facilities: Set<Facility>.of(_facilities),
        disabilities: Set<DisabilityType>.of(_disabilities),
        workArrangements: Set<String>.of(_workArrangements),
        employmentTypes: Set<String>.of(_employmentTypes),
        educationRequirements: Set<String>.of(_educationRequirements),
        experienceRequirements: Set<String>.of(_experienceRequirements),
        minimumSalaryRupiah: _minimumSalaryRupiah,
        onlyVerified: _onlyVerified,
        onlyProfileMatch: _onlyProfileMatch,
        wheelchairAccessibleOnly: _wheelchairAccessibleOnly,
        stairsFreeOnly: _stairsFreeOnly,
        nearPublicTransportOnly: _nearPublicTransportOnly,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pencarian disimpan di perangkat ini. Notifikasi otomatis belum tersedia.',
        ),
      ),
    );
  }

  void _restoreSavedSearch() {
    final savedSearch = widget.savedSearch;
    if (savedSearch == null) return;
    setState(() {
      _facilities
        ..clear()
        ..addAll(savedSearch.facilities);
      _disabilities
        ..clear()
        ..addAll(savedSearch.disabilities);
      _workArrangements
        ..clear()
        ..addAll(savedSearch.workArrangements);
      _employmentTypes
        ..clear()
        ..addAll(savedSearch.employmentTypes);
      _educationRequirements
        ..clear()
        ..addAll(savedSearch.educationRequirements);
      _experienceRequirements
        ..clear()
        ..addAll(savedSearch.experienceRequirements);
      _salaryController.text =
          savedSearch.minimumSalaryRupiah?.toString() ?? '';
      _onlyVerified = savedSearch.onlyVerified;
      _onlyProfileMatch = savedSearch.onlyProfileMatch;
      _wheelchairAccessibleOnly = savedSearch.wheelchairAccessibleOnly;
      _stairsFreeOnly = savedSearch.stairsFreeOnly;
      _nearPublicTransportOnly = savedSearch.nearPublicTransportOnly;
    });
    Navigator.of(context).pop(
      _AdvancedFilterSelection(
        query: savedSearch.query,
        facilities: _facilities,
        disabilities: _disabilities,
        workArrangements: _workArrangements,
        employmentTypes: _employmentTypes,
        educationRequirements: _educationRequirements,
        experienceRequirements: _experienceRequirements,
        minimumSalaryRupiah: _minimumSalaryRupiah,
        onlyVerified: _onlyVerified,
        onlyProfileMatch: _onlyProfileMatch,
        wheelchairAccessibleOnly: _wheelchairAccessibleOnly,
        stairsFreeOnly: _stairsFreeOnly,
        nearPublicTransportOnly: _nearPublicTransportOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter lengkap',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup filter',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Text(
                'Gunakan beberapa filter sekaligus untuk menemukan pekerjaan yang paling sesuai.',
              ),
              const SizedBox(height: 20),
              _FilterGroup(
                title: 'Cara kerja',
                children: [
                  for (final arrangement in WorkArrangement.values)
                    FilterChip(
                      label: Text(arrangement.label),
                      selected: _workArrangements.contains(arrangement.label),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _workArrangements.add(arrangement.label);
                          } else {
                            _workArrangements.remove(arrangement.label);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _FilterGroup(
                title: 'Jenis kontrak',
                children: [
                  for (final type in widget.availableEmploymentTypes)
                    FilterChip(
                      label: Text(type),
                      selected: _employmentTypes.contains(type),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _employmentTypes.add(type);
                          } else {
                            _employmentTypes.remove(type);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _salaryController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 12,
                decoration: const InputDecoration(
                  labelText: 'Gaji minimum per bulan (rupiah)',
                  hintText: 'Contoh: 4500000',
                  helperText:
                      'Lowongan tanpa data gaji bulanan terstruktur tidak ditampilkan.',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              _FilterGroup(
                title: 'Pendidikan',
                children: [
                  for (final requirement
                      in widget.availableEducationRequirements)
                    FilterChip(
                      label: Text(requirement),
                      selected: _educationRequirements.contains(requirement),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _educationRequirements.add(requirement);
                          } else {
                            _educationRequirements.remove(requirement);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _FilterGroup(
                title: 'Pengalaman',
                children: [
                  for (final requirement
                      in widget.availableExperienceRequirements)
                    FilterChip(
                      label: Text(requirement),
                      selected: _experienceRequirements.contains(requirement),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _experienceRequirements.add(requirement);
                          } else {
                            _experienceRequirements.remove(requirement);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _FilterGroup(
                title: 'Jenis disabilitas yang didukung',
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected =
                          await showMultiSelectDialog<DisabilityType>(
                            context: context,
                            title: 'Pilih jenis disabilitas',
                            options: DisabilityType.values,
                            selected: _disabilities,
                            labelFor: (disability) => disability.label,
                            iconFor: (disability) => disability.icon,
                          );
                      if (selected != null && mounted) {
                        setState(() {
                          _disabilities
                            ..clear()
                            ..addAll(selected);
                        });
                      }
                    },
                    icon: const Icon(Icons.accessibility_new),
                    label: Text(
                      _disabilities.isEmpty
                          ? 'Pilih kebutuhan'
                          : 'Dipilih: ${_disabilities.map((item) => item.label).join(', ')}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _FilterGroup(
                title: 'Fasilitas',
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await showMultiSelectDialog<Facility>(
                        context: context,
                        title: 'Pilih fasilitas yang diperlukan',
                        options: Facility.values,
                        selected: _facilities,
                        labelFor: (facility) => facility.label,
                        iconFor: (facility) => facility.icon,
                      );
                      if (selected != null && mounted) {
                        setState(() {
                          _facilities
                            ..clear()
                            ..addAll(selected);
                        });
                      }
                    },
                    icon: const Icon(Icons.domain),
                    label: Text(
                      _facilities.isEmpty
                          ? 'Pilih fasilitas'
                          : 'Dipilih: ${_facilities.map((item) => item.label).join(', ')}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Akses kursi roda tersedia'),
                subtitle: const Text(
                  'Hanya menampilkan lokasi yang mencatat akses kursi roda tersedia.',
                ),
                value: _wheelchairAccessibleOnly,
                onChanged: (value) =>
                    setState(() => _wheelchairAccessibleOnly = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rute bebas tangga'),
                subtitle: const Text(
                  'Informasi yang belum diketahui tidak dianggap memenuhi filter.',
                ),
                value: _stairsFreeOnly,
                onChanged: (value) => setState(() => _stairsFreeOnly = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Transportasi umum dalam jarak 1 km'),
                subtitle: const Text(
                  'Jarak halte/stasiun harus dicantumkan dan maksimal 1 km.',
                ),
                value: _nearPublicTransportOnly,
                onChanged: (value) =>
                    setState(() => _nearPublicTransportOnly = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Hanya lokasi yang informasinya terverifikasi',
                ),
                subtitle: const Text(
                  'Memprioritaskan data dari perusahaan atau lokasi yang sudah diperiksa.',
                ),
                value: _onlyVerified,
                onChanged: (value) => setState(() => _onlyVerified = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Harus cocok dengan profil saya'),
                subtitle: const Text(
                  'Memakai kebutuhan yang Anda simpan di Pengaturan.',
                ),
                value: _onlyProfileMatch,
                onChanged: (value) => setState(() => _onlyProfileMatch = value),
              ),
              const SizedBox(height: 12),
              Text(
                'Pencarian tersimpan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Disimpan di perangkat ini. Notifikasi lowongan otomatis belum tersedia.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              if (widget.savedSearch != null) ...[
                OutlinedButton.icon(
                  onPressed: _restoreSavedSearch,
                  icon: const Icon(Icons.bookmark_outline),
                  label: const Text('Gunakan pencarian tersimpan'),
                ),
                TextButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await widget.onClearSavedSearch();
                    if (!mounted) return;
                    navigator.pop();
                  },
                  child: const Text('Hapus pencarian tersimpan'),
                ),
              ],
              OutlinedButton.icon(
                onPressed: _saveSearch,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(
                  widget.savedSearch == null
                      ? 'Simpan pencarian ini'
                      : 'Perbarui pencarian tersimpan',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _apply,
                  child: const Text('Terapkan filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: children),
      ],
    );
  }
}

bool _sameSet<T>(Set<T> first, Set<T> second) =>
    first.length == second.length && first.containsAll(second);

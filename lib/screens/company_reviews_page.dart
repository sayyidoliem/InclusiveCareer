import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/company.dart';
import '../models/disability.dart';
import '../state/user_data_controller.dart';

/// Ringkasan survei dan pengalaman orang lain terhadap perusahaan.
class CompanyReviewsPage extends StatelessWidget {
  const CompanyReviewsPage({super.key, required this.profile});

  final CompanyProfile profile;

  static Route<void> route(CompanyProfile profile) {
    return MaterialPageRoute<void>(
      builder: (_) => CompanyReviewsPage(profile: profile),
    );
  }

  Future<void> _openSurvey(BuildContext context) async {
    final submitted = await Navigator.of(
      context,
    ).push<bool>(CompanySurveyPage.route(profile.name));
    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Survei Anda disimpan di perangkat ini.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submittedReviews = context
        .watch<UserDataController>()
        .reviewsForCompany(profile.name);
    final reviews = [...profile.reviews, ...submittedReviews];
    final theme = Theme.of(context);
    final averageOverall = _average(reviews, (review) => review.overallRating);
    final averageAccess = _average(
      reviews,
      (review) => review.accessibilityRating,
    );
    final averageRecruitment = _average(
      reviews,
      (review) => review.recruitmentRating,
    );
    final disabilitySummaries = [
      for (final need in DisabilityType.values)
        if (reviews.any((review) => review.supportedNeeds.contains(need)))
          _MetricCard(
            label:
                '${need.label} (${reviews.where((review) => review.supportedNeeds.contains(need)).length} responden)',
            value:
                '${_average(reviews.where((review) => review.supportedNeeds.contains(need)).toList(), (review) => review.accessibilityRating).toStringAsFixed(1)}/5',
            icon: need.icon,
          ),
    ];
    final recommendation = reviews.isEmpty
        ? 0
        : ((reviews.where((review) => review.recommend).length /
                      reviews.length) *
                  100)
              .round();

    return Scaffold(
      appBar: AppBar(title: const Text('Survei perusahaan')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openSurvey(context),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Isi survei anonim'),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            children: [
              Semantics(
                header: true,
                child: Text(profile.name, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: 8),
              Text(profile.about),
              const SizedBox(height: 16),
              Chip(
                avatar: Icon(
                  profile.verified
                      ? Icons.verified_outlined
                      : Icons.help_outline,
                  size: 18,
                ),
                label: Text(
                  profile.verified
                      ? 'Profil perusahaan diverifikasi'
                      : 'Profil perusahaan belum diverifikasi',
                ),
              ),
              if (profile.lastAccessibilityReview case final lastReviewed?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Data akses terakhir diperbarui ${_formatDate(lastReviewed)}.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 12),
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    profile.inclusivePolicy,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  'Ringkasan penilaian',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MetricCard(
                    label: 'Penilaian umum',
                    value: '${averageOverall.toStringAsFixed(1)}/5',
                    icon: Icons.star,
                  ),
                  _MetricCard(
                    label: 'Aksesibilitas',
                    value: '${averageAccess.toStringAsFixed(1)}/5',
                    icon: Icons.accessible,
                  ),
                  _MetricCard(
                    label: 'Proses rekrutmen',
                    value: '${averageRecruitment.toStringAsFixed(1)}/5',
                    icon: Icons.assignment_turned_in_outlined,
                  ),
                  _MetricCard(
                    label: 'Merekomendasikan',
                    value: '$recommendation%',
                    icon: Icons.thumb_up_alt_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${reviews.length} survei tersedia. Penilaian adalah pengalaman responden, bukan jaminan bahwa semua kebutuhan akan terpenuhi.',
                style: theme.textTheme.bodySmall,
              ),
              if (disabilitySummaries.isNotEmpty) ...[
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    'Penilaian berdasarkan kebutuhan',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: disabilitySummaries,
                ),
              ],
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  'Bukti per kategori',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final category in _evidenceCategories) ...[
                        _EvidenceSummary(category: category, reviews: reviews),
                        if (category != _evidenceCategories.last)
                          const Divider(),
                      ],
                    ],
                  ),
                ),
              ),
              if (profile.response?.trim().isNotEmpty ?? false) ...[
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    'Jawaban perusahaan',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(profile.response!),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  'Pengalaman responden',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 12),
              _ReviewList(reviews: reviews),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Untuk menjaga privasi, nama responden tidak ditampilkan. Survei yang dibuat dari aplikasi ini belum diverifikasi oleh perusahaan.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompanySurveyPage extends StatefulWidget {
  const CompanySurveyPage({super.key, required this.companyName});

  final String companyName;

  static Route<bool> route(String companyName) {
    return MaterialPageRoute<bool>(
      builder: (_) => CompanySurveyPage(companyName: companyName),
    );
  }

  @override
  State<CompanySurveyPage> createState() => _CompanySurveyPageState();
}

class _CompanySurveyPageState extends State<CompanySurveyPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _commentController = TextEditingController();
  final Set<DisabilityType> _needs = <DisabilityType>{};
  String _reviewerType = 'Karyawan';
  double _overallRating = 4;
  double _accessibilityRating = 4;
  double _recruitmentRating = 4;
  bool _recommend = true;
  bool _isSaving = false;
  bool _consentGiven = false;
  final Map<String, bool?> _surveyAnswers = {
    'accommodationProvided': null,
    'recruitmentAccessible': null,
    'facilitiesAccessible': null,
    'managerSupport': null,
    'discriminationExperienced': null,
    'complaintHandled': null,
    'jobInformationAccurate': null,
    'companyResponded': null,
  };

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Setujui penggunaan survei anonim sebelum menyimpan.'),
        ),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final review = CompanyReview(
      companyName: widget.companyName,
      reviewerType: _reviewerType,
      reviewerLabel: 'Responden anonim',
      supportedNeeds: _needs,
      overallRating: _overallRating,
      accessibilityRating: _accessibilityRating,
      recruitmentRating: _recruitmentRating,
      recommend: _recommend,
      comment: _commentController.text.trim(),
      submittedAt: DateTime.now(),
      accommodationProvided: _surveyAnswers['accommodationProvided'],
      recruitmentAccessible: _surveyAnswers['recruitmentAccessible'],
      facilitiesAccessible: _surveyAnswers['facilitiesAccessible'],
      managerSupport: _surveyAnswers['managerSupport'],
      discriminationExperienced: _surveyAnswers['discriminationExperienced'],
      complaintHandled: _surveyAnswers['complaintHandled'],
      jobInformationAccurate: _surveyAnswers['jobInformationAccurate'],
      companyResponded: _surveyAnswers['companyResponded'],
    );
    await context.read<UserDataController>().addCompanyReview(review);
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _surveyQuestion(String key, String question) {
    return _SurveyAnswerField(
      question: question,
      answer: _surveyAnswers[key],
      onChanged: (answer) {
        setState(() => _surveyAnswers[key] = answer);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Isi survei anonim')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    widget.companyName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bagikan pengalaman Anda. Jangan menulis nama, alamat, atau informasi kesehatan yang dapat mengungkap identitas.',
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _reviewerType,
                  decoration: const InputDecoration(labelText: 'Peran Anda'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Karyawan',
                      child: Text('Karyawan'),
                    ),
                    DropdownMenuItem(value: 'Pelamar', child: Text('Pelamar')),
                    DropdownMenuItem(
                      value: 'Pekerja lepas',
                      child: Text('Pekerja lepas'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _reviewerType = value);
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Kebutuhan aksesibilitas yang Anda alami (opsional)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final need in DisabilityType.values)
                      FilterChip(
                        avatar: Icon(need.icon, size: 18),
                        label: Text(need.label),
                        selected: _needs.contains(need),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _needs.add(need);
                            } else {
                              _needs.remove(need);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Pengalaman berdasarkan kategori',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _surveyQuestion(
                  'accommodationProvided',
                  'Perusahaan menyediakan akomodasi kerja yang dibutuhkan?',
                ),
                _surveyQuestion(
                  'recruitmentAccessible',
                  'Proses lamaran dan wawancara mudah diakses?',
                ),
                _surveyQuestion(
                  'facilitiesAccessible',
                  'Fasilitas kantor sesuai dengan kebutuhan akses?',
                ),
                _surveyQuestion(
                  'managerSupport',
                  'Atasan dan rekan kerja memberikan dukungan?',
                ),
                _surveyQuestion(
                  'discriminationExperienced',
                  'Apakah Anda mengalami diskriminasi?',
                ),
                _surveyQuestion(
                  'complaintHandled',
                  'Keluhan aksesibilitas ditanggapi dengan baik?',
                ),
                _surveyQuestion(
                  'jobInformationAccurate',
                  'Kondisi kerja sesuai dengan informasi lowongan?',
                ),
                _surveyQuestion(
                  'companyResponded',
                  'Perusahaan menanggapi pertanyaan aksesibilitas?',
                ),
                const SizedBox(height: 20),
                _RatingSlider(
                  label: 'Penilaian umum',
                  value: _overallRating,
                  onChanged: (value) => setState(() => _overallRating = value),
                ),
                _RatingSlider(
                  label: 'Aksesibilitas fasilitas dan akomodasi',
                  value: _accessibilityRating,
                  onChanged: (value) =>
                      setState(() => _accessibilityRating = value),
                ),
                _RatingSlider(
                  label: 'Aksesibilitas proses rekrutmen',
                  value: _recruitmentRating,
                  onChanged: (value) =>
                      setState(() => _recruitmentRating = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Saya merekomendasikan perusahaan ini'),
                  value: _recommend,
                  onChanged: (value) => setState(() => _recommend = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _commentController,
                  minLines: 5,
                  maxLines: 8,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Ceritakan pengalaman Anda',
                    helperText:
                        'Jangan sertakan nama, kontak, atau informasi pribadi. Maksimal 1.000 karakter.',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 20) {
                      return 'Tuliskan setidaknya 20 karakter agar survei bermanfaat.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _consentGiven,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Saya setuju membagikan pengalaman ini secara anonim.',
                  ),
                  subtitle: const Text(
                    'Survei disimpan pada perangkat ini dan belum dikirim ke server.',
                  ),
                  onChanged: _isSaving
                      ? null
                      : (value) =>
                            setState(() => _consentGiven = value ?? false),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _isSaving ? null : _submit,
                  child: Text(_isSaving ? 'Menyimpan...' : 'Simpan survei'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Survei ini disimpan di perangkat ini dan belum dikirim ke server.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurveyAnswerField extends StatelessWidget {
  const _SurveyAnswerField({
    required this.question,
    required this.answer,
    required this.onChanged,
  });

  final String question;
  final bool? answer;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selectedValue = switch (answer) {
      true => 'yes',
      false => 'no',
      null => 'unknown',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: selectedValue,
        decoration: InputDecoration(labelText: question),
        items: const [
          DropdownMenuItem(
            value: 'unknown',
            child: Text('Belum diketahui', overflow: TextOverflow.ellipsis),
          ),
          DropdownMenuItem(value: 'yes', child: Text('Ya')),
          DropdownMenuItem(value: 'no', child: Text('Tidak')),
        ],
        onChanged: (value) {
          onChanged(switch (value) {
            'yes' => true,
            'no' => false,
            _ => null,
          });
        },
      ),
    );
  }
}

class _EvidenceCategory {
  const _EvidenceCategory(this.label, this.answer);

  final String label;
  final bool? Function(CompanyReview review) answer;
}

const _evidenceCategories = [
  _EvidenceCategory('Akomodasi kerja disediakan', _accommodationAnswer),
  _EvidenceCategory('Proses rekrutmen mudah diakses', _recruitmentAnswer),
  _EvidenceCategory('Fasilitas kantor sesuai kebutuhan', _facilitiesAnswer),
  _EvidenceCategory('Atasan dan rekan kerja mendukung', _managerSupportAnswer),
  _EvidenceCategory(
    'Pengalaman diskriminasi dilaporkan',
    _discriminationAnswer,
  ),
  _EvidenceCategory('Keluhan ditangani dengan baik', _complaintAnswer),
  _EvidenceCategory(
    'Informasi lowongan sesuai kondisi kerja',
    _jobAccuracyAnswer,
  ),
  _EvidenceCategory(
    'Perusahaan menanggapi pertanyaan aksesibilitas',
    _companyResponseAnswer,
  ),
];

bool? _accommodationAnswer(CompanyReview review) =>
    review.accommodationProvided;
bool? _recruitmentAnswer(CompanyReview review) => review.recruitmentAccessible;
bool? _facilitiesAnswer(CompanyReview review) => review.facilitiesAccessible;
bool? _managerSupportAnswer(CompanyReview review) => review.managerSupport;
bool? _discriminationAnswer(CompanyReview review) =>
    review.discriminationExperienced;
bool? _complaintAnswer(CompanyReview review) => review.complaintHandled;
bool? _jobAccuracyAnswer(CompanyReview review) => review.jobInformationAccurate;
bool? _companyResponseAnswer(CompanyReview review) => review.companyResponded;

class _EvidenceSummary extends StatelessWidget {
  const _EvidenceSummary({required this.category, required this.reviews});

  final _EvidenceCategory category;
  final List<CompanyReview> reviews;

  @override
  Widget build(BuildContext context) {
    final yes = reviews
        .where((review) => category.answer(review) == true)
        .length;
    final no = reviews
        .where((review) => category.answer(review) == false)
        .length;
    final unknown = reviews.length - yes - no;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(category.label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            reviews.isEmpty
                ? 'Belum ada responden.'
                : '$yes menjawab ya · $no menjawab tidak · '
                      '$unknown belum menjawab / belum diketahui '
                      '(${reviews.length} responden)',
          ),
        ],
      ),
    );
  }
}

class _RatingSlider extends StatelessWidget {
  const _RatingSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.round()} dari 5'),
        Slider(
          value: value,
          min: 1,
          max: 5,
          divisions: 4,
          label: '${value.round()} dari 5',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final CompanyReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${review.reviewerType} · anonim',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Chip(
                  avatar: Icon(
                    review.verified
                        ? Icons.verified_outlined
                        : Icons.help_outline,
                    size: 18,
                  ),
                  label: Text(
                    review.verified ? 'Terverifikasi' : 'Belum diverifikasi',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Umum ${review.overallRating.toStringAsFixed(1)}/5 · Aksesibilitas ${review.accessibilityRating.toStringAsFixed(1)}/5 · Rekrutmen ${review.recruitmentRating.toStringAsFixed(1)}/5',
            ),
            const SizedBox(height: 10),
            Text(review.comment),
            const SizedBox(height: 10),
            if (review.supportedNeeds.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final need in review.supportedNeeds)
                    Chip(
                      avatar: Icon(need.icon, size: 16),
                      label: Text(need.label),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text('Jawaban survei per kategori'),
              children: [
                for (final category in _evidenceCategories)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(category.label),
                    trailing: Text(_answerLabel(category.answer(review))),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${review.recommend ? 'Merekomendasikan' : 'Tidak merekomendasikan'} · ${_formatDate(review.submittedAt)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewList extends StatefulWidget {
  const _ReviewList({required this.reviews});

  final List<CompanyReview> reviews;

  @override
  State<_ReviewList> createState() => _ReviewListState();
}

class _ReviewListState extends State<_ReviewList> {
  final TextEditingController _searchController = TextEditingController();
  String _reviewerType = 'Semua';
  String _verification = 'Semua';
  DisabilityType? _selectedNeed;
  bool _newestFirst = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewerTypes = {
      for (final review in widget.reviews) review.reviewerType,
    }.toList()..sort();
    final needs = {
      for (final review in widget.reviews) ...review.supportedNeeds,
    }.toList()..sort((first, second) => first.index.compareTo(second.index));
    final query = _searchController.text.trim().toLowerCase();
    final filteredReviews =
        widget.reviews.where((review) {
          if (_reviewerType != 'Semua' &&
              review.reviewerType != _reviewerType) {
            return false;
          }
          if (_verification == 'Terverifikasi' && !review.verified) {
            return false;
          }
          if (_verification == 'Belum diverifikasi' && review.verified) {
            return false;
          }
          if (_selectedNeed != null &&
              !review.supportedNeeds.contains(_selectedNeed)) {
            return false;
          }
          if (query.isNotEmpty &&
              !'${review.comment} ${review.reviewerType} ${review.reviewerLabel}'
                  .toLowerCase()
                  .contains(query)) {
            return false;
          }
          return true;
        }).toList()..sort(
          (first, second) => _newestFirst
              ? second.submittedAt.compareTo(first.submittedAt)
              : first.submittedAt.compareTo(second.submittedAt),
        );

    if (widget.reviews.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Belum ada survei. Jadilah orang pertama yang membagikan pengalaman Anda.',
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: 'Cari kata dalam pengalaman',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian ulasan',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _reviewerType,
          decoration: const InputDecoration(labelText: 'Pengalaman dari'),
          items: [
            const DropdownMenuItem(value: 'Semua', child: Text('Semua peran')),
            for (final type in reviewerTypes)
              DropdownMenuItem(value: type, child: Text(type)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _reviewerType = value);
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _verification,
          decoration: const InputDecoration(labelText: 'Status pengalaman'),
          items: const [
            DropdownMenuItem(value: 'Semua', child: Text('Semua status')),
            DropdownMenuItem(
              value: 'Terverifikasi',
              child: Text('Terverifikasi'),
            ),
            DropdownMenuItem(
              value: 'Belum diverifikasi',
              child: Text('Belum diverifikasi'),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _verification = value);
          },
        ),
        if (needs.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Kebutuhan akses',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Semua'),
                selected: _selectedNeed == null,
                onSelected: (_) => setState(() => _selectedNeed = null),
              ),
              for (final need in needs)
                ChoiceChip(
                  avatar: Icon(need.icon, size: 18),
                  label: Text(need.label),
                  selected: _selectedNeed == need,
                  onSelected: (selected) {
                    setState(() => _selectedNeed = selected ? need : null);
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  '${filteredReviews.length} dari ${widget.reviews.length} pengalaman',
                ),
              ),
            ),
            IconButton(
              tooltip: _newestFirst
                  ? 'Urutkan dari yang terlama'
                  : 'Urutkan dari yang terbaru',
              onPressed: () => setState(() => _newestFirst = !_newestFirst),
              icon: Icon(
                _newestFirst ? Icons.south : Icons.north,
                semanticLabel: _newestFirst
                    ? 'Terbaru lebih dahulu'
                    : 'Terlama lebih dahulu',
              ),
            ),
          ],
        ),
        if (filteredReviews.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tidak ada pengalaman yang sesuai dengan filter. Coba ubah atau hapus filter.',
              ),
            ),
          )
        else
          for (final review in filteredReviews) ...[
            _ReviewCard(review: review),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

String _answerLabel(bool? answer) => switch (answer) {
  true => 'Ya',
  false => 'Tidak',
  null => 'Belum diketahui',
};

double _average(
  List<CompanyReview> reviews,
  double Function(CompanyReview review) selector,
) {
  if (reviews.isEmpty) return 0;
  var total = 0.0;
  for (final review in reviews) {
    total += selector(review);
  }
  return total / reviews.length;
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

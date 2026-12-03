import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/company.dart';
import '../models/job.dart';
import '../state/accessibility_controller.dart';
import '../state/user_data_controller.dart';
import '../utils/accessibility_feedback.dart';
import '../utils/job_compatibility.dart';
import '../widgets/job_location_map.dart';
import 'apply_page.dart';
import 'company_reviews_page.dart';
import 'location_page.dart';
import 'ai_chat_page.dart';

/// Detail lowongan dengan gambaran pekerjaan, lokasi, dan survei perusahaan.
class JobDetailPage extends StatelessWidget {
  const JobDetailPage({super.key, required this.job});

  final Job job;

  static Route<void> route(Job job) {
    return MaterialPageRoute<void>(builder: (_) => JobDetailPage(job: job));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userData = context.watch<UserDataController>();
    final simpleLanguage = context
        .watch<AccessibilityController>()
        .settings
        .simpleLanguage;
    final isSaved = userData.isSaved(job.id);
    final hasApplied = userData.hasApplied(job.id);
    final compatibility = evaluateJobCompatibility(
      job,
      disabilities: userData.profileDisabilities,
      facilities: userData.profileFacilities,
    );
    final companyProfile = job.companyProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Lowongan'),
        actions: [
          IconButton(
            tooltip: 'Bacakan lowongan (Text-to-Speech)',
            icon: const Icon(Icons.volume_up),
            onPressed: () {
              AccessibilityFeedbackService.instance.triggerHaptic(context);
              AccessibilityFeedbackService.instance.speak(
                context,
                '${job.title} di ${job.company}. '
                'Lokasi ${job.location}. '
                'Gaji ${job.salaryText}. '
                '${job.description}',
                force: true,
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: hasApplied
                      ? null
                      : () => Navigator.of(context).push(ApplyPage.route(job)),
                  child: Text(hasApplied ? 'Draf tersimpan' : 'Lamar sekarang'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.read<UserDataController>().toggleSaved(job.id),
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                  label: Text(
                    isSaved ? 'Hapus dari tersimpan' : 'Simpan lowongan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            key: const ValueKey('job-detail-list'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Semantics(
                header: true,
                child: Text(job.title, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: 8),
              Text(job.company, style: theme.textTheme.titleMedium),
              if (simpleLanguage) ...[
                const SizedBox(height: 16),
                _SimpleLanguageSummary(job: job),
              ],
              const SizedBox(height: 16),
              _InfoRow(icon: Icons.place_outlined, text: job.location),
              _InfoRow(
                icon: Icons.work_outline,
                text: '${job.employmentType} · ${job.workArrangement.label}',
              ),
              _InfoRow(icon: Icons.payments_outlined, text: job.salaryText),
              const SizedBox(height: 20),
              _CompatibilityCard(compatibility: compatibility),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    AccessibilityFeedbackService.instance.triggerHaptic(
                      context,
                    );
                    Navigator.of(context).push(
                      AiChatPage.route(
                        jobContext: '${job.title} di ${job.company}',
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Tanya dengan AI tentang lowongan ini'),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Gambaran pekerjaan'),
              Text(job.description),
              const SizedBox(height: 16),
              if (job.dailyTasks.isNotEmpty) ...[
                const _SubsectionTitle('Aktivitas sehari-hari'),
                _BulletList(items: job.dailyTasks),
                const SizedBox(height: 16),
              ],
              if (job.workEnvironment.isNotEmpty) ...[
                const _SubsectionTitle('Kondisi lingkungan kerja'),
                _BulletList(items: job.workEnvironment),
                const SizedBox(height: 16),
              ],
              const _SubsectionTitle('Aktivitas fisik'),
              _InfoRow(
                icon: Icons.accessibility_new,
                text: job.physicalActivity,
              ),
              _InfoRow(
                icon: Icons.fitness_center_outlined,
                text: 'Mengangkat barang: ${job.liftingRequirement}',
              ),
              const SizedBox(height: 8),
              _InfoRow(icon: Icons.schedule, text: job.scheduleText),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.school_outlined,
                text: 'Pendidikan: ${job.educationRequirement}',
              ),
              _InfoRow(
                icon: Icons.workspace_premium_outlined,
                text: 'Pengalaman: ${job.experienceRequirement}',
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Fasilitas dan akomodasi'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final facility in job.facilities)
                    Chip(
                      avatar: Icon(facility.icon, size: 18),
                      label: Text(facility.label),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _InfoPanel(
                icon: Icons.accessibility_new,
                title: 'Catatan aksesibilitas',
                text: job.accessibilityNote,
              ),
              const SizedBox(height: 16),
              const _SubsectionTitle('Dukungan yang tercatat'),
              if (job.supportedDisabilities.isEmpty)
                const Text('Belum ada jenis kebutuhan yang dicantumkan.')
              else
                _BulletList(
                  items: [
                    for (final need in job.supportedDisabilities) need.label,
                  ],
                  icon: Icons.check_circle_outline,
                ),
              const SizedBox(height: 24),
              const _SectionTitle('Lokasi dan cara ke sana'),
              if (job.workArrangement == WorkArrangement.remote)
                const Text(
                  'Pekerjaan ini jarak jauh, jadi tidak ada kantor yang perlu dipetakan.',
                )
              else ...[
                JobLocationMap(
                  job: job,
                  onTap: () =>
                      Navigator.of(context).push(LocationPage.route(job)),
                ),
                const SizedBox(height: 8),
              ],
              Card(
                child: ListTile(
                  leading: const Icon(Icons.directions),
                  title: Text(job.locationAccess.address),
                  subtitle: Text(
                    '${job.locationAccess.verificationStatus.label}. Lihat akses masuk, transportasi, dan rute.',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.of(context).push(LocationPage.route(job)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).push(LocationPage.route(job)),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Lihat cara ke lokasi'),
                ),
              ),
              if (companyProfile != null) ...[
                const SizedBox(height: 24),
                const _SectionTitle('Apakah perusahaan ini cocok?'),
                _CompanySummary(
                  profile: companyProfile,
                  onOpenReviews: () => Navigator.of(
                    context,
                  ).push(CompanyReviewsPage.route(companyProfile)),
                ),
              ],
              const SizedBox(height: 24),
              const _SectionTitle('Syarat wajib'),
              _BulletList(items: job.requirements),
              if (job.preferredRequirements.isNotEmpty) ...[
                const SizedBox(height: 16),
                const _SubsectionTitle('Syarat tambahan, bukan wajib'),
                _BulletList(
                  items: job.preferredRequirements,
                  icon: Icons.add_circle_outline,
                ),
              ],
              const SizedBox(height: 24),
              const _SectionTitle('Tahapan rekrutmen dan bentuk tes'),
              Text('Bentuk tes: ${job.assessmentFormat}'),
              const SizedBox(height: 8),
              if (job.recruitmentStages.isNotEmpty)
                _BulletList(items: job.recruitmentStages),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SimpleLanguageSummary extends StatelessWidget {
  const _SimpleLanguageSummary({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Ringkasan bahasa sederhana',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text('Tugas utama: ${job.description}'),
            const SizedBox(height: 6),
            Text('Cara kerja: ${job.workArrangement.label}.'),
            Text('Jadwal: ${job.scheduleText}'),
            Text('Gaji: ${job.salaryText}'),
            Text('Kegiatan fisik: ${job.physicalActivity}'),
          ],
        ),
      ),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  const _CompatibilityCard({required this.compatibility});

  final JobCompatibility compatibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (compatibility.status) {
      CompatibilityStatus.suitable => theme.colorScheme.primary,
      CompatibilityStatus.partiallySuitable =>
        theme.colorScheme.onSecondaryContainer,
      CompatibilityStatus.unsuitable => theme.colorScheme.error,
      CompatibilityStatus.insufficientInformation =>
        theme.colorScheme.onSurfaceVariant,
    };
    return Card(
      color: compatibility.hasProfile
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fact_check_outlined, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Kecocokan dengan kebutuhan Anda',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(compatibility.label),
            if (compatibility.missingItems.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Belum sesuai:', style: theme.textTheme.titleSmall),
              for (final item in compatibility.missingItems) Text('• $item'),
            ],
            if (compatibility.matchedItems.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Yang sudah sesuai:', style: theme.textTheme.titleSmall),
              for (final item in compatibility.matchedItems) Text('• $item'),
            ],
            if (compatibility.unknownItems.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Informasi yang perlu ditanyakan:',
                style: theme.textTheme.titleSmall,
              ),
              for (final item in compatibility.unknownItems) Text('• $item'),
            ],
            if (!compatibility.hasProfile)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Simpan jenis kebutuhan dan fasilitas Anda di Pengaturan untuk melihat perbandingan otomatis.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompanySummary extends StatelessWidget {
  const _CompanySummary({required this.profile, required this.onOpenReviews});

  final CompanyProfile profile;
  final VoidCallback onOpenReviews;

  @override
  Widget build(BuildContext context) {
    final reviews = profile.reviews;
    final average = reviews.isEmpty
        ? 0.0
        : reviews.fold<double>(
                0,
                (total, review) => total + review.overallRating,
              ) /
              reviews.length;
    final recommendation = reviews.isEmpty
        ? 0
        : ((reviews.where((review) => review.recommend).length /
                      reviews.length) *
                  100)
              .round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.business_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    profile.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (profile.verified)
                  const Tooltip(
                    message: 'Profil perusahaan diverifikasi',
                    child: Icon(Icons.verified_outlined),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(profile.inclusivePolicy),
            const SizedBox(height: 10),
            Text(
              '${average.toStringAsFixed(1)}/5 dari ${reviews.length} survei · $recommendation% merekomendasikan',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenReviews,
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Lihat pengalaman dan isi survei'),
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              'Kontak rekrutmen: ${profile.recruitmentContact}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  final uri = Uri(
                    scheme: 'mailto',
                    path: profile.recruitmentContact,
                  );
                  final opened = await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Aplikasi email tidak dapat dibuka.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.email_outlined),
                label: const Text('Tanya kebutuhan aksesibilitas'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _SubsectionTitle extends StatelessWidget {
  const _SubsectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({
    required this.items,
    this.icon = Icons.check_circle_outline,
  });

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

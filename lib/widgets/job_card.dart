import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/company.dart';
import '../models/job.dart';
import '../state/user_data_controller.dart';
import '../utils/accessibility_feedback.dart';
import '../utils/job_compatibility.dart';

/// Ringkasan lowongan. Ketuk kartu untuk membuka detail.
class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, required this.onTap});

  final Job job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userData = context.watch<UserDataController>();
    final isSaved = userData.isSaved(job.id);
    final compatibility = evaluateJobCompatibility(
      job,
      disabilities: userData.profileDisabilities,
      facilities: userData.profileFacilities,
    );
    final reviewCount = job.companyProfile?.reviews.length ?? 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AccessibilityFeedbackService.instance.triggerHaptic(context);
          AccessibilityFeedbackService.instance.speak(
            context,
            '${job.title} di ${job.company}',
          );
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        job.title,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip:
                        isSaved ? 'Hapus dari tersimpan' : 'Simpan lowongan',
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    onPressed: () => context
                        .read<UserDataController>()
                        .toggleSaved(job.id),
                  ),
                ],
              ),
              Text(job.company, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              Text('${job.location} · ${job.workArrangement.label}'),
              const SizedBox(height: 4),
              Text('${job.employmentType} · ${job.salaryText}'),
              const SizedBox(height: 8),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              if (reviewCount > 0)
                Row(
                  children: [
                    const Icon(Icons.star, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${_averageRating(job.companyProfile!.reviews).toStringAsFixed(1)} · $reviewCount survei',
                    ),
                  ],
                ),
              if (compatibility.hasProfile) ...[
                const SizedBox(height: 8),
                Semantics(
                  label: 'Kecocokan profil: ${compatibility.label}',
                  child: Text(
                    compatibility.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      // secondary = Career Green tone (006E2C light / 6DDD81 dark)
                      // tertiary  = Empower Orange tone (8A4300 light / FFB786 dark)
                      color: switch (compatibility.status) {
                        CompatibilityStatus.suitable =>
                          theme.colorScheme.secondary,
                        CompatibilityStatus.partiallySuitable =>
                          theme.colorScheme.tertiary,
                        CompatibilityStatus.unsuitable =>
                          theme.colorScheme.error,
                        CompatibilityStatus.insufficientInformation =>
                          theme.colorScheme.onSurfaceVariant,
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final facility in job.facilities.take(5))
                    Chip(
                      avatar: Icon(facility.icon, size: 18),
                      label: Text(facility.label),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (job.facilities.length > 5)
                    Chip(
                      label: Text('+${job.facilities.length - 5} fasilitas'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

double _averageRating(List<CompanyReview> reviews) {
  if (reviews.isEmpty) return 0;
  var total = 0.0;
  for (final review in reviews) {
    total += review.overallRating;
  }
  return total / reviews.length;
}

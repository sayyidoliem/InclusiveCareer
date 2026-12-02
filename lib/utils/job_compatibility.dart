import '../models/disability.dart';
import '../models/facility.dart';
import '../models/job.dart';

enum CompatibilityStatus {
  suitable('Sesuai'),
  partiallySuitable('Sebagian sesuai'),
  unsuitable('Belum sesuai'),
  insufficientInformation('Informasi belum cukup');

  const CompatibilityStatus(this.label);

  final String label;
}

/// Hasil perbandingan kondisi lowongan dengan profil kebutuhan pengguna.
class JobCompatibility {
  const JobCompatibility({
    required this.score,
    required this.label,
    required this.matchedItems,
    required this.missingItems,
    required this.unknownItems,
    required this.hasProfile,
    required this.status,
  });

  final int score;
  final String label;
  final List<String> matchedItems;
  final List<String> missingItems;
  final List<String> unknownItems;
  final bool hasProfile;
  final CompatibilityStatus status;

  bool get isFullyCompatible =>
      hasProfile &&
      status == CompatibilityStatus.suitable &&
      missingItems.isEmpty &&
      unknownItems.isEmpty;
}

JobCompatibility evaluateJobCompatibility(
  Job job, {
  Set<DisabilityType> disabilities = const {},
  Set<Facility> facilities = const {},
}) {
  final hasProfile = disabilities.isNotEmpty || facilities.isNotEmpty;
  if (!hasProfile) {
    return const JobCompatibility(
      score: 0,
      label: 'Lengkapi profil untuk melihat kecocokan',
      matchedItems: <String>[],
      missingItems: <String>[],
      unknownItems: <String>[],
      hasProfile: false,
      status: CompatibilityStatus.insufficientInformation,
    );
  }

  final matched = <String>[];
  final missing = <String>[];
  final unknown = <String>[];
  var totalCriteria = 0;
  var matchedCriteria = 0;

  for (final need in disabilities) {
    totalCriteria++;
    if (job.supportedDisabilities.contains(need)) {
      matchedCriteria++;
      matched.add(need.label);
    } else if (job.unsupportedDisabilities.contains(need)) {
      missing.add('Dukungan untuk ${need.label.toLowerCase()} belum tersedia');
    } else {
      unknown.add('Dukungan untuk ${need.label.toLowerCase()} belum diketahui');
    }
  }

  for (final facility in facilities) {
    totalCriteria++;
    if (job.facilities.contains(facility)) {
      matchedCriteria++;
      matched.add(facility.label);
    } else if (job.unavailableFacilities.contains(facility)) {
      missing.add('${facility.label} tidak tersedia');
    } else {
      unknown.add('${facility.label} belum diketahui');
    }
  }

  final score = totalCriteria == 0
      ? 0
      : ((matchedCriteria / totalCriteria) * 100).round();
  final status = missing.isNotEmpty && matched.isEmpty
      ? CompatibilityStatus.unsuitable
      : missing.isNotEmpty || (matched.isNotEmpty && unknown.isNotEmpty)
          ? CompatibilityStatus.partiallySuitable
          : unknown.isNotEmpty
              ? CompatibilityStatus.insufficientInformation
              : CompatibilityStatus.suitable;

  return JobCompatibility(
    score: score,
    label: status.label,
    matchedItems: matched,
    missingItems: missing,
    unknownItems: unknown,
    hasProfile: true,
    status: status,
  );
}

bool jobMatchesProfile(
  Job job, {
  Set<DisabilityType> disabilities = const {},
  Set<Facility> facilities = const {},
}) {
  if (disabilities.isEmpty && facilities.isEmpty) return true;
  return disabilities.every(job.supportedDisabilities.contains) &&
      facilities.every(job.facilities.contains);
}

import '../models/disability.dart';
import '../models/facility.dart';
import '../models/job.dart';
import '../models/saved_job_search.dart';
import 'job_compatibility.dart';

/// Menyaring lowongan berdasarkan teks, kebutuhan, cara kerja, dan verifikasi.
List<Job> filterJobs(
  List<Job> jobs, {
  String query = '',
  Set<Facility> facilities = const {},
  Set<DisabilityType> disabilities = const {},
  Set<String> workArrangements = const {},
  Set<String> employmentTypes = const {},
  Set<String> educationRequirements = const {},
  Set<String> experienceRequirements = const {},
  int? minimumSalaryRupiah,
  bool wheelchairAccessibleOnly = false,
  bool stairsFreeOnly = false,
  bool nearPublicTransportOnly = false,
  bool onlyVerified = false,
  bool onlyProfileMatch = false,
  Set<DisabilityType> profileDisabilities = const {},
  Set<Facility> profileFacilities = const {},
}) {
  final keywords = query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  return jobs.where((job) {
    if (facilities.isNotEmpty && !job.facilities.containsAll(facilities)) {
      return false;
    }

    if (disabilities.isNotEmpty &&
        !job.supportedDisabilities.containsAll(disabilities)) {
      return false;
    }
    if (workArrangements.isNotEmpty &&
        !workArrangements.contains(job.workArrangement.label)) {
      return false;
    }
    if (employmentTypes.isNotEmpty &&
        !employmentTypes.contains(job.employmentType)) {
      return false;
    }
    if (educationRequirements.isNotEmpty &&
        !educationRequirements.contains(job.educationRequirement)) {
      return false;
    }
    if (experienceRequirements.isNotEmpty &&
        !experienceRequirements.contains(job.experienceRequirement)) {
      return false;
    }
    if (minimumSalaryRupiah != null &&
        (job.minimumSalaryRupiah == null ||
            job.minimumSalaryRupiah! < minimumSalaryRupiah)) {
      return false;
    }
    if (wheelchairAccessibleOnly &&
        job.locationAccess.wheelchairFriendly != true) {
      return false;
    }
    if (stairsFreeOnly && job.locationAccess.stairsFree != true) {
      return false;
    }
    if (nearPublicTransportOnly &&
        (job.locationAccess.nearbyTransitDistanceMeters == null ||
            job.locationAccess.nearbyTransitDistanceMeters! > 1000)) {
      return false;
    }
    if (onlyVerified &&
        job.locationAccess.verificationStatus.name == 'notVerified' &&
        !(job.companyProfile?.verified ?? false)) {
      return false;
    }
    if (onlyProfileMatch &&
        !jobMatchesProfile(
          job,
          disabilities: profileDisabilities,
          facilities: profileFacilities,
        )) {
      return false;
    }
    if (keywords.isEmpty) return true;

    final haystack = [
      job.title,
      job.company,
      job.location,
      job.description,
      job.scheduleText,
      ...job.dailyTasks,
      ...job.workEnvironment,
      ...job.requirements,
      ...job.facilities.map((facility) => facility.label),
      ...job.supportedDisabilities.map((need) => need.label),
    ].join(' ').toLowerCase();

    return keywords.every((word) => haystack.contains(word));
  }).toList();
}

/// Menggunakan kembali seluruh kriteria dari satu pencarian yang tersimpan.
List<Job> filterSavedJobSearch(
  List<Job> jobs, {
  required SavedJobSearch search,
  Set<DisabilityType> profileDisabilities = const {},
  Set<Facility> profileFacilities = const {},
}) {
  return filterJobs(
    jobs,
    query: search.query,
    facilities: search.facilities,
    disabilities: search.disabilities,
    workArrangements: search.workArrangements,
    employmentTypes: search.employmentTypes,
    educationRequirements: search.educationRequirements,
    experienceRequirements: search.experienceRequirements,
    minimumSalaryRupiah: search.minimumSalaryRupiah,
    wheelchairAccessibleOnly: search.wheelchairAccessibleOnly,
    stairsFreeOnly: search.stairsFreeOnly,
    nearPublicTransportOnly: search.nearPublicTransportOnly,
    onlyVerified: search.onlyVerified,
    onlyProfileMatch: search.onlyProfileMatch,
    profileDisabilities: profileDisabilities,
    profileFacilities: profileFacilities,
  );
}

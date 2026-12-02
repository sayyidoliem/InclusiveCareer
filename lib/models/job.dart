import 'package:flutter/foundation.dart';

import 'company.dart';
import 'disability.dart';
import 'facility.dart';
import 'location_access.dart';

enum WorkArrangement {
  remote('Jarak jauh'),
  hybrid('Hibrida'),
  onSite('Di kantor');

  const WorkArrangement(this.label);

  final String label;
}

@immutable
class Job {
  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.employmentType,
    required this.salaryText,
    required this.description,
    required this.requirements,
    required this.facilities,
    required this.accessibilityNote,
    this.workArrangement = WorkArrangement.onSite,
    this.dailyTasks = const <String>[],
    this.workEnvironment = const <String>[],
    this.physicalActivity = 'Belum dicantumkan.',
    this.liftingRequirement = 'Belum dicantumkan.',
    this.scheduleText = 'Informasi jadwal belum tersedia.',
    this.educationRequirement = 'Tidak dicantumkan.',
    this.experienceRequirement = 'Tidak dicantumkan.',
    this.preferredRequirements = const <String>[],
    this.recruitmentStages = const <String>[],
    this.assessmentFormat = 'Tahapan dan bentuk tes belum dicantumkan.',
    this.minimumSalaryRupiah,
    this.supportedDisabilities = const <DisabilityType>{},
    this.unsupportedDisabilities = const <DisabilityType>{},
    this.unavailableFacilities = const <Facility>{},
    this.locationAccess = const LocationAccess(
      address: 'Informasi alamat belum tersedia.',
      mapQuery: '',
    ),
    this.companyProfile,
    this.postedAt,
  });

  final String id;
  final String title;
  final String company;
  final String location;
  final String employmentType;
  final String salaryText;
  final String description;
  final List<String> requirements;
  final Set<Facility> facilities;
  final String accessibilityNote;
  final WorkArrangement workArrangement;
  final List<String> dailyTasks;
  final List<String> workEnvironment;
  final String physicalActivity;
  final String liftingRequirement;
  final String scheduleText;
  final String educationRequirement;
  final String experienceRequirement;
  final List<String> preferredRequirements;
  final List<String> recruitmentStages;
  final String assessmentFormat;
  final int? minimumSalaryRupiah;
  final Set<DisabilityType> supportedDisabilities;
  final Set<DisabilityType> unsupportedDisabilities;
  final Set<Facility> unavailableFacilities;
  final LocationAccess locationAccess;
  final CompanyProfile? companyProfile;
  final DateTime? postedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'company': company,
    'location': location,
    'employmentType': employmentType,
    'salaryText': salaryText,
    'description': description,
    'requirements': requirements,
    'facilities': [for (final facility in facilities) facility.name],
    'accessibilityNote': accessibilityNote,
    'workArrangement': workArrangement.name,
    'dailyTasks': dailyTasks,
    'workEnvironment': workEnvironment,
    'physicalActivity': physicalActivity,
    'liftingRequirement': liftingRequirement,
    'scheduleText': scheduleText,
    'educationRequirement': educationRequirement,
    'experienceRequirement': experienceRequirement,
    'preferredRequirements': preferredRequirements,
    'recruitmentStages': recruitmentStages,
    'assessmentFormat': assessmentFormat,
    'minimumSalaryRupiah': minimumSalaryRupiah,
    'supportedDisabilities': [
      for (final disability in supportedDisabilities) disability.name,
    ],
    'unsupportedDisabilities': [
      for (final disability in unsupportedDisabilities) disability.name,
    ],
    'unavailableFacilities': [
      for (final facility in unavailableFacilities) facility.name,
    ],
    'locationAccess': locationAccess.toJson(),
    'companyProfile': companyProfile?.toJson(),
    'postedAt': postedAt?.toIso8601String(),
  };

  factory Job.fromJson(Map<String, dynamic> json) {
    final rawLocationAccess = json['locationAccess'];
    final rawCompanyProfile = json['companyProfile'];
    if (rawLocationAccess is! Map ||
        (rawCompanyProfile != null && rawCompanyProfile is! Map)) {
      throw const FormatException('Job contains an invalid nested object.');
    }

    return Job(
      id: json['id'] as String,
      title: json['title'] as String,
      company: json['company'] as String,
      location: json['location'] as String,
      employmentType: json['employmentType'] as String,
      salaryText: json['salaryText'] as String,
      description: json['description'] as String,
      requirements: _readStringList(json['requirements']),
      facilities: _readEnumSet(json['facilities'], Facility.values),
      accessibilityNote: json['accessibilityNote'] as String,
      workArrangement: _readEnum(
        json['workArrangement'],
        WorkArrangement.values,
      ),
      dailyTasks: _readStringList(json['dailyTasks']),
      workEnvironment: _readStringList(json['workEnvironment']),
      physicalActivity:
          json['physicalActivity'] as String? ?? 'Belum dicantumkan.',
      liftingRequirement:
          json['liftingRequirement'] as String? ?? 'Belum dicantumkan.',
      scheduleText:
          json['scheduleText'] as String? ?? 'Informasi jadwal belum tersedia.',
      educationRequirement:
          json['educationRequirement'] as String? ?? 'Tidak dicantumkan.',
      experienceRequirement:
          json['experienceRequirement'] as String? ?? 'Tidak dicantumkan.',
      preferredRequirements: _readStringList(json['preferredRequirements']),
      recruitmentStages: _readStringList(json['recruitmentStages']),
      assessmentFormat:
          json['assessmentFormat'] as String? ??
          'Tahapan dan bentuk tes belum dicantumkan.',
      minimumSalaryRupiah: (json['minimumSalaryRupiah'] as num?)?.toInt(),
      supportedDisabilities: _readEnumSet(
        json['supportedDisabilities'],
        DisabilityType.values,
      ),
      unsupportedDisabilities: _readEnumSet(
        json['unsupportedDisabilities'],
        DisabilityType.values,
      ),
      unavailableFacilities: _readEnumSet(
        json['unavailableFacilities'],
        Facility.values,
      ),
      locationAccess: LocationAccess.fromJson(
        Map<String, dynamic>.from(rawLocationAccess),
      ),
      companyProfile: rawCompanyProfile == null
          ? null
          : CompanyProfile.fromJson(
              Map<String, dynamic>.from(rawCompanyProfile as Map),
            ),
      postedAt: json['postedAt'] == null
          ? null
          : DateTime.parse(json['postedAt'] as String),
    );
  }
}

List<String> _readStringList(Object? value) {
  if (value == null) return const [];
  if (value is! List || value.any((item) => item is! String)) {
    throw const FormatException('Expected a list of strings.');
  }
  return value.cast<String>();
}

Set<T> _readEnumSet<T extends Enum>(Object? value, List<T> values) {
  if (value == null) return <T>{};
  if (value is! List || value.any((item) => item is! String)) {
    throw const FormatException('Expected a list of enum names.');
  }
  final names = value.cast<String>();
  return {
    for (final name in names)
      values.firstWhere(
        (item) => item.name == name,
        orElse: () => throw FormatException('Unknown enum value: $name'),
      ),
  };
}

T _readEnum<T extends Enum>(Object? value, List<T> values) {
  if (value is! String) {
    throw const FormatException('Expected an enum name.');
  }
  return values.firstWhere(
    (item) => item.name == value,
    orElse: () => throw FormatException('Unknown enum value: $value'),
  );
}

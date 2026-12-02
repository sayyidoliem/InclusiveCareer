import 'package:flutter/foundation.dart';

import 'disability.dart';
import 'facility.dart';

@immutable
class SavedJobSearch {
  const SavedJobSearch({
    required this.query,
    required this.facilities,
    required this.disabilities,
    required this.workArrangements,
    required this.employmentTypes,
    required this.onlyVerified,
    required this.onlyProfileMatch,
    this.minimumSalaryRupiah,
    this.educationRequirements = const <String>{},
    this.experienceRequirements = const <String>{},
    this.wheelchairAccessibleOnly = false,
    this.stairsFreeOnly = false,
    this.nearPublicTransportOnly = false,
  });

  final String query;
  final Set<Facility> facilities;
  final Set<DisabilityType> disabilities;
  final Set<String> workArrangements;
  final Set<String> employmentTypes;
  final bool onlyVerified;
  final bool onlyProfileMatch;
  final int? minimumSalaryRupiah;
  final Set<String> educationRequirements;
  final Set<String> experienceRequirements;
  final bool wheelchairAccessibleOnly;
  final bool stairsFreeOnly;
  final bool nearPublicTransportOnly;

  Map<String, dynamic> toJson() => {
        'query': query,
        'facilities': [for (final item in facilities) item.name],
        'disabilities': [for (final item in disabilities) item.name],
        'workArrangements': workArrangements.toList(),
        'employmentTypes': employmentTypes.toList(),
        'onlyVerified': onlyVerified,
        'onlyProfileMatch': onlyProfileMatch,
        'minimumSalaryRupiah': minimumSalaryRupiah,
        'educationRequirements': educationRequirements.toList(),
        'experienceRequirements': experienceRequirements.toList(),
        'wheelchairAccessibleOnly': wheelchairAccessibleOnly,
        'stairsFreeOnly': stairsFreeOnly,
        'nearPublicTransportOnly': nearPublicTransportOnly,
      };

  factory SavedJobSearch.fromJson(Map<String, dynamic> json) {
    return SavedJobSearch(
      query: json['query'] as String? ?? '',
      facilities: _enumValues(json['facilities'], Facility.values),
      disabilities: _enumValues(
        json['disabilities'],
        DisabilityType.values,
      ),
      workArrangements: _stringValues(json['workArrangements']),
      employmentTypes: _stringValues(json['employmentTypes']),
      onlyVerified: json['onlyVerified'] as bool? ?? false,
      onlyProfileMatch: json['onlyProfileMatch'] as bool? ?? false,
      minimumSalaryRupiah: (json['minimumSalaryRupiah'] as num?)?.toInt(),
      educationRequirements: _stringValues(json['educationRequirements']),
      experienceRequirements: _stringValues(json['experienceRequirements']),
      wheelchairAccessibleOnly:
          json['wheelchairAccessibleOnly'] as bool? ?? false,
      stairsFreeOnly: json['stairsFreeOnly'] as bool? ?? false,
      nearPublicTransportOnly:
          json['nearPublicTransportOnly'] as bool? ?? false,
    );
  }
}

Set<T> _enumValues<T extends Enum>(Object? raw, List<T> values) {
  final result = <T>{};
  if (raw is! List) return result;
  for (final value in raw) {
    if (value is! String) continue;
    for (final item in values) {
      if (item.name == value) result.add(item);
    }
  }
  return result;
}

Set<String> _stringValues(Object? raw) {
  if (raw is! List) return <String>{};
  return raw.whereType<String>().toSet();
}

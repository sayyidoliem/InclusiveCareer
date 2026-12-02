import 'package:flutter/foundation.dart';

import 'facility.dart';

/// Laporan akses lokasi yang disimpan di perangkat dan belum diverifikasi.
@immutable
class LocationReport {
  const LocationReport({
    required this.jobId,
    required this.wheelchairFriendly,
    required this.stairsFree,
    required this.facilities,
    required this.photosByArea,
    required this.comment,
    required this.reportedAt,
  });

  final String jobId;
  final bool? wheelchairFriendly;
  final bool? stairsFree;
  final Set<Facility> facilities;
  final Map<String, String> photosByArea;
  final String comment;
  final DateTime reportedAt;

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'wheelchairFriendly': wheelchairFriendly,
    'stairsFree': stairsFree,
    'facilities': [for (final item in facilities) item.name],
    'photosByArea': photosByArea,
    'comment': comment,
    'reportedAt': reportedAt.toIso8601String(),
  };

  factory LocationReport.fromJson(Map<String, dynamic> json) {
    final facilities = <Facility>{};
    final rawFacilities = json['facilities'];
    if (rawFacilities is List) {
      for (final value in rawFacilities.whereType<String>()) {
        for (final facility in Facility.values) {
          if (facility.name == value) facilities.add(facility);
        }
      }
    }

    final photos = <String, String>{};
    final rawPhotos = json['photosByArea'];
    if (rawPhotos is Map) {
      for (final entry in rawPhotos.entries) {
        if (entry.key is String && entry.value is String) {
          photos[entry.key as String] = entry.value as String;
        }
      }
    }

    return LocationReport(
      jobId: json['jobId'] as String,
      wheelchairFriendly: json['wheelchairFriendly'] as bool?,
      stairsFree: json['stairsFree'] as bool?,
      facilities: facilities,
      photosByArea: photos,
      comment: json['comment'] as String? ?? '',
      reportedAt: DateTime.parse(json['reportedAt'] as String),
    );
  }
}

import 'package:flutter/foundation.dart';

/// Tingkat kepercayaan terhadap informasi aksesibilitas lokasi.
enum VerificationStatus {
  verified('Diverifikasi perusahaan'),
  communityReported('Dilaporkan pengguna'),
  notVerified('Belum diverifikasi');

  const VerificationStatus(this.label);

  final String label;
}

/// Informasi perjalanan dan akses fisik menuju lokasi kerja.
@immutable
class LocationAccess {
  const LocationAccess({
    required this.address,
    required this.mapQuery,
    this.entranceDescription = '',
    this.accessibleFeatures = const <String>[],
    this.transportOptions = const <String>[],
    this.travelNotes = const <String>[],
    this.wheelchairFriendly,
    this.stairsFree,
    this.nearbyTransitDistanceMeters,
    this.latitude,
    this.longitude,
    this.verificationStatus = VerificationStatus.notVerified,
    this.lastVerified,
  });

  final String address;
  final String mapQuery;
  final String entranceDescription;
  final List<String> accessibleFeatures;
  final List<String> transportOptions;
  final List<String> travelNotes;
  final bool? wheelchairFriendly;
  final bool? stairsFree;
  final int? nearbyTransitDistanceMeters;
  final double? latitude;
  final double? longitude;
  final VerificationStatus verificationStatus;
  final DateTime? lastVerified;

  Map<String, dynamic> toJson() => {
    'address': address,
    'mapQuery': mapQuery,
    'entranceDescription': entranceDescription,
    'accessibleFeatures': accessibleFeatures,
    'transportOptions': transportOptions,
    'travelNotes': travelNotes,
    'wheelchairFriendly': wheelchairFriendly,
    'stairsFree': stairsFree,
    'nearbyTransitDistanceMeters': nearbyTransitDistanceMeters,
    'latitude': latitude,
    'longitude': longitude,
    'verificationStatus': verificationStatus.name,
    'lastVerified': lastVerified?.toIso8601String(),
  };

  factory LocationAccess.fromJson(Map<String, dynamic> json) {
    return LocationAccess(
      address: json['address'] as String,
      mapQuery: json['mapQuery'] as String,
      entranceDescription: json['entranceDescription'] as String? ?? '',
      accessibleFeatures: _readStringList(json['accessibleFeatures']),
      transportOptions: _readStringList(json['transportOptions']),
      travelNotes: _readStringList(json['travelNotes']),
      wheelchairFriendly: json['wheelchairFriendly'] as bool?,
      stairsFree: json['stairsFree'] as bool?,
      nearbyTransitDistanceMeters: (json['nearbyTransitDistanceMeters'] as num?)
          ?.toInt(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      verificationStatus: VerificationStatus.values.firstWhere(
        (status) => status.name == json['verificationStatus'],
        orElse: () => VerificationStatus.notVerified,
      ),
      lastVerified: json['lastVerified'] == null
          ? null
          : DateTime.parse(json['lastVerified'] as String),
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

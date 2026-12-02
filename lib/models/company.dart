import 'package:flutter/foundation.dart';

import 'disability.dart';

/// Ulasan pengalaman pelamar atau pekerja terhadap aksesibilitas perusahaan.
@immutable
class CompanyReview {
  const CompanyReview({
    required this.companyName,
    required this.reviewerType,
    required this.reviewerLabel,
    required this.supportedNeeds,
    required this.overallRating,
    required this.accessibilityRating,
    required this.recruitmentRating,
    required this.recommend,
    required this.comment,
    required this.submittedAt,
    this.verified = false,
    this.accommodationProvided,
    this.recruitmentAccessible,
    this.facilitiesAccessible,
    this.managerSupport,
    this.discriminationExperienced,
    this.complaintHandled,
    this.jobInformationAccurate,
    this.companyResponded,
  });

  final String companyName;
  final String reviewerType;
  final String reviewerLabel;
  final Set<DisabilityType> supportedNeeds;
  final double overallRating;
  final double accessibilityRating;
  final double recruitmentRating;
  final bool recommend;
  final String comment;
  final DateTime submittedAt;
  final bool verified;
  final bool? accommodationProvided;
  final bool? recruitmentAccessible;
  final bool? facilitiesAccessible;
  final bool? managerSupport;
  final bool? discriminationExperienced;
  final bool? complaintHandled;
  final bool? jobInformationAccurate;
  final bool? companyResponded;

  Map<String, dynamic> toJson() => {
    'companyName': companyName,
    'reviewerType': reviewerType,
    'reviewerLabel': reviewerLabel,
    'supportedNeeds': [for (final need in supportedNeeds) need.name],
    'overallRating': overallRating,
    'accessibilityRating': accessibilityRating,
    'recruitmentRating': recruitmentRating,
    'recommend': recommend,
    'comment': comment,
    'submittedAt': submittedAt.toIso8601String(),
    'verified': verified,
    'accommodationProvided': accommodationProvided,
    'recruitmentAccessible': recruitmentAccessible,
    'facilitiesAccessible': facilitiesAccessible,
    'managerSupport': managerSupport,
    'discriminationExperienced': discriminationExperienced,
    'complaintHandled': complaintHandled,
    'jobInformationAccurate': jobInformationAccurate,
    'companyResponded': companyResponded,
  };

  factory CompanyReview.fromJson(Map<String, dynamic> json) {
    final rawNeeds = json['supportedNeeds'];
    final needs = <DisabilityType>{};
    if (rawNeeds is List) {
      for (final value in rawNeeds) {
        if (value is! String) continue;
        for (final need in DisabilityType.values) {
          if (need.name == value) needs.add(need);
        }
      }
    }

    return CompanyReview(
      companyName: json['companyName'] as String,
      reviewerType: json['reviewerType'] as String,
      reviewerLabel: json['reviewerLabel'] as String? ?? 'Anonim',
      supportedNeeds: needs,
      overallRating: (json['overallRating'] as num).toDouble(),
      accessibilityRating: (json['accessibilityRating'] as num).toDouble(),
      recruitmentRating: (json['recruitmentRating'] as num).toDouble(),
      recommend: json['recommend'] as bool? ?? false,
      comment: json['comment'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      verified: json['verified'] as bool? ?? false,
      accommodationProvided: json['accommodationProvided'] as bool?,
      recruitmentAccessible: json['recruitmentAccessible'] as bool?,
      facilitiesAccessible: json['facilitiesAccessible'] as bool?,
      managerSupport: json['managerSupport'] as bool?,
      discriminationExperienced: json['discriminationExperienced'] as bool?,
      complaintHandled: json['complaintHandled'] as bool?,
      jobInformationAccurate: json['jobInformationAccurate'] as bool?,
      companyResponded: json['companyResponded'] as bool?,
    );
  }
}

/// Ringkasan informasi inklusi yang disediakan perusahaan.
@immutable
class CompanyProfile {
  const CompanyProfile({
    required this.name,
    required this.about,
    required this.inclusivePolicy,
    required this.recruitmentContact,
    required this.reviews,
    this.verified = false,
    this.lastAccessibilityReview,
    this.response,
  });

  final String name;
  final String about;
  final String inclusivePolicy;
  final String recruitmentContact;
  final List<CompanyReview> reviews;
  final bool verified;
  final DateTime? lastAccessibilityReview;
  final String? response;

  Map<String, dynamic> toJson() => {
    'name': name,
    'about': about,
    'inclusivePolicy': inclusivePolicy,
    'recruitmentContact': recruitmentContact,
    'reviews': [for (final review in reviews) review.toJson()],
    'verified': verified,
    'lastAccessibilityReview': lastAccessibilityReview?.toIso8601String(),
    'response': response,
  };

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'];
    if (rawReviews != null &&
        (rawReviews is! List || rawReviews.any((review) => review is! Map))) {
      throw const FormatException('Company reviews must be a list of objects.');
    }

    return CompanyProfile(
      name: json['name'] as String,
      about: json['about'] as String,
      inclusivePolicy: json['inclusivePolicy'] as String,
      recruitmentContact: json['recruitmentContact'] as String,
      reviews: [
        if (rawReviews is List)
          for (final review in rawReviews)
            CompanyReview.fromJson(Map<String, dynamic>.from(review as Map)),
      ],
      verified: json['verified'] as bool? ?? false,
      lastAccessibilityReview: json['lastAccessibilityReview'] == null
          ? null
          : DateTime.parse(json['lastAccessibilityReview'] as String),
      response: json['response'] as String?,
    );
  }
}

/// Profil personal pelamar kerja yang disimpan di perangkat.
class UserProfile {
  const UserProfile({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.summary = '',
    this.skills = const <String>[],
    this.experience = '',
    this.defaultCvFileName,
    this.defaultCvStorageReference,
  });

  final String fullName;
  final String email;
  final String phone;
  final String summary;
  final List<String> skills;
  final String experience;
  final String? defaultCvFileName;
  final String? defaultCvStorageReference;

  bool get isEmpty =>
      fullName.trim().isEmpty &&
      email.trim().isEmpty &&
      phone.trim().isEmpty &&
      summary.trim().isEmpty &&
      skills.isEmpty &&
      experience.trim().isEmpty &&
      defaultCvFileName == null;

  bool get hasDefaultCv =>
      defaultCvFileName != null &&
      defaultCvStorageReference != null &&
      defaultCvStorageReference!.isNotEmpty;

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? summary,
    List<String>? skills,
    String? experience,
    String? defaultCvFileName,
    String? defaultCvStorageReference,
    bool clearDefaultCv = false,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      summary: summary ?? this.summary,
      skills: skills ?? this.skills,
      experience: experience ?? this.experience,
      defaultCvFileName: clearDefaultCv
          ? null
          : (defaultCvFileName ?? this.defaultCvFileName),
      defaultCvStorageReference: clearDefaultCv
          ? null
          : (defaultCvStorageReference ?? this.defaultCvStorageReference),
    );
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'summary': summary,
    'skills': skills,
    'experience': experience,
    'defaultCvFileName': defaultCvFileName,
    'defaultCvStorageReference': defaultCvStorageReference,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    final skills = rawSkills is List
        ? rawSkills.whereType<String>().toList()
        : const <String>[];
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      skills: skills,
      experience: json['experience'] as String? ?? '',
      defaultCvFileName: json['defaultCvFileName'] as String?,
      defaultCvStorageReference: json['defaultCvStorageReference'] as String?,
    );
  }
}

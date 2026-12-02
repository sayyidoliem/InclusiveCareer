/// Lamaran yang disimpan di perangkat. Belum dikirim ke server.
class JobApplication {
  const JobApplication({
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.applicantName,
    required this.email,
    required this.message,
    required this.submittedAt,
    this.accommodationNeeds,
    this.cvFileName,
    this.cvStorageReference,
  });

  final String jobId;
  final String jobTitle;
  final String company;
  final String applicantName;
  final String email;
  final String message;
  final String? accommodationNeeds;
  final String? cvFileName;
  final String? cvStorageReference;
  final DateTime submittedAt;

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'jobTitle': jobTitle,
    'company': company,
    'applicantName': applicantName,
    'email': email,
    'message': message,
    'accommodationNeeds': accommodationNeeds,
    'cvFileName': cvFileName,
    'cvStorageReference': cvStorageReference,
    'submittedAt': submittedAt.toIso8601String(),
  };

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      jobId: json['jobId'] as String,
      jobTitle: json['jobTitle'] as String,
      company: json['company'] as String,
      applicantName: json['applicantName'] as String,
      email: json['email'] as String,
      message: json['message'] as String,
      accommodationNeeds: json['accommodationNeeds'] as String?,
      cvFileName: json['cvFileName'] as String?,
      cvStorageReference: json['cvStorageReference'] as String?,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }
}

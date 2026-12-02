import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:inclusive_career/data/sample_jobs.dart';
import 'package:inclusive_career/models/job.dart';
import 'package:inclusive_career/models/job_application.dart';

void main() {
  test('lowongan dapat diserialisasi tanpa kehilangan informasi', () {
    for (final job in sampleJobs) {
      final encoded = jsonEncode(job.toJson());
      final decoded = Job.fromJson(jsonDecode(encoded) as Map<String, dynamic>);

      expect(decoded.toJson(), job.toJson(), reason: job.id);
    }
  });

  test('informasi CV pada lamaran tetap tersimpan saat dipulihkan', () {
    final application = JobApplication(
      jobId: 'job-001',
      jobTitle: 'Pekerjaan contoh',
      company: 'Perusahaan contoh',
      applicantName: 'Nama Pengguna',
      email: 'user@example.com',
      message: 'Saya ingin melamar.',
      cvFileName: 'cv.pdf',
      cvStorageReference: 'local-cv-reference',
      submittedAt: DateTime(2026, 12, 2),
    );

    final restored = JobApplication.fromJson(application.toJson());

    expect(restored.cvFileName, 'cv.pdf');
    expect(restored.cvStorageReference, 'local-cv-reference');
  });
}

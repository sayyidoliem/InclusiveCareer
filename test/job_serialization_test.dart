import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:inclusive_career/data/sample_jobs.dart';
import 'package:inclusive_career/models/job.dart';

void main() {
  test('lowongan dapat diserialisasi tanpa kehilangan informasi', () {
    for (final job in sampleJobs) {
      final encoded = jsonEncode(job.toJson());
      final decoded = Job.fromJson(jsonDecode(encoded) as Map<String, dynamic>);

      expect(decoded.toJson(), job.toJson(), reason: job.id);
    }
  });
}

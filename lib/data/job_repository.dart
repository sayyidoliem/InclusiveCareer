import '../models/job.dart';
import 'sample_jobs.dart';

/// Sumber data lowongan, baik dari data contoh maupun backend.
abstract class JobRepository {
  Future<List<Job>> fetchJobs();
}

/// Implementasi sementara yang memakai data contoh dari [sampleJobs].
class SampleJobRepository implements JobRepository {
  const SampleJobRepository();

  @override
  Future<List<Job>> fetchJobs() async => sampleJobs;
}

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/job.dart';
import 'job_repository.dart';

class SupabaseJobRepository implements JobRepository {
  const SupabaseJobRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Job>> fetchJobs() async {
    final rows = await _client
        .from('jobs')
        .select('job_data')
        .eq('is_published', true)
        .order('published_at', ascending: false);

    return [
      for (final row in rows)
        Job.fromJson(Map<String, dynamic>.from(row['job_data'] as Map)),
    ];
  }
}

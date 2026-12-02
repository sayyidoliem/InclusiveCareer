import 'package:flutter/foundation.dart';

import '../data/job_repository.dart';
import '../models/job.dart';

/// Memuat daftar lowongan dari [JobRepository] dan membagikannya ke seluruh aplikasi.
class JobCatalog extends ChangeNotifier {
  JobCatalog(this._repository);

  final JobRepository _repository;

  List<Job> _jobs = const [];
  bool _isLoading = false;
  Object? _error;

  List<Job> get jobs => _jobs;

  bool get isLoading => _isLoading;

  Object? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _jobs = await _repository.fetchJobs();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Job? findById(String id) {
    for (final job in _jobs) {
      if (job.id == id) return job;
    }
    return null;
  }
}

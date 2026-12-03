import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/company.dart';
import '../models/disability.dart';
import '../models/facility.dart';
import '../models/job_application.dart';
import '../models/location_report.dart';
import '../models/saved_job_search.dart';
import '../models/user_profile.dart';

/// Menyimpan preferensi personal, lowongan, lamaran, dan survei di perangkat.
/// Data lokal ini dapat diganti repository tersinkronisasi ketika backend tersedia.
class UserDataController extends ChangeNotifier {
  UserDataController(SharedPreferences prefs)
    : _prefs = prefs,
      _savedJobIds = List<String>.of(
        prefs.getStringList(_savedJobIdsKey) ?? const <String>[],
      ),
      _applications = _decodeApplications(
        prefs.getStringList(_applicationsKey) ?? const <String>[],
      ),
      _profileDisabilities = _decodeDisabilities(
        prefs.getStringList(_profileDisabilitiesKey) ?? const <String>[],
      ),
      _profileFacilities = _decodeFacilities(
        prefs.getStringList(_profileFacilitiesKey) ?? const <String>[],
      ),
      _reviews = _decodeReviews(
        prefs.getStringList(_reviewsKey) ?? const <String>[],
      ),
      _savedJobSearch = _decodeSavedJobSearch(
        prefs.getString(_savedJobSearchKey),
      ),
      _locationReports = _decodeLocationReports(
        prefs.getStringList(_locationReportsKey) ?? const <String>[],
      ),
      _travelOrigin = prefs.getString(_travelOriginKey) ?? '',
      _userProfile = _decodeUserProfile(prefs.getString(_userProfileKey));

  static const _savedJobIdsKey = 'userData.savedJobIds';
  static const _applicationsKey = 'userData.applications';
  static const _profileDisabilitiesKey = 'userData.profileDisabilities';
  static const _profileFacilitiesKey = 'userData.profileFacilities';
  static const _reviewsKey = 'userData.companyReviews';
  static const _savedJobSearchKey = 'userData.savedJobSearch';
  static const _locationReportsKey = 'userData.locationReports';
  static const _travelOriginKey = 'userData.travelOrigin';
  static const _userProfileKey = 'userData.userProfile';

  final SharedPreferences _prefs;
  final List<String> _savedJobIds;
  final List<JobApplication> _applications;
  final Set<DisabilityType> _profileDisabilities;
  final Set<Facility> _profileFacilities;
  final List<CompanyReview> _reviews;
  final List<LocationReport> _locationReports;
  SavedJobSearch? _savedJobSearch;
  String _travelOrigin;
  UserProfile _userProfile;

  List<String> get savedJobIds => List.unmodifiable(_savedJobIds);

  List<JobApplication> get applications => List.unmodifiable(_applications);

  Set<DisabilityType> get profileDisabilities =>
      Set.unmodifiable(_profileDisabilities);

  Set<Facility> get profileFacilities => Set.unmodifiable(_profileFacilities);

  List<CompanyReview> get submittedReviews => List.unmodifiable(_reviews);

  List<LocationReport> get locationReports =>
      List.unmodifiable(_locationReports);

  SavedJobSearch? get savedJobSearch => _savedJobSearch;

  String get travelOrigin => _travelOrigin;

  UserProfile get userProfile => _userProfile;

  bool get hasAccessibilityProfile =>
      _profileDisabilities.isNotEmpty || _profileFacilities.isNotEmpty;

  bool isSaved(String jobId) => _savedJobIds.contains(jobId);

  bool hasApplied(String jobId) =>
      _applications.any((application) => application.jobId == jobId);

  List<CompanyReview> reviewsForCompany(String companyName) {
    return [
      for (final review in _reviews)
        if (review.companyName == companyName) review,
    ];
  }

  List<LocationReport> locationReportsForJob(String jobId) => [
    for (final report in _locationReports)
      if (report.jobId == jobId) report,
  ];

  Future<void> toggleSaved(String jobId) async {
    if (!_savedJobIds.remove(jobId)) {
      _savedJobIds.add(jobId);
    }
    notifyListeners();
    await _prefs.setStringList(_savedJobIdsKey, List<String>.of(_savedJobIds));
  }

  Future<bool> addApplication(JobApplication application) async {
    _applications.insert(0, application);
    notifyListeners();
    try {
      final saved = await _prefs.setStringList(_applicationsKey, [
        for (final item in _applications) jsonEncode(item.toJson()),
      ]);
      if (!saved) {
        _applications.remove(application);
        notifyListeners();
      }
      return saved;
    } on PlatformException {
      _applications.remove(application);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateAccessibilityProfile({
    Set<DisabilityType>? disabilities,
    Set<Facility>? facilities,
  }) async {
    if (disabilities != null) {
      _profileDisabilities
        ..clear()
        ..addAll(disabilities);
    }
    if (facilities != null) {
      _profileFacilities
        ..clear()
        ..addAll(facilities);
    }
    notifyListeners();
    await Future.wait([
      _prefs.setStringList(_profileDisabilitiesKey, [
        for (final item in _profileDisabilities) item.name,
      ]),
      _prefs.setStringList(_profileFacilitiesKey, [
        for (final item in _profileFacilities) item.name,
      ]),
    ]);
  }

  Future<void> addCompanyReview(CompanyReview review) async {
    _reviews.insert(0, review);
    notifyListeners();
    await _prefs.setStringList(_reviewsKey, [
      for (final item in _reviews) jsonEncode(item.toJson()),
    ]);
  }

  Future<void> saveJobSearch(SavedJobSearch search) async {
    _savedJobSearch = search;
    notifyListeners();
    await _prefs.setString(_savedJobSearchKey, jsonEncode(search.toJson()));
  }

  Future<void> clearSavedJobSearch() async {
    _savedJobSearch = null;
    notifyListeners();
    await _prefs.remove(_savedJobSearchKey);
  }

  Future<bool> saveTravelOrigin(String value) async {
    final previous = _travelOrigin;
    _travelOrigin = value.trim();
    notifyListeners();
    final saved = await _prefs.setString(_travelOriginKey, _travelOrigin);
    if (!saved) {
      _travelOrigin = previous;
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<bool> addLocationReport(LocationReport report) async {
    _locationReports.insert(0, report);
    notifyListeners();
    final saved = await _prefs.setStringList(_locationReportsKey, [
      for (final item in _locationReports) jsonEncode(item.toJson()),
    ]);
    if (!saved) {
      _locationReports.remove(report);
      notifyListeners();
      return false;
    }
    return true;
  }

  static Set<DisabilityType> _decodeDisabilities(List<String> raw) {
    final result = <DisabilityType>{};
    for (final value in raw) {
      for (final item in DisabilityType.values) {
        if (item.name == value) result.add(item);
      }
    }
    return result;
  }

  static Set<Facility> _decodeFacilities(List<String> raw) {
    final result = <Facility>{};
    for (final value in raw) {
      for (final item in Facility.values) {
        if (item.name == value) result.add(item);
      }
    }
    return result;
  }

  static List<JobApplication> _decodeApplications(List<String> raw) {
    final result = <JobApplication>[];
    for (final entry in raw) {
      try {
        final json = jsonDecode(entry) as Map<String, dynamic>;
        result.add(JobApplication.fromJson(json));
      } catch (_) {
        // Lewati data yang rusak agar aplikasi tetap bisa dibuka.
      }
    }
    return result;
  }

  static List<CompanyReview> _decodeReviews(List<String> raw) {
    final result = <CompanyReview>[];
    for (final entry in raw) {
      try {
        final json = jsonDecode(entry) as Map<String, dynamic>;
        result.add(CompanyReview.fromJson(json));
      } catch (_) {
        // Lewati survei yang rusak agar data lain tetap dapat dibaca.
      }
    }
    return result;
  }

  static List<LocationReport> _decodeLocationReports(List<String> raw) {
    final result = <LocationReport>[];
    for (final entry in raw) {
      try {
        final json = jsonDecode(entry) as Map<String, dynamic>;
        result.add(LocationReport.fromJson(json));
      } catch (_) {
        // Lewati laporan rusak agar data lain tetap dapat dibaca.
      }
    }
    return result;
  }

  static SavedJobSearch? _decodeSavedJobSearch(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return SavedJobSearch.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    _userProfile = profile;
    notifyListeners();
    await _prefs.setString(_userProfileKey, jsonEncode(profile.toJson()));
  }

  static UserProfile _decodeUserProfile(String? raw) {
    if (raw == null || raw.isEmpty) return const UserProfile();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(json);
    } catch (_) {
      return const UserProfile();
    }
  }
}

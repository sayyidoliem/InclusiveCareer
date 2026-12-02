const maxApplicationCvBytes = 2 * 1024 * 1024;

class ApplicationCvStorageException implements Exception {
  const ApplicationCvStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import 'application_cv_storage_base.dart';

Future<String> storeApplicationCv(PlatformFile file) async {
  final size = await file.length();
  if (size == null) {
    throw const ApplicationCvStorageException(
      'Ukuran file CV tidak dapat dibaca.',
    );
  }
  if (size > maxApplicationCvBytes) {
    throw const ApplicationCvStorageException('Ukuran CV maksimal 2 MB.');
  }
  final bytes = await file.readAsBytes();
  return 'data:application/octet-stream;base64,${base64Encode(bytes)}';
}

Future<void> deleteApplicationCv(String storageReference) async {}

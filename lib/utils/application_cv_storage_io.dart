import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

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

  try {
    final appDirectory = await getApplicationDocumentsDirectory();
    final cvDirectory = Directory(
      '${appDirectory.path}${Platform.pathSeparator}applications'
      '${Platform.pathSeparator}cv',
    );
    await cvDirectory.create(recursive: true);
    final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final savedPath =
        '${cvDirectory.path}${Platform.pathSeparator}'
        '${DateTime.now().microsecondsSinceEpoch}_$safeName';
    await File(savedPath).writeAsBytes(bytes, flush: true);
    return savedPath;
  } on FileSystemException catch (error) {
    throw ApplicationCvStorageException(
      'CV tidak dapat disimpan: ${error.message}',
    );
  }
}

Future<void> deleteApplicationCv(String storageReference) async {
  try {
    final file = File(storageReference);
    if (await file.exists()) await file.delete();
  } on FileSystemException catch (error) {
    throw ApplicationCvStorageException(
      'File CV sementara tidak dapat dibersihkan: ${error.message}',
    );
  }
}

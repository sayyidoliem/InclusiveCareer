import 'package:file_picker/file_picker.dart';

import 'application_cv_storage_base.dart';

Future<String> storeApplicationCv(PlatformFile file) async {
  throw const ApplicationCvStorageException(
    'Penyimpanan CV tidak tersedia pada platform ini.',
  );
}

Future<void> deleteApplicationCv(String storageReference) async {}

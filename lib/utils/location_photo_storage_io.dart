import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'location_photo_storage_base.dart';

Future<String> storeLocationPhoto(
  XFile image, {
  required String jobId,
  required int categoryIndex,
}) async {
  try {
    final appDirectory = await getApplicationDocumentsDirectory();
    final reportDirectory = Directory(
      '${appDirectory.path}${Platform.pathSeparator}'
      'location_reports${Platform.pathSeparator}$jobId',
    );
    await reportDirectory.create(recursive: true);
    final extension = image.name.contains('.')
        ? '.${image.name.split('.').last}'
        : '.jpg';
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_$categoryIndex$extension';
    final savedImage = await File(
      image.path,
    ).copy('${reportDirectory.path}${Platform.pathSeparator}$fileName');
    return savedImage.path;
  } on FileSystemException catch (error) {
    throw LocationPhotoStorageException(error.message);
  }
}

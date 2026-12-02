import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import 'location_photo_storage_base.dart';

const _maximumPhotoBytes = 350 * 1024;

Future<String> storeLocationPhoto(
  XFile image, {
  required String jobId,
  required int categoryIndex,
}) async {
  final bytes = await image.readAsBytes();
  if (bytes.lengthInBytes > _maximumPhotoBytes) {
    throw const LocationPhotoStorageException(
      'Pilih foto berukuran maksimal 350 KB untuk penyimpanan browser.',
    );
  }
  final mimeType = image.mimeType ?? 'image/jpeg';
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

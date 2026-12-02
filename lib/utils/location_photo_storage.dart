export 'location_photo_storage_base.dart';
export 'location_photo_storage_stub.dart'
    if (dart.library.io) 'location_photo_storage_io.dart'
    if (dart.library.html) 'location_photo_storage_web.dart';

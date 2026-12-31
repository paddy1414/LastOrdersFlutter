import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class PhotoPicker {
  const PhotoPicker();

  /// A photo from the camera or the gallery, or null if the user changed their
  /// mind. Made smaller first, to upload quickly on mobile data.
  Future<Uint8List?> pick({required bool camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}

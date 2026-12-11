import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoPickStatus {
  picked,
  cancelled,
  permissionDenied,
  error,
}

class PhotoPickResult {
  const PhotoPickResult._({
    required this.status,
    this.imagePath,
    this.errorMessage,
  });

  const PhotoPickResult.picked(String path)
      : this._(status: PhotoPickStatus.picked, imagePath: path);

  const PhotoPickResult.cancelled()
      : this._(status: PhotoPickStatus.cancelled);

  const PhotoPickResult.permissionDenied(String message)
      : this._(
          status: PhotoPickStatus.permissionDenied,
          errorMessage: message,
        );

  const PhotoPickResult.error(String message)
      : this._(status: PhotoPickStatus.error, errorMessage: message);

  final PhotoPickStatus status;
  final String? imagePath;
  final String? errorMessage;
}

/// Abstraction over device gallery picking so UI and tests stay decoupled.
abstract class PhotoPickerService {
  Future<PhotoPickResult> pickFromGallery();
}

/// Native implementation backed by `image_picker`.
class DevicePhotoPickerService implements PhotoPickerService {
  DevicePhotoPickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PhotoPickResult> pickFromGallery() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 88,
      );

      if (pickedFile == null) {
        return const PhotoPickResult.cancelled();
      }
      return PhotoPickResult.picked(pickedFile.path);
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('access_denied') || code.contains('permission')) {
        return const PhotoPickResult.permissionDenied(
          'Photo library access was denied. Please enable gallery permissions in your device settings.',
        );
      }
      return PhotoPickResult.error(
        e.message ?? 'Unable to open your photo library right now.',
      );
    } catch (_) {
      return const PhotoPickResult.error(
        'Something went wrong while selecting the photo.',
      );
    }
  }
}

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/theme/app_theme.dart';

final profileMediaImageServiceProvider = Provider<ProfileMediaImageService>(
  (ref) => ProfileMediaImageService(),
);

class ProfileMediaImageService {
  ProfileMediaImageService({ImagePicker? picker, ImageCropper? cropper})
    : _picker = picker ?? ImagePicker(),
      _cropper = cropper ?? ImageCropper();

  final ImagePicker _picker;
  final ImageCropper _cropper;

  Future<String?> pickCropAndSave({
    required String filePrefix,
    required String toolbarTitle,
    required double aspectRatio,
    required bool circleCrop,
    Color? toolbarColor,
    Color? toolbarWidgetColor,
    Color? backgroundColor,
  }) async {
    final selectedImage = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 96,
      maxWidth: 4096,
      maxHeight: 4096,
    );
    if (selectedImage == null) return null;

    final cropStyle = circleCrop ? CropStyle.circle : CropStyle.rectangle;
    final croppedImage = await _cropper.cropImage(
      sourcePath: selectedImage.path,
      aspectRatio: CropAspectRatio(ratioX: aspectRatio * 1000, ratioY: 1000),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 88,
      maxWidth: circleCrop ? 1024 : 1920,
      maxHeight: circleCrop ? 1024 : 920,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: toolbarTitle,
          toolbarColor: toolbarColor ?? AppTheme.background,
          toolbarWidgetColor: toolbarWidgetColor ?? AppTheme.primary,
          backgroundColor: backgroundColor ?? AppTheme.background,
          activeControlsWidgetColor: toolbarWidgetColor ?? AppTheme.primary,
          dimmedLayerColor: const Color(0x99000000),
          cropFrameColor: Colors.white,
          cropGridColor: Colors.white70,
          showCropGrid: true,
          lockAspectRatio: true,
          cropStyle: cropStyle,
        ),
        IOSUiSettings(
          title: toolbarTitle,
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          cropStyle: cropStyle,
        ),
      ],
    );

    if (croppedImage == null) return null;

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory(
      '${documentsDirectory.path}${Platform.pathSeparator}pulse_profile_media',
    );
    await mediaDirectory.create(recursive: true);

    final fileName = '$filePrefix-${DateTime.now().microsecondsSinceEpoch}.jpg';
    final destinationPath =
        '${mediaDirectory.path}${Platform.pathSeparator}$fileName';
    final savedFile = await File(croppedImage.path).copy(destinationPath);

    if (!await savedFile.exists() || await savedFile.length() == 0) {
      throw StateError('The cropped image could not be saved.');
    }

    return savedFile.path;
  }

  Future<void> deleteManagedFile(String? path) async {
    if (path == null || path.isEmpty) return;

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory(
      '${documentsDirectory.path}${Platform.pathSeparator}pulse_profile_media',
    );
    final rootPath = mediaDirectory.absolute.path;
    final candidate = File(path).absolute;

    // Only delete direct children created inside PULSE's own media folder.
    // Never delete arbitrary gallery files or paths from external locations.
    if (candidate.parent.absolute.path != rootPath) return;
    if (await candidate.exists()) await candidate.delete();
  }
}

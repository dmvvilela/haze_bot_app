import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

Future<Uint8List?> pickBoardPhoto() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    requestFullMetadata: false,
  );
  if (picked == null) return null;
  final file = File(picked.path);
  try {
    return await boardThumbnail(file);
  } finally {
    // On mobile the plugin hands us a temporary copy. Never delete a file
    // outside our own cache (in particular, a desktop gallery original).
    if (Platform.isIOS || Platform.isAndroid) {
      try {
        final cache = Platform.isIOS
            ? Directory.systemTemp
            : await getTemporaryDirectory();
        final root = await cache.resolveSymbolicLinks();
        if ((await file.resolveSymbolicLinks()).startsWith('$root/')) {
          await file.delete();
        }
      } on FileSystemException {
        // Already removed by the picker or OS.
      }
    }
  }
}

/// Re-encode pixels only. This drops the filename, GPS/EXIF and animation
/// frames and bounds decode size for the board.
Future<Uint8List> boardThumbnail(File file) async {
  const limit = 384;
  final buffer = await ui.ImmutableBuffer.fromFilePath(file.path);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) {
      if (width <= limit && height <= limit) return const ui.TargetImageSize();
      return width > height
          ? const ui.TargetImageSize(width: limit)
          : const ui.TargetImageSize(height: limit);
    },
  );
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException('Invalid image');
      return Uint8List.sublistView(data);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

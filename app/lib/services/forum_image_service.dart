import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'cloud_config.dart';
import 'forum_models.dart';

class _ProcessedImage {
  const _ProcessedImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

/// 回声帖子照片：选图、压缩、上传到 Supabase Storage `forum-images`。
class ForumImageService {
  const ForumImageService._();

  static const bucket = 'forum-images';
  static const maxImages = 3;
  static const maxSide = 1600;

  static Future<List<ForumImage>> pickAndUpload({
    required String uid,
    required int remaining,
  }) async {
    if (remaining <= 0) {
      throw Exception('每帖最多上传 $maxImages 张照片');
    }
    final picked = await _pickBytes(remaining);
    if (picked.isEmpty) return const [];
    await CloudConfig.initializeClient();
    final storage = CloudConfig.client.storage.from(bucket);
    final uploaded = <ForumImage>[];
    try {
      for (final raw in picked.take(remaining)) {
        final processed = await _compress(raw);
        final path = '$uid/${const Uuid().v4()}.jpg';
        await storage.uploadBinary(
          path,
          processed.bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            cacheControl: '31536000',
            upsert: false,
          ),
        );
        uploaded.add(
          ForumImage(
            path: path,
            width: processed.width,
            height: processed.height,
          ),
        );
      }
      return uploaded;
    } catch (error) {
      if (uploaded.isNotEmpty) {
        try {
          await storage.remove([for (final item in uploaded) item.path]);
        } catch (_) {}
      }
      if (error is Exception) rethrow;
      throw Exception('照片上传失败：$error');
    }
  }

  static Future<List<Uint8List>> _pickBytes(int remaining) async {
    if (Platform.isWindows) {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
        compressionQuality: 80,
      );
      final list = <Uint8List>[];
      for (final file in result.take(remaining)) {
        final bytes = await file.readAsBytes();
        if (bytes.isNotEmpty) list.add(bytes);
      }
      return list;
    }
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(
      limit: remaining,
      maxWidth: maxSide.toDouble(),
      maxHeight: maxSide.toDouble(),
      imageQuality: 82,
      requestFullMetadata: false,
    );
    final list = <Uint8List>[];
    for (final file in files.take(remaining)) {
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) list.add(bytes);
    }
    return list;
  }

  static Future<_ProcessedImage> _compress(Uint8List raw) async {
    final decoded = img.decodeImage(raw);
    if (decoded == null) {
      throw Exception('这张图片打不开，换一张试试？');
    }
    var image = img.bakeOrientation(decoded);
    if (image.width > maxSide || image.height > maxSide) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxSide)
          : img.copyResize(image, height: maxSide);
    }
    var quality = 82;
    var encoded = img.encodeJpg(image, quality: quality);
    if (encoded.length > 900 * 1024) {
      quality = 68;
      encoded = img.encodeJpg(image, quality: quality);
    }
    return _ProcessedImage(
      bytes: encoded,
      width: image.width,
      height: image.height,
    );
  }

  static Future<void> removePaths(Iterable<String> paths) async {
    final list = [
      for (final path in paths)
        if (path.trim().isNotEmpty) path.trim(),
    ];
    if (list.isEmpty) return;
    try {
      await CloudConfig.initializeClient();
      await CloudConfig.client.storage.from(bucket).remove(list);
    } catch (error) {
      debugPrint('删除外刊/论坛照片失败：$error');
    }
  }
}

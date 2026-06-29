import 'dart:convert';
import 'package:flutter/material.dart';

/// Resolve một URL ảnh plant thành [ImageProvider].
/// Hỗ trợ 2 dạng:
/// - URL thường (http/https) → [NetworkImage]
/// - Data URL base64 (`data:image/...;base64,...`) → [MemoryImage]
/// Trả về null nếu URL rỗng hoặc base64 không hợp lệ.
ImageProvider? resolvePlantImage(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final trimmed = url.trim();
  if (trimmed.startsWith('data:image/') && trimmed.contains(';base64,')) {
    try {
      final base64String = trimmed.split(';base64,').last;
      return MemoryImage(base64Decode(base64String));
    } catch (_) {
      return null;
    }
  }
  return NetworkImage(trimmed);
}

/// Widget an toàn để hiển thị ảnh plant:
/// - Nếu [url] null/rỗng → hiển thị [fallback]
/// - Nếu resolve thành công → hiển thị ảnh
/// - Nếu load lỗi → hiển thị [fallback]
class PlantSafeImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget fallback;

  const PlantSafeImage({
    super.key,
    required this.url,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final provider = resolvePlantImage(url);
    if (provider == null) return fallback;
    return Image(
      image: provider,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
// lib/models/media_item.dart
import '../utils/constants/url.dart';

class MediaItem {
  final int id;
  final String url;

  const MediaItem({
    required this.id,
    required this.url,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      id: json['id'] as int,
      url: json['url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
    };
  }

  // Helper to get absolute URL using app base config
  String getAbsoluteUrl() {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    final base = Constant.baseUrl.endsWith('/')
        ? Constant.baseUrl
        : '${Constant.baseUrl}/';
    final normalizedPath = url.startsWith('/') ? url.substring(1) : url;
    return '$base$normalizedPath';
  }
}

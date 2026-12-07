// lib/models/place.dart
import 'dart:math' as math;
import 'package:trove/models/review.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';

import 'category.dart';
import 'media_item.dart';

class Place {
  final String id;
  final String name;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final int? categoryId;
  final double rating;
  final double? averageRating;
  final int? reviewsCount;
  final List<MediaItem> images;
  final DateTime createdAt;
  final String? createdBy;
  final bool isFavorited;
  final double? price;
  final List<Category>? categories;
  final List<String>? tags;
  final List<ReviewModel>? reviews;
  final int totalReaction;
  final List<ActivityGroup>? activityGroups;

  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.categoryId,
    required this.rating,
    this.averageRating,
    this.reviewsCount,
    required this.images,
    required this.createdAt,
    this.createdBy,
    required this.isFavorited,
    this.price,
    this.categories,
    this.tags,
    this.reviews,
    this.totalReaction = 0,
    this.activityGroups,
  });

  // ✅ Business logic
  String get displayName => name;

  String get shortDescription {
    if (description.length <= 100) return description;
    return '${description.substring(0, 100)}...';
  }

  bool get isHighlyRated => rating >= 4.5;

  bool get isNewPlace {
    final daysSinceCreation = DateTime.now().difference(createdAt).inDays;
    return daysSinceCreation <= 30;
  }

  String get categoryDisplayName {
    if (categories != null && categories!.isNotEmpty) {
      return categories!.map((c) => c.displayName).join(', ');
    }
    switch (categoryId) {
      case 1:
        return 'Quán cà phê';
      case 2:
        return 'Nhà hàng';
      case 3:
        return 'Khách sạn';
      case 4:
        return 'Điểm tham quan';
      default:
        return 'Khác';
    }
  }

  // ✅ Business methods
  bool isNearby(double userLat, double userLng, double maxDistanceKm) {
    final distance = _calculateDistance(latitude, longitude, userLat, userLng);
    return distance <= maxDistanceKm;
  }

  String getDistanceFromUser(double userLat, double userLng) {
    final distance = _calculateDistance(latitude, longitude, userLat, userLng);
    if (distance < 1) return '${(distance * 1000).round()}m';
    return '${distance.toStringAsFixed(1)}km';
  }

  double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    // Haversine formula để tính khoảng cách
    const double earthRadius = 6371; // km
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) => degrees * (math.pi / 180);

  // ✅ Parse images from media or images field
  static List<MediaItem> _parseImages(Map<String, dynamic> map) {
    // Try 'media' field first (new API format)
    if (map['media'] != null && map['media'] is List) {
      final mediaList = map['media'] as List;
      return mediaList
          .map((item) {
            if (item is Map<String, dynamic>) {
              try {
                return MediaItem.fromJson(item);
              } catch (e) {
                return null;
              }
            }
            return null;
          })
          .whereType<MediaItem>()
          .toList();
    }

    // Fallback to 'images' field (old API format) - convert to MediaItem
    if (map['images'] != null && map['images'] is List) {
      final imagesList = map['images'] as List;
      return imagesList
          .asMap()
          .entries
          .map((entry) {
            final img = entry.value;
            if (img is Map<String, dynamic>) {
              try {
                return MediaItem.fromJson(img);
              } catch (e) {
                return null;
              }
            } else if (img is String && img.isNotEmpty) {
              // Create a MediaItem from string URL (use index as fake ID)
              return MediaItem(id: entry.key, url: img);
            }
            return null;
          })
          .whereType<MediaItem>()
          .toList();
    }

    return [];
  }

  // ✅ Parse total reaction with debug
  static int _parseTotalReaction(Map<String, dynamic> map) {
    final value = map['total_reaction'];

    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }

  // ✅ Copy with method for immutable updates
  Place copyWith({
    String? id,
    String? name,
    String? description,
    String? address,
    double? latitude,
    double? longitude,
    int? categoryId,
    double? rating,
    double? averageRating,
    int? reviewsCount,
    List<MediaItem>? images,
    DateTime? createdAt,
    String? createdBy,
    bool? isFavorited,
    double? price,
    List<Category>? categories,
    List<String>? tags,
    List<ReviewModel>? reviews,
    int? totalReaction,
    List<ActivityGroup>? activityGroups,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      categoryId: categoryId ?? this.categoryId,
      rating: rating ?? this.rating,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      isFavorited: isFavorited ?? this.isFavorited,
      price: price ?? this.price,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
      reviews: reviews ?? this.reviews,
      totalReaction: totalReaction ?? this.totalReaction,
      activityGroups: activityGroups ?? this.activityGroups,
    );
  }

  // ✅ Ultra-simple factory - Direct mapping, no conversion!
  factory Place.fromMap(Map<String, dynamic> map) {
    try {
      List<Category>? categories;
      if (map['categories'] != null && map['categories'] is List) {
        categories = (map['categories'] as List)
            .map((cat) => Category(
                  id: cat['id'] != null ? (cat['id'] as num).toInt() : 0,
                  name: cat['name'] ?? '',
                  displayName: cat['display_name'] ?? '',
                ))
            .toList();
      }

      // Parse reviews
      List<ReviewModel>? parsedReviews;
      if (map['reviews'] != null && map['reviews'] is List) {
        parsedReviews = (map['reviews'] as List)
            .map((review) {
              if (review is Map<String, dynamic>) {
                return ReviewModel.fromMap(review);
              }
              return null;
            })
            .where((review) => review != null)
            .cast<ReviewModel>()
            .toList();
      }

      // Parse activity groups
      List<ActivityGroup>? activityGroups;
      if (map['activity_groups'] != null && map['activity_groups'] is List) {
        activityGroups = (map['activity_groups'] as List)
            .map((item) {
              if (item is Map<String, dynamic>) {
                return ActivityGroup.fromJson(item);
              }
              return null;
            })
            .where((group) => group != null)
            .cast<ActivityGroup>()
            .toList();
      }

      return Place(
        id: map['id']?.toString() ?? '',
        name: map['name'] ?? '',
        description: map['description'] ?? '',
        address: map['address'] ?? '',
        latitude: (map['latitude'] ?? 0.0).toDouble(),
        longitude: (map['longitude'] ?? 0.0).toDouble(),
        categoryId: map['category_id'] != null
            ? (map['category_id'] as num).toInt()
            : null,
        rating: (map['rating'] ?? 0.0).toDouble(),
        averageRating: map['average_rating'] != null
            ? (map['average_rating'] as num).toDouble()
            : null,
        reviewsCount: map['reviews_count'] != null
            ? (map['reviews_count'] as num).toInt()
            : null,
        // Parse images from 'media' field (new API) or 'images' field (old API)
        images: _parseImages(map),
        createdAt: map['created_at'] != null
            ? DateTime.parse(map['created_at'])
            : DateTime.now(),
        createdBy: map['user_id']?.toString(),
        // Support both is_favorite and is_favorited from API
        isFavorited: map['is_favorited'] ?? false,
        price: (map['average_price'] ?? map['price'])?.toDouble(),
        categories: categories,
        tags: map['tags'] != null ? List<String>.from(map['tags']) : null,
        reviews: parsedReviews,
        totalReaction: _parseTotalReaction(map),
        activityGroups: activityGroups,
      );
    } catch (e, stackTrace) {
      print('❌ Place.fromMap error: $e');
      print('Stack trace: $stackTrace');
      print('Map data: $map');
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'category_id': categoryId,
      'rating': rating,
      'images': images.map((item) => item.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'user_id': createdBy,
      'is_favorited': isFavorited,
      'price': price,
    };
  }
}

// Review model for UI
class ReviewModel {
  final String id;
  final int? placeId;
  final int? userId;
  final String userName;
  final String? userAvatar;
  final int rating;
  final String? comment;
  final List<dynamic> media;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReviewModel({
    required this.id,
    this.placeId,
    this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    this.comment,
    required this.media,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    // Parse user info
    String userName = 'Người dùng';
    int? userId;
    String? userAvatar;

    if (map['user'] != null) {
      final user = map['user'];
      userId = user['id'] is int ? user['id'] : (user['id'] as num?)?.toInt();
      if (user['name'] != null && user['name'].toString().isNotEmpty) {
        userName = user['name'].toString();
      } else if (user['username'] != null &&
          user['username'].toString().isNotEmpty) {
        userName = user['username'].toString();
      }
      userAvatar = user['avatar'];
    }

    return ReviewModel(
      id: map['id']?.toString() ?? '',
      placeId: map['place_id'] != null
          ? (map['place_id'] is int
              ? map['place_id']
              : (map['place_id'] as num).toInt())
          : null,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      rating: map['rating'] != null
          ? (map['rating'] is int
              ? map['rating']
              : (map['rating'] as num).toInt())
          : 0,
      comment: map['comment'],
      media: map['media'] != null ? List<dynamic>.from(map['media']) : [],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'place_id': placeId,
      'user_id': userId,
      'user_name': userName,
      'user_avatar': userAvatar,
      'rating': rating,
      'comment': comment,
      'media': media,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ReviewModel copyWith({
    String? id,
    int? placeId,
    int? userId,
    String? userName,
    String? userAvatar,
    int? rating,
    String? comment,
    List<dynamic>? media,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      media: media ?? this.media,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

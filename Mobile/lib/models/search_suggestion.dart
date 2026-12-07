// lib/models/search_suggestion.dart
class SearchSuggestion {
  final String placeName;
  final double latitude;
  final double longitude;

  const SearchSuggestion({
    required this.placeName,
    required this.latitude,
    required this.longitude,
  });

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) {
    return SearchSuggestion(
      placeName: json['placeName'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'placeName': placeName,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  SearchSuggestion copyWith({
    String? placeName,
    double? latitude,
    double? longitude,
  }) {
    return SearchSuggestion(
      placeName: placeName ?? this.placeName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  String toString() {
    return 'SearchSuggestion(placeName: $placeName, latitude: $latitude, longitude: $longitude)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchSuggestion &&
        other.placeName == placeName &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode {
    return Object.hash(placeName, latitude, longitude);
  }
}

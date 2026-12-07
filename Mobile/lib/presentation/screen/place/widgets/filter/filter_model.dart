import 'package:equatable/equatable.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';

// ignore: must_be_immutable
class FilterOptions extends Equatable {
  PriceRange? priceRange;
  int? priceMin;
  int? priceMax;
  int? distance;
  int? selectedCategoryId;
  Set<String> selectedTags;
  Set<int>
      activityGroupIds; // Changed from activityGroupKeys (String) to activityGroupIds (int)
  double? minRating;
  SortOption sortBy;
  double? latitude;
  double? longitude;

  FilterOptions({
    this.priceRange,
    this.priceMin,
    this.priceMax,
    this.distance = 0,
    this.selectedCategoryId,
    Set<String>? selectedTags,
    Set<int>? activityGroupIds,
    this.minRating,
    this.sortBy = SortOption.relevance,
    this.latitude,
    this.longitude,
  })  : selectedTags = selectedTags ?? <String>{},
        activityGroupIds = activityGroupIds ?? <int>{};

  FilterOptions copyWith({
    PriceRange? priceRange,
    int? priceMin,
    int? priceMax,
    int? distance,
    int? selectedCategoryId,
    bool clearCategoryId = false, // New parameter to explicitly clear category
    Set<String>? selectedTags,
    Set<int>? activityGroupIds,
    double? minRating,
    SortOption? sortBy,
    double? latitude,
    double? longitude,
  }) {
    return FilterOptions(
      priceRange: priceRange ?? this.priceRange,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      distance: distance ?? this.distance,
      selectedCategoryId: clearCategoryId
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      selectedTags: selectedTags ?? this.selectedTags,
      activityGroupIds: activityGroupIds ?? this.activityGroupIds,
      minRating: minRating ?? this.minRating,
      sortBy: sortBy ?? this.sortBy,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  List<Object?> get props => [
        priceRange,
        priceMin,
        priceMax,
        distance,
        selectedCategoryId,
        selectedTags,
        activityGroupIds,
        minRating,
        sortBy,
        latitude,
        longitude,
      ];
}

enum SortOption {
  relevance,
  distance,
  rating,
  price,
  newest,
}

extension SortOptionExtension on SortOption {
  String get displayName {
    switch (this) {
      case SortOption.relevance:
        return 'Liên quan';
      case SortOption.distance:
        return 'Khoảng cách';
      case SortOption.rating:
        return 'Đánh giá';
      case SortOption.price:
        return 'Giá';
      case SortOption.newest:
        return 'Mới nhất';
    }
  }
}

part of 'filter_sheet_bloc.dart';

sealed class FilterSheetState extends Equatable {
  const FilterSheetState();

  @override
  List<Object?> get props => [];
}

class FilterSheetLoaded extends FilterSheetState {
  final FilterOptions filters;
  final bool useDistanceFilter;
  final PriceRange? selectedPriceRange;
  final List<Category> categories;
  final bool isLoadingCategories;
  final String? categoryError;
  final List<ActivityGroup> activityGroups;
  final bool isLoadingActivityGroups;
  final String? activityGroupError;
  final Set<int> selectedActivityGroupIds;

  const FilterSheetLoaded({
    required this.filters,
    required this.useDistanceFilter,
    this.selectedPriceRange,
    this.categories = const [],
    this.isLoadingCategories = false,
    this.categoryError,
    this.activityGroups = const [],
    this.isLoadingActivityGroups = false,
    this.activityGroupError,
    this.selectedActivityGroupIds = const {},
  });

  FilterSheetLoaded copyWith({
    FilterOptions? filters,
    bool? useDistanceFilter,
    PriceRange? selectedPriceRange,
    List<Category>? categories,
    bool? isLoadingCategories,
    String? categoryError,
    bool clearCategoryError = false,
    List<ActivityGroup>? activityGroups,
    bool? isLoadingActivityGroups,
    String? activityGroupError,
    bool clearActivityGroupError = false,
    Set<int>? selectedActivityGroupIds,
  }) {
    return FilterSheetLoaded(
      filters: filters ?? this.filters,
      useDistanceFilter: useDistanceFilter ?? this.useDistanceFilter,
      selectedPriceRange: selectedPriceRange ?? this.selectedPriceRange,
      categories: categories ?? this.categories,
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      categoryError: clearCategoryError ? null : (categoryError ?? this.categoryError),
      activityGroups: activityGroups ?? this.activityGroups,
      isLoadingActivityGroups:
          isLoadingActivityGroups ?? this.isLoadingActivityGroups,
      activityGroupError: clearActivityGroupError ? null : (activityGroupError ?? this.activityGroupError),
      selectedActivityGroupIds:
          selectedActivityGroupIds ?? this.selectedActivityGroupIds,
    );
  }

  @override
  List<Object?> get props => [
        filters,
        useDistanceFilter,
        selectedPriceRange,
        categories,
        isLoadingCategories,
        categoryError,
        activityGroups, // Include the full list - Equatable will compare by reference
        isLoadingActivityGroups,
        activityGroupError,
        selectedActivityGroupIds,
      ];
}


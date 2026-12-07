import 'package:equatable/equatable.dart';

/// States cho GoogleMapSearchBloc
abstract class GoogleMapSearchState extends Equatable {
  // UI State
  final bool isSearchExpanded;
  final String? selectedKeyword;
  final String? currentAddress;
  final bool isLoadingAddress;
  final double? currentLatitude;
  final double? currentLongitude;
  final String searchText;

  const GoogleMapSearchState({
    this.isSearchExpanded = false,
    this.selectedKeyword,
    this.currentAddress,
    this.isLoadingAddress = false,
    this.currentLatitude,
    this.currentLongitude,
    this.searchText = '',
  });

  @override
  List<Object?> get props => [
        isSearchExpanded,
        selectedKeyword,
        currentAddress,
        isLoadingAddress,
        currentLatitude,
        currentLongitude,
        searchText,
      ];

  GoogleMapSearchState copyWith({
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  });
}

/// State ban đầu
class GoogleMapSearchInitial extends GoogleMapSearchState {
  const GoogleMapSearchInitial({
    super.isSearchExpanded,
    super.selectedKeyword,
    super.currentAddress,
    super.isLoadingAddress,
    super.currentLatitude,
    super.currentLongitude,
    super.searchText,
  });

  @override
  GoogleMapSearchState copyWith({
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  }) {
    return GoogleMapSearchInitial(
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      selectedKeyword: clearSelectedKeyword
          ? null
          : (selectedKeyword ?? this.selectedKeyword),
      currentAddress:
          clearCurrentAddress ? null : (currentAddress ?? this.currentAddress),
      isLoadingAddress: isLoadingAddress ?? this.isLoadingAddress,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      searchText: clearSearchText ? '' : (searchText ?? this.searchText),
    );
  }
}

/// Đang tải
class GoogleMapSearchLoading extends GoogleMapSearchState {
  const GoogleMapSearchLoading({
    super.isSearchExpanded,
    super.selectedKeyword,
    super.currentAddress,
    super.isLoadingAddress,
    super.currentLatitude,
    super.currentLongitude,
    super.searchText,
  });

  @override
  GoogleMapSearchState copyWith({
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  }) {
    return GoogleMapSearchLoading(
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      selectedKeyword: clearSelectedKeyword
          ? null
          : (selectedKeyword ?? this.selectedKeyword),
      currentAddress:
          clearCurrentAddress ? null : (currentAddress ?? this.currentAddress),
      isLoadingAddress: isLoadingAddress ?? this.isLoadingAddress,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      searchText: clearSearchText ? '' : (searchText ?? this.searchText),
    );
  }
}

/// Tìm kiếm thành công
class GoogleMapSearchSuccess extends GoogleMapSearchState {
  final Map<String, dynamic> searchResult;
  final List<Map<String, dynamic>> places;

  const GoogleMapSearchSuccess({
    required this.searchResult,
    this.places = const [],
    super.isSearchExpanded,
    super.selectedKeyword,
    super.currentAddress,
    super.isLoadingAddress,
    super.currentLatitude,
    super.currentLongitude,
    super.searchText,
  });

  @override
  List<Object?> get props => [
        searchResult,
        places,
        ...super.props,
      ];

  @override
  GoogleMapSearchState copyWith({
    Map<String, dynamic>? searchResult,
    List<Map<String, dynamic>>? places,
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  }) {
    return GoogleMapSearchSuccess(
      searchResult: searchResult ?? this.searchResult,
      places: places ?? this.places,
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      selectedKeyword: clearSelectedKeyword
          ? null
          : (selectedKeyword ?? this.selectedKeyword),
      currentAddress:
          clearCurrentAddress ? null : (currentAddress ?? this.currentAddress),
      isLoadingAddress: isLoadingAddress ?? this.isLoadingAddress,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      searchText: clearSearchText ? '' : (searchText ?? this.searchText),
    );
  }
}

/// Tìm kiếm địa điểm thành công
class GoogleMapSearchPlacesSuccess extends GoogleMapSearchState {
  final List<Map<String, dynamic>> places;

  const GoogleMapSearchPlacesSuccess({
    required this.places,
    super.isSearchExpanded,
    super.selectedKeyword,
    super.currentAddress,
    super.isLoadingAddress,
    super.currentLatitude,
    super.currentLongitude,
    super.searchText,
  });

  @override
  List<Object?> get props => [
        places,
        ...super.props,
      ];

  @override
  GoogleMapSearchState copyWith({
    List<Map<String, dynamic>>? places,
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  }) {
    return GoogleMapSearchPlacesSuccess(
      places: places ?? this.places,
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      selectedKeyword: clearSelectedKeyword
          ? null
          : (selectedKeyword ?? this.selectedKeyword),
      currentAddress:
          clearCurrentAddress ? null : (currentAddress ?? this.currentAddress),
      isLoadingAddress: isLoadingAddress ?? this.isLoadingAddress,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      searchText: clearSearchText ? '' : (searchText ?? this.searchText),
    );
  }
}

/// Lỗi
class GoogleMapSearchError extends GoogleMapSearchState {
  final String message;

  const GoogleMapSearchError(
    this.message, {
    super.isSearchExpanded,
    super.selectedKeyword,
    super.currentAddress,
    super.isLoadingAddress,
    super.currentLatitude,
    super.currentLongitude,
    super.searchText,
  });

  @override
  List<Object?> get props => [
        message,
        ...super.props,
      ];

  @override
  GoogleMapSearchState copyWith({
    String? message,
    bool? isSearchExpanded,
    String? selectedKeyword,
    String? currentAddress,
    bool? isLoadingAddress,
    double? currentLatitude,
    double? currentLongitude,
    String? searchText,
    bool clearSelectedKeyword = false,
    bool clearCurrentAddress = false,
    bool clearSearchText = false,
  }) {
    return GoogleMapSearchError(
      message ?? this.message,
      isSearchExpanded: isSearchExpanded ?? this.isSearchExpanded,
      selectedKeyword: clearSelectedKeyword
          ? null
          : (selectedKeyword ?? this.selectedKeyword),
      currentAddress:
          clearCurrentAddress ? null : (currentAddress ?? this.currentAddress),
      isLoadingAddress: isLoadingAddress ?? this.isLoadingAddress,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      searchText: clearSearchText ? '' : (searchText ?? this.searchText),
    );
  }
}

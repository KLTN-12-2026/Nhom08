import 'package:equatable/equatable.dart';

/// Events cho GoogleMapSearchBloc
abstract class GoogleMapSearchEvent extends Equatable {
  const GoogleMapSearchEvent();

  @override
  List<Object?> get props => [];
}

/// Thay đổi query tìm kiếm
class GoogleMapSearchQueryChanged extends GoogleMapSearchEvent {
  final String query;
  final String? location;
  final String? hl;
  final String? gl;
  final String? googleDomain;
  final double? latitude;
  final double? longitude;
  final String? cr;
  final String? lr;
  final String? apiKey;

  const GoogleMapSearchQueryChanged({
    required this.query,
    this.location,
    this.hl,
    this.gl,
    this.googleDomain,
    this.latitude,
    this.longitude,
    this.cr,
    this.lr,
    this.apiKey,
  });

  @override
  List<Object?> get props =>
      [query, location, hl, gl, googleDomain, latitude, longitude, cr, lr, apiKey];
}

/// Tìm kiếm với các tham số
class GoogleMapSearchRequested extends GoogleMapSearchEvent {
  final String query;
  final String? location;
  final String? hl;
  final String? gl;
  final String? googleDomain;
  final double? latitude;
  final double? longitude;
  final String? cr;
  final String? lr;
  final String? apiKey;

  const GoogleMapSearchRequested({
    required this.query,
    this.location,
    this.hl,
    this.gl,
    this.googleDomain,
    this.latitude,
    this.longitude,
    this.cr,
    this.lr,
    this.apiKey,
  });

  @override
  List<Object?> get props =>
      [query, location, hl, gl, googleDomain, latitude, longitude, cr, lr, apiKey];
}

/// Tìm kiếm địa điểm (places)
class GoogleMapSearchPlacesRequested extends GoogleMapSearchEvent {
  final String query;
  final String? location;
  final String? hl;
  final String? gl;
  final String? googleDomain;
  final double? latitude;
  final double? longitude;
  final String? cr;
  final String? lr;
  final String? apiKey;

  const GoogleMapSearchPlacesRequested({
    required this.query,
    this.location,
    this.hl,
    this.gl,
    this.googleDomain,
    this.latitude,
    this.longitude,
    this.cr,
    this.lr,
    this.apiKey,
  });

  @override
  List<Object?> get props =>
      [query, location, hl, gl, googleDomain, latitude, longitude, cr, lr, apiKey];
}

/// Reset search
class GoogleMapSearchReset extends GoogleMapSearchEvent {
  const GoogleMapSearchReset();
}

/// Toggle search expanded/collapsed
class SearchExpandedToggled extends GoogleMapSearchEvent {
  const SearchExpandedToggled();
}

/// Keyword được chọn từ popular keywords
class KeywordSelected extends GoogleMapSearchEvent {
  final String? keyword;

  const KeywordSelected(this.keyword);

  @override
  List<Object?> get props => [keyword];
}

/// Request current location
class LocationRequested extends GoogleMapSearchEvent {
  const LocationRequested();
}

/// Current location updated
class CurrentLocationUpdated extends GoogleMapSearchEvent {
  final double? latitude;
  final double? longitude;
  final String? address;

  const CurrentLocationUpdated({
    this.latitude,
    this.longitude,
    this.address,
  });

  @override
  List<Object?> get props => [latitude, longitude, address];
}

/// Location loading state changed
class LocationLoadingChanged extends GoogleMapSearchEvent {
  final bool isLoading;

  const LocationLoadingChanged(this.isLoading);

  @override
  List<Object?> get props => [isLoading];
}

/// Search text changed (for UI state only)
class SearchTextChanged extends GoogleMapSearchEvent {
  final String text;

  const SearchTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}


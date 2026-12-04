part of 'account_bloc.dart';

// Import PlaceModel if not available via part of
// Since this is a part file, it shares imports with the main file.
// But let's check if PlaceModel is available.
// It is imported in account_bloc.dart, so it should be available here.

sealed class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

final class AccountInitial extends AccountState {}

final class AccountLoading extends AccountState {}

final class AccountLoaded extends AccountState {
  final User? user;
  const AccountLoaded({required this.user});

  AccountLoaded copyWith({
    User? user,
  }) {
    return AccountLoaded(
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [user];
}

final class AccountLoggedOut extends AccountState {}

final class AccountError extends AccountState {
  final String message;
  const AccountError({required this.message});

  @override
  List<Object?> get props => [message];
}

final class MyPlacesLoading extends AccountState {}

final class MyPlacesLoaded extends AccountState {
  final List<PlaceModel> places;
  final bool hasMore;
  final int page;
  final String status;
  final bool isLoadingMore;

  const MyPlacesLoaded({
    required this.places,
    this.hasMore = true,
    this.page = 1,
    this.status = '0',
    this.isLoadingMore = false,
  });

  MyPlacesLoaded copyWith({
    List<PlaceModel>? places,
    bool? hasMore,
    int? page,
    String? status,
    bool? isLoadingMore,
  }) {
    return MyPlacesLoaded(
      places: places ?? this.places,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      status: status ?? this.status,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [places, hasMore, page, status, isLoadingMore];
}

final class MyPlacesError extends AccountState {
  final String message;
  const MyPlacesError(this.message);

  @override
  List<Object?> get props => [message];
}

final class MyPlaceDeleteSuccess extends AccountState {
  final int placeId;
  const MyPlaceDeleteSuccess(this.placeId);

  @override
  List<Object?> get props => [placeId];
}

final class AvatarUpdating extends AccountState {
  final User? user;
  const AvatarUpdating({this.user});

  @override
  List<Object?> get props => [user];
}

final class UserInfoUpdating extends AccountState {
  final User? user;
  const UserInfoUpdating({this.user});

  @override
  List<Object?> get props => [user];
}

final class AccountUpdateSuccess extends AccountState {
  final User user;
  const AccountUpdateSuccess({required this.user});

  @override
  List<Object?> get props => [user];
}

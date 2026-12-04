part of 'account_bloc.dart';

class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccountEvent extends AccountEvent {}

class LogoutEvent extends AccountEvent {
  final dynamic authBloc; // Using dynamic to avoid circular dependency

  const LogoutEvent(this.authBloc);

  @override
  List<Object?> get props => [authBloc];
}

class LoadMyPlacesEvent extends AccountEvent {
  final int page;
  final String? status;

  const LoadMyPlacesEvent({this.page = 1, this.status});

  @override
  List<Object> get props => [page, status ?? ''];
}

class DeleteMyPlaceEvent extends AccountEvent {
  final int placeId;
  final bool force;
  final String? reason;

  const DeleteMyPlaceEvent(
      {required this.placeId, this.force = false, this.reason});

  @override
  List<Object> get props => [placeId, force, reason ?? ''];
}

class UpdateUserInfoEvent extends AccountEvent {
  final String name;
  final String? phone;

  const UpdateUserInfoEvent({
    required this.name,
    this.phone,
  });

  @override
  List<Object?> get props => [name, phone];
}

class UpdateAvatarEvent extends AccountEvent {
  final File avatar;

  const UpdateAvatarEvent(this.avatar);

  @override
  List<Object> get props => [avatar];
}

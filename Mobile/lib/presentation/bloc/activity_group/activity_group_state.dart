part of 'activity_group_bloc.dart';

sealed class ActivityGroupState extends Equatable {
  const ActivityGroupState();

  @override
  List<Object?> get props => [];
}

class ActivityGroupInitial extends ActivityGroupState {}

class ActivityGroupLoading extends ActivityGroupState {}

class ActivityGroupLoaded extends ActivityGroupState {
  final List<ActivityGroup> groups;
  final bool isRefreshing;

  const ActivityGroupLoaded({
    required this.groups,
    this.isRefreshing = false,
  });

  ActivityGroupLoaded copyWith({
    List<ActivityGroup>? groups,
    bool? isRefreshing,
  }) {
    return ActivityGroupLoaded(
      groups: groups ?? this.groups,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [groups.length, isRefreshing];
}

class ActivityGroupError extends ActivityGroupState {
  final String message;
  const ActivityGroupError(this.message);

  @override
  List<Object?> get props => [message];
}


part of 'activity_group_bloc.dart';

sealed class ActivityGroupEvent extends Equatable {
  const ActivityGroupEvent();

  @override
  List<Object?> get props => [];
}

class ActivityGroupsRequested extends ActivityGroupEvent {
  const ActivityGroupsRequested();
}

class ActivityGroupsRefreshed extends ActivityGroupEvent {
  const ActivityGroupsRefreshed();
}


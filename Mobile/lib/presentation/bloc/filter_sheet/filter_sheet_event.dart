part of 'filter_sheet_bloc.dart';

sealed class FilterSheetEvent extends Equatable {
  const FilterSheetEvent();

  @override
  List<Object?> get props => [];
}

class FilterSheetInitialized extends FilterSheetEvent {
  const FilterSheetInitialized();
}

class ActivityGroupsRequested extends FilterSheetEvent {
  const ActivityGroupsRequested();
}

class PriceRangeChanged extends FilterSheetEvent {
  final PriceRange? priceRange;

  const PriceRangeChanged(this.priceRange);

  @override
  List<Object?> get props => [priceRange];
}

class DistanceChanged extends FilterSheetEvent {
  final int distance;

  const DistanceChanged(this.distance);

  @override
  List<Object?> get props => [distance];
}

class DistanceFilterToggled extends FilterSheetEvent {
  final bool enabled;

  const DistanceFilterToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class ActivityGroupToggled extends FilterSheetEvent {
  final int activityGroupId;

  const ActivityGroupToggled(this.activityGroupId);

  @override
  List<Object?> get props => [activityGroupId];
}

class ActivityGroupsCleared extends FilterSheetEvent {
  const ActivityGroupsCleared();
}

class TagToggled extends FilterSheetEvent {
  final String tag;

  const TagToggled(this.tag);

  @override
  List<Object?> get props => [tag];
}

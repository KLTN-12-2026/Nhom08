// lib/presentation/bloc/filter_sheet/filter_sheet_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/models/category.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';
import '../../../services/activity_service.dart';
import '../../../../core/utils/error_message_helper.dart';

part 'filter_sheet_event.dart';
part 'filter_sheet_state.dart';

class FilterSheetBloc extends Bloc<FilterSheetEvent, FilterSheetState> {
  final CategoryService _categoryService;

  FilterSheetBloc({
    required CategoryService categoryService,
    FilterOptions? initialFilters,
  })  : _categoryService = categoryService,
        super(FilterSheetLoaded(
          filters: initialFilters ?? FilterOptions(),
          useDistanceFilter: (initialFilters?.distance ?? 0) > 0,
          selectedPriceRange: initialFilters?.priceRange,
          selectedActivityGroupIds:
              Set<int>.from(initialFilters?.activityGroupIds ?? {}),
        )) {
    on<FilterSheetInitialized>(_onInitialized);
    on<ActivityGroupsRequested>(_onActivityGroupsRequested);
    on<PriceRangeChanged>(_onPriceRangeChanged);
    on<DistanceChanged>(_onDistanceChanged);
    on<DistanceFilterToggled>(_onDistanceFilterToggled);
    on<ActivityGroupToggled>(_onActivityGroupToggled);
    on<ActivityGroupsCleared>(_onActivityGroupsCleared);
    on<TagToggled>(_onTagToggled);

    // Initialize on creation
    add(const FilterSheetInitialized());
  }

  Future<void> _onInitialized(
    FilterSheetInitialized event,
    Emitter<FilterSheetState> emit,
  ) async {
    // Load activity groups on initialization
    add(const ActivityGroupsRequested());
  }

  Future<void> _onActivityGroupsRequested(
    ActivityGroupsRequested event,
    Emitter<FilterSheetState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    emit(currentState.copyWith(
      isLoadingActivityGroups: true,
      clearActivityGroupError: true,
    ));

    try {
      final groups = await _categoryService.getActivityGroups();

      // Re-read state after async to get latest (categories may have loaded)
      final updatedState = state;
      if (updatedState is FilterSheetLoaded) {
        emit(updatedState.copyWith(
          activityGroups: List<ActivityGroup>.from(groups),
          isLoadingActivityGroups: false,
          clearActivityGroupError: true,
        ));
      }
    } catch (e) {
      final updatedState = state;
      if (updatedState is FilterSheetLoaded) {
        emit(updatedState.copyWith(
          isLoadingActivityGroups: false,
          activityGroupError: ErrorMessageHelper.getFriendlyMessage(e),
        ));
      }
    }
  }

  void _onPriceRangeChanged(
    PriceRangeChanged event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    int? priceMin;
    int? priceMax;
    if (event.priceRange != null) {
      switch (event.priceRange!) {
        case PriceRange.low:
          priceMin = null;
          priceMax = 200000;
          break;
        case PriceRange.medium:
          priceMin = 200000;
          priceMax = 500000;
          break;
        case PriceRange.high:
          priceMin = 500000;
          priceMax = null;
          break;
      }
    }

    final updatedFilters = currentState.filters.copyWith(
      priceRange: event.priceRange,
      priceMin: priceMin,
      priceMax: priceMax,
    );

    emit(currentState.copyWith(
      filters: updatedFilters,
      selectedPriceRange: event.priceRange,
    ));
  }

  void _onDistanceChanged(
    DistanceChanged event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    final updatedFilters = currentState.filters.copyWith(
      distance: event.distance,
    );

    emit(currentState.copyWith(filters: updatedFilters));
  }

  void _onDistanceFilterToggled(
    DistanceFilterToggled event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    FilterOptions updatedFilters;
    if (!event.enabled) {
      // If disabling, set distance = 0 and clear location
      updatedFilters = currentState.filters.copyWith(
        distance: 0,
        latitude: null,
        longitude: null,
      );
    } else {
      // If enabling and distance is 0, set default to 5km
      final distance = (currentState.filters.distance ?? 0) > 0
          ? currentState.filters.distance
          : 5;
      updatedFilters = currentState.filters.copyWith(distance: distance);
    }

    emit(currentState.copyWith(
      filters: updatedFilters,
      useDistanceFilter: event.enabled,
    ));
  }

  void _onActivityGroupToggled(
    ActivityGroupToggled event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    final currentIds = Set<int>.from(currentState.filters.activityGroupIds);
    if (currentIds.contains(event.activityGroupId)) {
      currentIds.remove(event.activityGroupId);
    } else {
      currentIds.add(event.activityGroupId);
    }

    final updatedFilters = currentState.filters.copyWith(
      activityGroupIds: currentIds,
    );

    emit(currentState.copyWith(
      filters: updatedFilters,
      selectedActivityGroupIds: currentIds,
    ));
  }

  void _onActivityGroupsCleared(
    ActivityGroupsCleared event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    final updatedFilters = currentState.filters.copyWith(
      activityGroupIds: {},
    );

    emit(currentState.copyWith(
      filters: updatedFilters,
      selectedActivityGroupIds: {},
    ));
  }

  void _onTagToggled(
    TagToggled event,
    Emitter<FilterSheetState> emit,
  ) {
    final currentState = state;
    if (currentState is! FilterSheetLoaded) return;

    final newTags = Set<String>.from(currentState.filters.selectedTags);
    if (newTags.contains(event.tag)) {
      newTags.remove(event.tag);
    } else {
      newTags.add(event.tag);
    }

    final updatedFilters = currentState.filters.copyWith(
      selectedTags: newTags,
    );

    emit(currentState.copyWith(filters: updatedFilters));
  }
}

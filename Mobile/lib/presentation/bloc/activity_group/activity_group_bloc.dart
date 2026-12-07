import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';

import '../../../services/activity_service.dart';
import 'package:trove/core/utils/error_message_helper.dart';

part 'activity_group_event.dart';
part 'activity_group_state.dart';

class ActivityGroupBloc extends Bloc<ActivityGroupEvent, ActivityGroupState> {
  final CategoryService _categoryService;

  ActivityGroupBloc({required CategoryService categoryService})
      : _categoryService = categoryService,
        super(ActivityGroupInitial()) {
    on<ActivityGroupsRequested>(_onRequested);
    on<ActivityGroupsRefreshed>(_onRefreshed);
  }

  Future<void> _onRequested(
    ActivityGroupsRequested event,
    Emitter<ActivityGroupState> emit,
  ) async {
    await _loadGroups(emit, showLoading: true);
  }

  Future<void> _onRefreshed(
    ActivityGroupsRefreshed event,
    Emitter<ActivityGroupState> emit,
  ) async {
    await _loadGroups(emit, showLoading: false);
  }

  Future<void> _loadGroups(
    Emitter<ActivityGroupState> emit, {
    required bool showLoading,
  }) async {
    final currentState = state;
    if (showLoading || currentState is! ActivityGroupLoaded) {
      emit(ActivityGroupLoading());
    } else {
      emit(currentState.copyWith(isRefreshing: true));
    }

    try {
      final groups = await _categoryService.getActivityGroups();
      emit(ActivityGroupLoaded(groups: groups));
    } catch (e) {
      emit(ActivityGroupError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }
}

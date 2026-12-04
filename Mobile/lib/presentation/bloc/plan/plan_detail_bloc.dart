import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/models/plan.dart';
import 'package:trove/services/plan_service.dart';
import 'package:trove/services/plan_schedule_service.dart';

part 'plan_detail_event.dart';
part 'plan_detail_state.dart';

class PlanDetailBloc extends Bloc<PlanDetailEvent, PlanDetailState> {
  final PlanService planService;
  final PlanScheduleService _scheduleService;
  bool _isScheduleInitialized = false;

  PlanDetailBloc({
    required this.planService,
    PlanScheduleService? scheduleService,
  })  : _scheduleService = scheduleService ?? PlanScheduleService(),
        super(const PlanDetailInitial()) {
    on<PlanDetailStarted>(_onStarted);
    on<PlanDetailRefreshed>(_onRefreshed);
    on<PlanDetailScheduleUpdated>(_onScheduleUpdated);
  }

  Future<void> _ensureScheduleInitialized() async {
    if (_isScheduleInitialized) return;
    await _scheduleService.init();
    _isScheduleInitialized = true;
  }

  Future<void> _onStarted(
    PlanDetailStarted event,
    Emitter<PlanDetailState> emit,
  ) async {
    final planId = event.planId;
    emit(PlanDetailLoading(planId: planId));

    try {
      await _ensureScheduleInitialized();
      final plan = await planService.getPlanDetail(planId);
      if (plan == null) {
        throw Exception('Plan not found');
      }
      final localSchedule = _scheduleService.getScheduledDate(planId);

      emit(PlanDetailLoaded(
        planId: planId,
        plan: plan,
        localScheduledDate: localSchedule,
      ));
    } catch (e) {
      emit(PlanDetailError(
        planId: planId,
        message: e.toString(),
      ));
    }
  }

  Future<void> _onRefreshed(
    PlanDetailRefreshed event,
    Emitter<PlanDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PlanDetailBaseState) return;

    final planId = currentState.planId;
    emit(PlanDetailLoading(planId: planId));

    try {
      await _ensureScheduleInitialized();
      final plan = await planService.getPlanDetail(planId);
      if (plan == null) {
        throw Exception('Plan not found');
      }
      final localSchedule = _scheduleService.getScheduledDate(planId);

      emit(PlanDetailLoaded(
        planId: planId,
        plan: plan,
        localScheduledDate: localSchedule,
      ));
    } catch (e) {
      emit(PlanDetailError(
        planId: planId,
        message: e.toString(),
      ));
    }
  }

  Future<void> _onScheduleUpdated(
    PlanDetailScheduleUpdated event,
    Emitter<PlanDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PlanDetailLoaded) return;

    final planId = currentState.planId;
    final scheduledDate = event.scheduledDate;

    await _ensureScheduleInitialized();
    await _scheduleService.setScheduledDate(planId, scheduledDate);

    emit(currentState.copyWith(localScheduledDate: scheduledDate));
  }
}



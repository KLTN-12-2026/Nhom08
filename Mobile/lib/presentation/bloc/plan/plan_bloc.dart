import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/services/plan_service.dart';
import 'plan_event.dart';
import 'plan_state.dart';
import 'package:trove/core/utils/error_message_helper.dart';

class PlanBloc extends Bloc<PlanEvent, PlanState> {
  final PlanService planService;

  PlanBloc({required this.planService}) : super(PlanInitial()) {
    on<GetPlans>(_onGetPlans);
    on<DeletePlan>(_onDeletePlan);
  }

  Future<void> _onGetPlans(GetPlans event, Emitter<PlanState> emit) async {
    if (!event.isRefresh && state is! PlanLoaded) {
      emit(PlanLoading());
    }

    try {
      final plans = await planService.getSavedPlans(page: 1);
      emit(PlanLoaded(plans: plans));
    } catch (e) {
      emit(PlanError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onDeletePlan(DeletePlan event, Emitter<PlanState> emit) async {
    final currentState = state;
    if (currentState is PlanLoaded) {
      emit(currentState.copyWith(isDeleting: true));
      try {
        await planService.deletePlan(event.planId);
        final updatedPlans = List.of(currentState.plans)
          ..removeWhere((p) => p.id == event.planId);
        emit(PlanLoaded(plans: updatedPlans, isDeleting: false));
      } catch (e) {
        emit(currentState.copyWith(isDeleting: false));
      }
    }
  }
}

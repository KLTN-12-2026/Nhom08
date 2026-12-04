import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../services/group_plan_service.dart';
import 'group_plan_event.dart';
import 'group_plan_state.dart';

class GroupPlanBloc extends Bloc<GroupPlanEvent, GroupPlanState> {
  final GroupPlanService _service;

  GroupPlanBloc({GroupPlanService? service})
      : _service = service ?? groupPlanService,
        super(const GroupPlanInitial()) {
    on<LoadGroupPlans>(_onLoadPlans);
    on<LoadGroupPlanDetail>(_onLoadPlanDetail);
    on<CreateGroupPlanSubmitted>(_onCreatePlanSubmitted);
    on<VoteOptionToggled>(_onVoteOptionToggled);
    on<AddCandidateOptionSubmitted>(_onAddCandidateOption);
    on<FinalizePlanSubmitted>(_onFinalizePlanSubmitted);
    on<JoinPlanByCodeSubmitted>(_onJoinPlanByCode);
    on<PreviewPlanByCodeSubmitted>(_onPreviewPlanByCode);
    on<LeaveGroupPlanSubmitted>(_onLeavePlan);
    on<InviteGroupPlanParticipantsSubmitted>(_onInviteParticipants);
    on<DeleteGroupPlanSubmitted>(_onDeletePlan);
  }

  Future<void> _onLoadPlans(
    LoadGroupPlans event,
    Emitter<GroupPlanState> emit,
  ) async {
    emit(const GroupPlanLoading());
    try {
      final plans = await _service.getPlans();
      emit(GroupPlanListLoaded(plans: plans));
    } catch (e) {
      emit(GroupPlanError('Không thể tải danh sách kế hoạch: $e'));
    }
  }

  Future<void> _onLoadPlanDetail(
    LoadGroupPlanDetail event,
    Emitter<GroupPlanState> emit,
  ) async {
    emit(const GroupPlanLoading());
    try {
      final plan = await _service.getPlanById(event.planId);
      if (plan != null) {
        emit(GroupPlanDetailLoaded(plan: plan));
      } else {
        emit(const GroupPlanError('Không tìm thấy kế hoạch'));
      }
    } catch (e) {
      emit(GroupPlanError('Lỗi tải chi tiết kế hoạch: $e'));
    }
  }

  Future<void> _onCreatePlanSubmitted(
    CreateGroupPlanSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    emit(const GroupPlanLoading());
    try {
      final plan = await _service.createPlan(
        title: event.title,
        category: event.category,
        description: event.description,
        creatorName: event.creatorName,
        scheduledAt: event.scheduledAt,
        budgetRange: event.budgetRange,
        initialOptions: event.initialOptions,
      );
      emit(GroupPlanCreatedSuccess(plan));
    } catch (e) {
      emit(GroupPlanError('Không thể tạo kế hoạch: $e'));
    }
  }

  Future<void> _onVoteOptionToggled(
    VoteOptionToggled event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      final updatedPlan = await _service.toggleVote(
        planId: event.planId,
        optionId: event.optionId,
        voterName: event.voterName,
      );
      emit(GroupPlanDetailLoaded(
        plan: updatedPlan,
        actionMessage: 'Đã cập nhật bình chọn!',
      ));
    } catch (e) {
      emit(GroupPlanError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAddCandidateOption(
    AddCandidateOptionSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      final updatedPlan = await _service.addOption(
        planId: event.planId,
        title: event.title,
        address: event.address,
        note: event.note,
        estimatedPrice: event.estimatedPrice,
      );
      emit(GroupPlanDetailLoaded(
        plan: updatedPlan,
        actionMessage: 'Đã thêm địa điểm bình chọn mới!',
      ));
    } catch (e) {
      emit(GroupPlanError('Lỗi thêm địa điểm: $e'));
    }
  }

  Future<void> _onFinalizePlanSubmitted(
    FinalizePlanSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      final updatedPlan = await _service.finalizePlan(
        planId: event.planId,
        chosenOptionId: event.chosenOptionId,
        selectionMethod: event.selectionMethod,
      );
      emit(GroupPlanDetailLoaded(
        plan: updatedPlan,
        actionMessage: '🎉 Đã chốt kế hoạch thành công!',
      ));
    } catch (e) {
      emit(GroupPlanError('Lỗi chốt kế hoạch: $e'));
    }
  }

  Future<void> _onJoinPlanByCode(
    JoinPlanByCodeSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    emit(const GroupPlanLoading());
    try {
      final plan = await _service.joinPlan(event.code);
      emit(GroupPlanDetailLoaded(
        plan: plan,
        actionMessage: 'Đã tham gia kế hoạch!',
      ));
    } catch (e) {
      emit(GroupPlanError('Lỗi tìm kế hoạch: $e'));
    }
  }

  Future<void> _onPreviewPlanByCode(
    PreviewPlanByCodeSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    emit(const GroupPlanLoading());
    try {
      final plan = await _service.getPlanByCode(event.code);
      if (plan == null) {
        emit(const GroupPlanError('Không tìm thấy kế hoạch với mã này'));
        return;
      }
      emit(GroupPlanPreviewLoaded(plan));
    } catch (e) {
      emit(GroupPlanError('Lỗi tải thông tin kế hoạch: $e'));
    }
  }

  Future<void> _onLeavePlan(
    LeaveGroupPlanSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      final plan = await _service.leavePlan(event.planId);
      emit(GroupPlanDetailLoaded(
        plan: plan,
        actionMessage: 'Đã rời kế hoạch.',
      ));
    } catch (e) {
      emit(GroupPlanError('Không thể rời kế hoạch: $e'));
    }
  }

  Future<void> _onInviteParticipants(
    InviteGroupPlanParticipantsSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      final plan = await _service.inviteParticipants(
        planId: event.planId,
        userIds: event.userIds,
      );
      emit(GroupPlanDetailLoaded(
        plan: plan,
        actionMessage: 'Đã gửi lời mời tham gia.',
      ));
    } catch (e) {
      emit(GroupPlanError('Không thể gửi lời mời: $e'));
    }
  }

  Future<void> _onDeletePlan(
    DeleteGroupPlanSubmitted event,
    Emitter<GroupPlanState> emit,
  ) async {
    try {
      await _service.deletePlan(event.planId);
      final plans = await _service.getPlans();
      emit(GroupPlanListLoaded(
        plans: plans,
        actionMessage: 'Đã xóa kế hoạch',
      ));
    } catch (e) {
      emit(GroupPlanError('Không thể xóa kế hoạch: $e'));
    }
  }
}

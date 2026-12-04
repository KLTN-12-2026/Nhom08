import 'package:equatable/equatable.dart';
import '../../../models/group_plan.dart';

abstract class GroupPlanEvent extends Equatable {
  const GroupPlanEvent();

  @override
  List<Object?> get props => [];
}

class LoadGroupPlans extends GroupPlanEvent {
  const LoadGroupPlans();
}

class LoadGroupPlanDetail extends GroupPlanEvent {
  final String planId;
  const LoadGroupPlanDetail(this.planId);

  @override
  List<Object?> get props => [planId];
}

class CreateGroupPlanSubmitted extends GroupPlanEvent {
  final String title;
  final PlanCategoryType category;
  final String? description;
  final String creatorName;
  final DateTime scheduledAt;
  final String? budgetRange;
  final List<PlanVoteOption> initialOptions;

  const CreateGroupPlanSubmitted({
    required this.title,
    required this.category,
    this.description,
    required this.creatorName,
    required this.scheduledAt,
    this.budgetRange,
    required this.initialOptions,
  });

  @override
  List<Object?> get props => [
        title,
        category,
        description,
        creatorName,
        scheduledAt,
        budgetRange,
        initialOptions
      ];
}

class VoteOptionToggled extends GroupPlanEvent {
  final String planId;
  final String optionId;
  final String voterName;

  const VoteOptionToggled({
    required this.planId,
    required this.optionId,
    required this.voterName,
  });

  @override
  List<Object?> get props => [planId, optionId, voterName];
}

class AddCandidateOptionSubmitted extends GroupPlanEvent {
  final String planId;
  final String title;
  final String address;
  final String? note;
  final String? estimatedPrice;

  const AddCandidateOptionSubmitted({
    required this.planId,
    required this.title,
    required this.address,
    this.note,
    this.estimatedPrice,
  });

  @override
  List<Object?> get props => [planId, title, address, note, estimatedPrice];
}

class FinalizePlanSubmitted extends GroupPlanEvent {
  final String planId;
  final String chosenOptionId;
  final String selectionMethod; // 'majority_vote' | 'spin_wheel'

  const FinalizePlanSubmitted({
    required this.planId,
    required this.chosenOptionId,
    required this.selectionMethod,
  });

  @override
  List<Object?> get props => [planId, chosenOptionId, selectionMethod];
}

class JoinPlanByCodeSubmitted extends GroupPlanEvent {
  final String code;

  const JoinPlanByCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class PreviewPlanByCodeSubmitted extends GroupPlanEvent {
  final String code;

  const PreviewPlanByCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class LeaveGroupPlanSubmitted extends GroupPlanEvent {
  final String planId;

  const LeaveGroupPlanSubmitted(this.planId);

  @override
  List<Object?> get props => [planId];
}

class InviteGroupPlanParticipantsSubmitted extends GroupPlanEvent {
  final String planId;
  final List<int> userIds;

  const InviteGroupPlanParticipantsSubmitted({
    required this.planId,
    required this.userIds,
  });

  @override
  List<Object?> get props => [planId, userIds];
}

class DeleteGroupPlanSubmitted extends GroupPlanEvent {
  final String planId;

  const DeleteGroupPlanSubmitted(this.planId);

  @override
  List<Object?> get props => [planId];
}

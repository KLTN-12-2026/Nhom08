import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Các loại kế hoạch hỗ trợ bình chọn
enum PlanCategoryType {
  dating, // Hẹn hò lãng mạn
  classReunion, // Họp lớp / Cựu sinh viên
  friends, // Nhóm bạn tụ tập
  party, // Ăn nhậu / Tiệc tùng
  picnic, // Du lịch / Dã ngoại
  entertainment, // Giải trí / Boardgame / Karaoke
}

extension PlanCategoryTypeExtension on PlanCategoryType {
  String get id {
    switch (this) {
      case PlanCategoryType.dating:
        return 'dating';
      case PlanCategoryType.classReunion:
        return 'class_reunion';
      case PlanCategoryType.friends:
        return 'friends';
      case PlanCategoryType.party:
        return 'party';
      case PlanCategoryType.picnic:
        return 'picnic';
      case PlanCategoryType.entertainment:
        return 'entertainment';
    }
  }

  String get label {
    switch (this) {
      case PlanCategoryType.dating:
        return 'Hẹn hò';
      case PlanCategoryType.classReunion:
        return 'Họp lớp';
      case PlanCategoryType.friends:
        return 'Nhóm bạn';
      case PlanCategoryType.party:
        return 'Ăn nhậu / Tiệc';
      case PlanCategoryType.picnic:
        return 'Du lịch / Dã ngoại';
      case PlanCategoryType.entertainment:
        return 'Giải trí / Vui chơi';
    }
  }

  String get description {
    switch (this) {
      case PlanCategoryType.dating:
        return 'Không gian lãng mạn, ấm cúng dành riêng cho 2 người';
      case PlanCategoryType.classReunion:
        return 'Địa điểm rộng rãi, hoài niệm, phù hợp tụ họp đông người';
      case PlanCategoryType.friends:
        return 'Tụ tập chém gió, cà phê, dạo phố cuối tuần cùng hội bạn';
      case PlanCategoryType.party:
        return 'Quán nướng bia, không khí sôi động, bung lụa hết nấc';
      case PlanCategoryType.picnic:
        return 'Trốn khỏi phố thị, hòa mình cùng thiên nhiên xanh mát';
      case PlanCategoryType.entertainment:
        return 'Karaoke, xem phim, boardgame, trượt băng xả stress';
    }
  }

  FaIconData get icon {
    switch (this) {
      case PlanCategoryType.dating:
        return FontAwesomeIcons.heart;
      case PlanCategoryType.classReunion:
        return FontAwesomeIcons.graduationCap;
      case PlanCategoryType.friends:
        return FontAwesomeIcons.users;
      case PlanCategoryType.party:
        return FontAwesomeIcons.champagneGlasses;
      case PlanCategoryType.picnic:
        return FontAwesomeIcons.campground;
      case PlanCategoryType.entertainment:
        return FontAwesomeIcons.gamepad;
    }
  }

  Color get color {
    switch (this) {
      case PlanCategoryType.dating:
        return const Color(0xFFE91E63); // Hồng đỏ
      case PlanCategoryType.classReunion:
        return const Color(0xFF3F51B5); // Chàm / Indigo
      case PlanCategoryType.friends:
        return const Color(0xFFFF9800); // Cam năng động
      case PlanCategoryType.party:
        return const Color(0xFF9C27B0); // Tím tiệc tùng
      case PlanCategoryType.picnic:
        return const Color(0xFF4CAF50); // Xanh lá thiên nhiên
      case PlanCategoryType.entertainment:
        return const Color(0xFF00BCD4); // Xanh ngọc
    }
  }
}

/// Trạng thái của kế hoạch
enum GroupPlanStatus {
  voting, // Đang mở bình chọn
  finalized, // Đã chốt địa điểm
  cancelled, // Đã hủy
}

enum GroupPlanMemberRole { owner, member }

enum GroupPlanMemberStatus { invited, joined, declined, left }

class GroupPlanMember {
  final int userId;
  final String name;
  final String? email;
  final GroupPlanMemberRole role;
  final GroupPlanMemberStatus status;
  final DateTime? joinedAt;

  const GroupPlanMember({
    required this.userId,
    required this.name,
    this.email,
    this.role = GroupPlanMemberRole.member,
    this.status = GroupPlanMemberStatus.joined,
    this.joinedAt,
  });

  factory GroupPlanMember.fromJson(Map<String, dynamic> json) {
    final role = (json['role'] ?? 'member').toString();
    final status = (json['status'] ?? 'joined').toString();
    final joinedAt = json['joined_at'] ?? json['joinedAt'];
    final user = json['user'];
    final rawUserId = json['user_id'] ?? json['userId'] ?? json['id'] ?? 0;

    return GroupPlanMember(
      userId: rawUserId is num
          ? rawUserId.toInt()
          : int.tryParse(rawUserId.toString()) ?? 0,
      name: (json['name'] ?? (user is Map ? user['name'] : null) ?? '')
          .toString(),
      email:
          (json['email'] ?? (user is Map ? user['email'] : null))?.toString(),
      role: GroupPlanMemberRole.values.firstWhere(
        (value) => value.name == role,
        orElse: () => GroupPlanMemberRole.member,
      ),
      status: GroupPlanMemberStatus.values.firstWhere(
        (value) => value.name == status,
        orElse: () => GroupPlanMemberStatus.joined,
      ),
      joinedAt:
          joinedAt == null ? null : DateTime.tryParse(joinedAt.toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        if (email != null) 'email': email,
        'role': role.name,
        'status': status.name,
        if (joinedAt != null) 'joined_at': joinedAt!.toIso8601String(),
      };
}

/// Phương án ứng cử để vote
class PlanVoteOption {
  final String id;
  final String title;
  final String address;
  final String? imageUrl;
  final String? note;
  final String? estimatedPrice;
  final List<String> voters; // Tên những người đã vote

  PlanVoteOption({
    required this.id,
    required this.title,
    required this.address,
    this.imageUrl,
    this.note,
    this.estimatedPrice,
    List<String>? voters,
  }) : voters = voters ?? [];

  int get voteCount => voters.length;

  bool hasVoted(String userName) => voters.contains(userName);

  PlanVoteOption copyWith({
    String? id,
    String? title,
    String? address,
    String? imageUrl,
    String? note,
    String? estimatedPrice,
    List<String>? voters,
  }) {
    return PlanVoteOption(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      note: note ?? this.note,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      voters: voters ?? List.from(this.voters),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'address': address,
        'imageUrl': imageUrl,
        'note': note,
        'estimatedPrice': estimatedPrice,
        'voters': voters,
      };

  factory PlanVoteOption.fromJson(Map<String, dynamic> json) => PlanVoteOption(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        address: (json['address'] ?? '').toString(),
        imageUrl: (json['imageUrl'] ?? json['image_url'])?.toString(),
        note: (json['note'])?.toString(),
        estimatedPrice:
            (json['estimatedPrice'] ?? json['estimated_price'])?.toString(),
        voters: (json['voters'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
}

/// Model Kế hoạch nhóm có tính năng bình chọn & chốt
class GroupPlan {
  final String id;
  final String code; // Mã mời ngắn gọn (VD: TROVE-8921)
  final String title;
  final PlanCategoryType category;
  final String? description;
  final String creatorName;
  final DateTime scheduledAt;
  final String? budgetRange;
  final GroupPlanStatus status;
  final List<PlanVoteOption> options;
  final String? chosenOptionId; // ID phương án thắng cuộc
  final String? selectionMethod; // 'majority_vote' | 'spin_wheel' | 'manual'
  final DateTime createdAt;
  final List<GroupPlanMember> participants;

  GroupPlan({
    required this.id,
    required this.code,
    required this.title,
    required this.category,
    this.description,
    required this.creatorName,
    required this.scheduledAt,
    this.budgetRange,
    this.status = GroupPlanStatus.voting,
    required this.options,
    this.chosenOptionId,
    this.selectionMethod,
    DateTime? createdAt,
    List<GroupPlanMember>? participants,
  })  : createdAt = createdAt ?? DateTime.now(),
        participants = participants ?? const [];

  bool get isFinalized => status == GroupPlanStatus.finalized;
  bool get isCancelled => status == GroupPlanStatus.cancelled;

  GroupPlanMember? get owner {
    for (final member in participants) {
      if (member.role == GroupPlanMemberRole.owner) return member;
    }
    return null;
  }

  /// HTTPS Universal/App Link used when sharing a plan.
  /// The website serves the fallback page and the installed app handles the
  /// same path natively.
  String get shareLink => 'https://trove.id.vn/plan/vote?code=$code';

  int get totalVotes => options.fold(0, (sum, opt) => sum + opt.voteCount);

  PlanVoteOption? get chosenOption {
    if (chosenOptionId == null) return null;
    try {
      return options.firstWhere((opt) => opt.id == chosenOptionId);
    } catch (_) {
      return null;
    }
  }

  PlanVoteOption? get leadingOption {
    if (options.isEmpty) return null;
    PlanVoteOption leading = options.first;
    for (final opt in options) {
      if (opt.voteCount > leading.voteCount) {
        leading = opt;
      }
    }
    return leading.voteCount > 0 ? leading : null;
  }

  GroupPlan copyWith({
    String? id,
    String? code,
    String? title,
    PlanCategoryType? category,
    String? description,
    String? creatorName,
    DateTime? scheduledAt,
    String? budgetRange,
    GroupPlanStatus? status,
    List<PlanVoteOption>? options,
    String? chosenOptionId,
    String? selectionMethod,
    DateTime? createdAt,
    List<GroupPlanMember>? participants,
  }) {
    return GroupPlan(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      creatorName: creatorName ?? this.creatorName,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      budgetRange: budgetRange ?? this.budgetRange,
      status: status ?? this.status,
      options: options ?? this.options,
      chosenOptionId: chosenOptionId ?? this.chosenOptionId,
      selectionMethod: selectionMethod ?? this.selectionMethod,
      createdAt: createdAt ?? this.createdAt,
      participants: participants ?? List.from(this.participants),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'category': category.id,
        'description': description,
        'creatorName': creatorName,
        'scheduledAt': scheduledAt.toIso8601String(),
        'budgetRange': budgetRange,
        'status': status.name,
        'options': options.map((e) => e.toJson()).toList(),
        'chosenOptionId': chosenOptionId,
        'selectionMethod': selectionMethod,
        'createdAt': createdAt.toIso8601String(),
        'participants': participants.map((e) => e.toJson()).toList(),
      };

  factory GroupPlan.fromJson(Map<String, dynamic> json) {
    final catId = (json['category'] ?? json['category_key'])?.toString();
    final category = PlanCategoryType.values.firstWhere(
      (c) => c.id == catId,
      orElse: () => PlanCategoryType.friends,
    );

    final statusName = json['status']?.toString();
    final status = GroupPlanStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => GroupPlanStatus.voting,
    );
    final rawParticipants = json['participants'] ?? json['members'];

    return GroupPlan(
      id: json['id'].toString(),
      code: (json['code'] ??
              json['invite_code'] ??
              'TROVE-${DateTime.now().millisecond}')
          .toString(),
      title: (json['title'] ?? '').toString(),
      category: category,
      description: (json['description'])?.toString(),
      creatorName:
          (json['creatorName'] ?? json['creator_name'] ?? 'Bạn').toString(),
      scheduledAt: (json['scheduledAt'] ?? json['scheduled_at']) != null
          ? DateTime.parse(
              (json['scheduledAt'] ?? json['scheduled_at']).toString())
          : DateTime.now().add(const Duration(days: 2)),
      budgetRange: (json['budgetRange'] ?? json['budget_range'])?.toString(),
      status: status,
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => PlanVoteOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      chosenOptionId:
          (json['chosenOptionId'] ?? json['chosen_option_id'])?.toString(),
      selectionMethod:
          (json['selectionMethod'] ?? json['selection_method'])?.toString(),
      createdAt: (json['createdAt'] ?? json['created_at']) != null
          ? DateTime.parse((json['createdAt'] ?? json['created_at']).toString())
          : DateTime.now(),
      participants: rawParticipants is List
          ? rawParticipants
              .whereType<Map<String, dynamic>>()
              .map(GroupPlanMember.fromJson)
              .toList()
          : const [],
    );
  }
}

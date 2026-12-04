import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/group_plan.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_bloc.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_event.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_state.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import 'widgets/decision_spin_dialog.dart';

class GroupPlanDetailScreen extends StatefulWidget {
  final String planId;

  const GroupPlanDetailScreen({super.key, required this.planId});

  @override
  State<GroupPlanDetailScreen> createState() => _GroupPlanDetailScreenState();
}

class _GroupPlanDetailScreenState extends State<GroupPlanDetailScreen> {
  String _currentUserName = 'Bạn';

  @override
  void initState() {
    super.initState();
    context.read<GroupPlanBloc>().add(LoadGroupPlanDetail(widget.planId));
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    context.success('Đã sao chép $label!');
  }

  void _share(GroupPlan plan) {
    final message = '''
🎉 Kế hoạch: "${plan.title}"
👉 Vào vote địa điểm cùng mình tại Trove nhé!
Mã phòng: ${plan.code}
Link vote: ${plan.shareLink}
''';
    Share.share(message,
        subject: 'Tham gia bình chọn địa điểm đi chơi cùng Trove');
  }

  void _showAddOptionDialog(BuildContext context, GroupPlan plan) {
    final titleCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Đề Xuất Quán Mới',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Tên quán / Địa điểm *',
                hintText: 'VD: Lẩu Nướng Gogi House',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: InputDecoration(
                labelText: 'Địa chỉ / Khu vực',
                hintText: 'VD: Quận 1, TP.HCM',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    decoration: InputDecoration(
                      labelText: 'Giá ước tính',
                      hintText: 'VD: 300k / người',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      labelText: 'Lý do nên đi',
                      hintText: 'VD: Đồ uống ngon, có nhạc live',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) {
                    context.error('Vui lòng nhập tên địa điểm');
                    return;
                  }
                  context.read<GroupPlanBloc>().add(
                        AddCandidateOptionSubmitted(
                          planId: plan.id,
                          title: title,
                          address: addressCtrl.text.trim(),
                          note: noteCtrl.text.trim().isNotEmpty
                              ? noteCtrl.text.trim()
                              : null,
                          estimatedPrice: priceCtrl.text.trim().isNotEmpty
                              ? priceCtrl.text.trim()
                              : null,
                        ),
                      );
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: textColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Gửi đề xuất',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _finalizeByHighestVote(GroupPlan plan) {
    final leading = plan.leadingOption;
    if (leading == null) {
      context.error('Chưa có phương án nào nhận được lượt vote!');
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận chốt địa điểm',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
            'Hệ thống sẽ chốt quán "${leading.title}" với số phiếu cao nhất (${leading.voteCount} phiếu).'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<GroupPlanBloc>().add(
                    FinalizePlanSubmitted(
                      planId: plan.id,
                      chosenOptionId: leading.id,
                      selectionMethod: 'majority_vote',
                    ),
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: textColor,
            ),
            child: const Text('Chốt ngay'),
          ),
        ],
      ),
    );
  }

  void _openDecisionSpin(GroupPlan plan) {
    showDialog(
      context: context,
      builder: (ctx) => DecisionSpinDialog(
        plan: plan,
        onWinnerSelected: (chosenOption) {
          context.read<GroupPlanBloc>().add(
                FinalizePlanSubmitted(
                  planId: plan.id,
                  chosenOptionId: chosenOption.id,
                  selectionMethod: 'spin_wheel',
                ),
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupPlanBloc, GroupPlanState>(
      listener: (context, state) {
        if (state is GroupPlanError) {
          context.error(state.message);
        } else if (state is GroupPlanDetailLoaded &&
            state.actionMessage != null) {
          context.success(state.actionMessage!);
        }
      },
      builder: (context, state) {
        if (state is GroupPlanLoading || state is GroupPlanInitial) {
          return const Scaffold(
            backgroundColor: backgroundPrimary,
            body: Center(child: CircularProgressIndicator(color: primaryColor)),
          );
        }

        if (state is! GroupPlanDetailLoaded) {
          return Scaffold(
            backgroundColor: backgroundPrimary,
            appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Không tìm thấy thông tin kế hoạch',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            ),
          );
        }

        final plan = state.plan;

        return Scaffold(
          backgroundColor: backgroundPrimary,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            title: Text(
              plan.category.label,
              style: const TextStyle(
                  color: textColor, fontWeight: FontWeight.w800, fontSize: 17),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: primaryColor),
                tooltip: 'Chia sẻ link phòng',
                onPressed: () => _share(plan),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  _buildHeaderCard(plan),

                  const SizedBox(height: 16),

                  // Mã phòng & Link bar
                  _buildInviteBar(plan),

                  const SizedBox(height: 20),

                  _buildParticipantsCard(plan),

                  const SizedBox(height: 20),

                  // Banner khi đã chốt địa điểm
                  if (plan.isFinalized) ...[
                    _buildFinalizedBanner(plan),
                    const SizedBox(height: 20),
                  ],

                  // Danh sách địa điểm ứng cử để vote
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Bình chọn địa điểm',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${plan.totalVotes} lượt vote',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            plan.isFinalized
                                ? 'Bình chọn đã đóng - Đã chốt địa điểm'
                                : 'Chạm nút "Vote" để bình chọn quán bạn thích',
                            style: const TextStyle(
                                fontSize: 12, color: textSecondary),
                          ),
                        ],
                      ),
                      if (!plan.isFinalized)
                        TextButton.icon(
                          onPressed: () => _showAddOptionDialog(context, plan),
                          icon: const Icon(Icons.add_circle,
                              size: 16, color: primaryColor),
                          label: const Text(
                            'Đề xuất',
                            style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Danh sách Option cards
                  ...plan.options.map((opt) => _buildOptionCard(plan, opt)),

                  const SizedBox(height: 24),

                  // Khu vực chốt kết quả dành cho Trưởng nhóm / Hệ thống
                  if (!plan.isFinalized) ...[
                    _buildDecisionSection(plan),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(GroupPlan plan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: plan.category.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FaIcon(plan.category.icon,
                    color: plan.category.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tạo bởi: ${plan.creatorName}',
                      style:
                          const TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: plan.isFinalized
                      ? Colors.green.withOpacity(0.12)
                      : primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      plan.isFinalized ? Icons.check_circle : Icons.how_to_vote,
                      size: 13,
                      color: plan.isFinalized ? Colors.green : primaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      plan.isFinalized ? 'Đã chốt' : 'Đang vote',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: plan.isFinalized ? Colors.green : primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: borderPrimary),
          const SizedBox(height: 14),

          // Thời gian & Ngân sách
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.event, size: 16, color: primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        DateFormat('HH:mm - dd/MM/yyyy')
                            .format(plan.scheduledAt),
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
              if (plan.budgetRange != null) ...[
                const SizedBox(width: 10),
                Row(
                  children: [
                    const Icon(Icons.wallet, size: 16, color: textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      plan.budgetRange!,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textSecondary),
                    ),
                  ],
                ),
              ],
            ],
          ),

          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: backgroundPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '💬 "${plan.description}"',
                style: const TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                    fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInviteBar(GroupPlan plan) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.key, color: primaryColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mã phòng tham gia vote',
                  style: TextStyle(
                      fontSize: 11,
                      color: textSecondary,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  plan.code,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      letterSpacing: 0.8),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => _copy(plan.code, 'mã phòng'),
            icon: const Icon(Icons.copy, size: 16, color: primaryColor),
            label: const Text('Copy mã',
                style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: primaryColor, size: 20),
            tooltip: 'Gửi link cho bạn',
            onPressed: () => _share(plan),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsCard(GroupPlan plan) {
    final participants = plan.participants;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_outlined, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                'Người tham gia (${participants.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (participants.isEmpty)
            const Text(
              'Chưa có dữ liệu thành viên. Hãy chia sẻ mã phòng để mời mọi người.',
              style: TextStyle(fontSize: 12, color: textSecondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: participants.map((member) {
                final isOwner = member.role == GroupPlanMemberRole.owner;
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: primaryColor.withOpacity(0.12),
                    child: Icon(
                      isOwner ? Icons.star : Icons.person,
                      size: 14,
                      color: primaryColor,
                    ),
                  ),
                  label: Text(
                    isOwner ? '${member.name} (Chủ)' : member.name,
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildFinalizedBanner(GroupPlan plan) {
    final chosen = plan.chosenOption;
    if (chosen == null) return const SizedBox.shrink();

    final isSpin = plan.selectionMethod == 'spin_wheel';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.2),
            Colors.amber.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('👑', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ĐỊA ĐIỂM ĐÃ ĐƯỢC CHỐT!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      isSpin
                          ? 'Quyết định bởi: Vòng quay may mắn 🎯'
                          : 'Quyết định bởi: Số phiếu vote cao nhất ⭐',
                      style:
                          const TextStyle(fontSize: 11, color: textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            chosen.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          if (chosen.address.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    chosen.address,
                    style: const TextStyle(fontSize: 13, color: textSecondary),
                  ),
                ),
              ],
            ),
          ],
          if (chosen.note != null && chosen.note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '💡 "${chosen.note}"',
              style: const TextStyle(
                  fontSize: 12,
                  color: textTertiary,
                  fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionCard(GroupPlan plan, PlanVoteOption opt) {
    final hasVoted = opt.hasVoted(_currentUserName);
    final totalVotes = plan.totalVotes;
    final votePercentage = totalVotes > 0 ? (opt.voteCount / totalVotes) : 0.0;
    final isLeading = plan.leadingOption?.id == opt.id && opt.voteCount > 0;
    final isChosen = plan.chosenOptionId == opt.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isChosen
              ? primaryColor
              : isLeading
                  ? primaryColor.withOpacity(0.4)
                  : borderPrimary,
          width: isChosen ? 2 : 1,
        ),
        boxShadow: isChosen
            ? [
                BoxShadow(
                  color: primaryColor.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon or badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isChosen
                      ? primaryColor
                      : isLeading
                          ? primaryColor.withOpacity(0.15)
                          : backgroundPrimary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    isChosen
                        ? Icons.check
                        : isLeading
                            ? Icons.star
                            : Icons.place_outlined,
                    color: isChosen ? Colors.white : primaryColor,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            opt.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (isLeading && !plan.isFinalized)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '👑 Dẫn đầu',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFD48806),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (opt.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        opt.address,
                        style:
                            const TextStyle(fontSize: 12, color: textSecondary),
                      ),
                    ],
                    if (opt.estimatedPrice != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '💰 ${opt.estimatedPrice}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: textSecondary,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Thanh phần trăm vote
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: votePercentage,
                    minHeight: 8,
                    backgroundColor: backgroundPrimary,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isChosen || isLeading ? primaryColor : textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(votePercentage * 100).toStringAsFixed(0)}% (${opt.voteCount} phiếu)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),

          // Danh sách người đã vote
          if (opt.voters.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: opt.voters
                  .map(
                    (name) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: name == _currentUserName
                            ? primaryColor.withOpacity(0.2)
                            : backgroundPrimary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: name == _currentUserName
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],

          const SizedBox(height: 12),

          // Nút Vote
          if (!plan.isFinalized)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<GroupPlanBloc>().add(
                        VoteOptionToggled(
                          planId: plan.id,
                          optionId: opt.id,
                          voterName: _currentUserName,
                        ),
                      );
                },
                icon: Icon(
                  hasVoted ? Icons.check_circle : Icons.how_to_vote_outlined,
                  size: 18,
                ),
                label: Text(
                  hasVoted ? 'Đã bình chọn (Bấm để hủy)' : 'Bình chọn quán này',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasVoted ? Colors.green : backgroundPrimary,
                  foregroundColor: hasVoted ? Colors.white : textColor,
                  elevation: 0,
                  side: BorderSide(
                      color: hasVoted ? Colors.green : borderPrimary),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDecisionSection(GroupPlan plan) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, color: primaryColor, size: 20),
              SizedBox(width: 8),
              Text(
                'Hệ thống tiến hành chọn địa điểm',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Sau khi mọi người đã vote xong, bạn có thể chọn chốt theo số phiếu cao nhất hoặc dùng vòng quay ngẫu nhiên!',
            style: TextStyle(fontSize: 12, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Nút 1: Chốt theo số vote cao nhất
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _finalizeByHighestVote(plan),
                  icon: const Icon(Icons.star, size: 16),
                  label: const Text(
                    'Chốt theo vote',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: textColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Nút 2: Vòng quay quyết định
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openDecisionSpin(plan),
                  icon: const FaIcon(FontAwesomeIcons.arrowsRotate, size: 14),
                  label: const Text(
                    'Vòng quay 🎯',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: const BorderSide(color: primaryColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

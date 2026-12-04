import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_bloc.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_event.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_state.dart';
import 'package:trove/presentation/screen/plan/group_plan/group_plan_detail_screen.dart';

/// Preview a shared plan link before changing the current user's membership.
class GroupPlanJoinScreen extends StatefulWidget {
  final String code;

  const GroupPlanJoinScreen({super.key, required this.code});

  @override
  State<GroupPlanJoinScreen> createState() => _GroupPlanJoinScreenState();
}

class _GroupPlanJoinScreenState extends State<GroupPlanJoinScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.code.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context
              .read<GroupPlanBloc>()
              .add(PreviewPlanByCodeSubmitted(widget.code));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.code.trim().isEmpty) {
      return _errorScaffold('Link tham gia không có mã phòng hợp lệ.');
    }

    return BlocBuilder<GroupPlanBloc, GroupPlanState>(
      builder: (context, state) {
        if (state is GroupPlanPreviewLoaded) {
          return _previewScaffold(context, state.plan);
        }

        if (state is GroupPlanDetailLoaded) {
          return GroupPlanDetailScreen(planId: state.plan.id);
        }

        if (state is GroupPlanError) {
          return _errorScaffold(state.message);
        }

        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Đang tải thông tin kế hoạch...'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _previewScaffold(BuildContext context, dynamic plan) {
    final date = '${plan.scheduledAt.day.toString().padLeft(2, '0')}/'
        '${plan.scheduledAt.month.toString().padLeft(2, '0')}/'
        '${plan.scheduledAt.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Tham gia kế hoạch')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.group_outlined, size: 64, color: primaryColor),
          const SizedBox(height: 20),
          Text(
            plan.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _infoRow(Icons.person_outline, 'Người tạo', plan.creatorName),
                  _infoRow(Icons.calendar_today_outlined, 'Ngày diễn ra', date),
                  _infoRow(Icons.people_outline, 'Thành viên',
                      '${plan.participants.length} người'),
                  _infoRow(Icons.tag, 'Mã kế hoạch', plan.code),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Bạn có muốn tham gia kế hoạch này không?',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context
                .read<GroupPlanBloc>()
                .add(JoinPlanByCodeSubmitted(widget.code)),
            icon: const Icon(Icons.group_add_outlined),
            label: const Text('Tham gia kế hoạch'),
          ),
          TextButton(
            onPressed: () => context.go('/date/plan'),
            child: const Text('Để sau'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Text('$label: '),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _errorScaffold(String message) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tham gia kế hoạch')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.link_off, size: 56, color: primaryColor),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/date/plan'),
                child: const Text('Mở danh sách kế hoạch'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/group_plan.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_bloc.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_event.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_state.dart';
import 'package:trove/presentation/bloc/plan/plan_bloc.dart';
import 'package:trove/presentation/bloc/plan/plan_event.dart';
import 'package:trove/presentation/bloc/plan/plan_state.dart';
import 'package:trove/presentation/screen/account/widgets/require_login_widget.dart';
import 'package:trove/presentation/screen/plan/group_plan/widgets/join_plan_dialog.dart';
import 'package:trove/presentation/screen/plan/group_plan/widgets/share_plan_dialog.dart';
import 'package:trove/presentation/screen/plan/widgets/plan_card.dart';
import 'package:trove/presentation/screen/plan/widgets/plan_skeleton.dart';
import 'package:trove/presentation/widgets/auth_builder.dart';
import 'package:trove/presentation/widgets/notification/nav_bar_visibility_notification.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthBuilder(
      authenticated: (context, user) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                blocFactory.createPlanBloc()..add(const GetPlans()),
          ),
          BlocProvider(
            create: (context) => GroupPlanBloc()..add(const LoadGroupPlans()),
          ),
        ],
        child: const _PlanScreenContent(),
      ),
      unauthenticated: (context) => RequireLoginWidget(),
      loading: (context) => const SizedBox.shrink(),
      error: (context, error) => const SizedBox.shrink(),
    );
  }
}

class _PlanScreenContent extends StatefulWidget {
  const _PlanScreenContent();

  @override
  State<_PlanScreenContent> createState() => _PlanScreenContentState();
}

class _PlanScreenContentState extends State<_PlanScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  PlanCategoryType? _filterCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NavBarVisibilityNotification(true).dispatch(context);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    NavBarVisibilityNotification(true).dispatch(context);
    super.dispose();
  }

  void _showJoinPlanDialog() {
    showDialog(
      context: context,
      builder: (ctx) => JoinPlanDialog(
        onCodeEntered: (code) {
          // Tìm plan theo mã
          context.read<GroupPlanBloc>().add(JoinPlanByCodeSubmitted(code));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GroupPlanBloc, GroupPlanState>(
      listener: (context, state) {
        if (state is GroupPlanDetailLoaded) {
          // Điều hướng vào màn hình phòng vote khi tìm thấy mã
          context.push('/date/plan/group/${state.plan.id}').then((_) {
            context.read<GroupPlanBloc>().add(const LoadGroupPlans());
          });
        } else if (state is GroupPlanError) {
          context.error(state.message);
        } else if (state is GroupPlanListLoaded && state.actionMessage != null) {
          context.success(state.actionMessage!);
        }
      },
      child: Scaffold(
        backgroundColor: backgroundPrimary,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            if (_tabController.index == 0) {
              context.push('/date/plan/group/create').then((_) {
                context.read<GroupPlanBloc>().add(const LoadGroupPlans());
              });
            } else {
              context.push(AppRoutes.planCreate).then((_) {
                context.read<PlanBloc>().add(const GetPlans(isRefresh: true));
              });
            }
          },
          backgroundColor: primaryColor,
          foregroundColor: textColor,
          label: Text(
            _tabController.index == 0 ? 'Tạo kế hoạch mới' : 'Tạo lịch trình',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          icon: const Icon(Icons.add, color: textColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildTabBar(),
              const SizedBox(height: 10),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildGroupPlansTab(),
                    _buildPersonalPlansTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Lên Kế Hoạch Đi Chơi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
          IconButton(onPressed: () => context.push(AppRoutes.smartAIPlanner), icon: const Icon(Icons.auto_awesome), tooltip: 'AI Planner'),
          // Nút Nhập mã phòng nhanh
          InkWell(
            onTap: _showJoinPlanDialog,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.vpn_key_outlined, size: 14, color: primaryColor),
                  SizedBox(width: 4),
                  Text(
                    'Nhập mã vote',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderPrimary),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: textColor,
        unselectedLabelColor: textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.how_to_vote_outlined, size: 16),
                SizedBox(width: 6),
                Text('Kế hoạch nhóm & Vote'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_month_outlined, size: 16),
                SizedBox(width: 6),
                Text('Lịch trình cá nhân'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== TAB 1: KẾ HOẠCH NHÓM & BÌNH CHỌN (MOCK DATA & COLLABORATIVE) ==========
  Widget _buildGroupPlansTab() {
    return BlocBuilder<GroupPlanBloc, GroupPlanState>(
      builder: (context, state) {
        if (state is GroupPlanLoading) {
          return const Center(child: CircularProgressIndicator(color: primaryColor));
        }

        List<GroupPlan> plans = [];
        if (state is GroupPlanListLoaded) {
          plans = state.plans;
        }

        // Áp dụng filter category nếu có
        final filteredPlans = _filterCategory == null
            ? plans
            : plans.where((p) => p.category == _filterCategory).toList();

        return RefreshIndicator(
          onRefresh: () async {
            context.read<GroupPlanBloc>().add(const LoadGroupPlans());
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              // Thanh lọc theo loại kế hoạch (Họp lớp, Hẹn hò, Nhóm bạn...)
              _buildCategoryFilterBar(),
              const SizedBox(height: 14),

              if (filteredPlans.isEmpty)
                _buildEmptyGroupPlansView()
              else
                ...filteredPlans.map((plan) => _buildGroupPlanCard(plan)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Tất cả chip
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: _filterCategory == null,
            onSelected: (_) => setState(() => _filterCategory = null),
            selectedColor: primaryColor,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: _filterCategory == null ? textColor : textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            side: BorderSide(
              color: _filterCategory == null ? primaryColor : borderPrimary,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          const SizedBox(width: 8),

          // Các loại cụ thể
          ...PlanCategoryType.values.map((cat) {
            final isSelected = _filterCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: FaIcon(cat.icon, size: 12, color: isSelected ? Colors.white : cat.color),
                label: Text(cat.label),
                selected: isSelected,
                onSelected: (_) => setState(() => _filterCategory = cat),
                selectedColor: cat.color,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: isSelected ? cat.color : borderPrimary,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGroupPlanCard(GroupPlan plan) {
    final cat = plan.category;
    final totalVotes = plan.totalVotes;
    final isFinalized = plan.isFinalized;
    final chosen = plan.chosenOption;
    final leading = plan.leadingOption;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFinalized ? Colors.green.withOpacity(0.4) : borderPrimary,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {
            context.push('/date/plan/group/${plan.id}').then((_) {
              context.read<GroupPlanBloc>().add(const LoadGroupPlans());
            });
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cat.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(cat.icon, color: cat.color, size: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tạo bởi: ${plan.creatorName}',
                            style: const TextStyle(fontSize: 11, color: textSecondary),
                          ),
                        ],
                      ),
                    ),
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isFinalized ? Colors.green.withOpacity(0.12) : primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isFinalized ? Icons.check_circle : Icons.how_to_vote,
                            size: 12,
                            color: isFinalized ? Colors.green : primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFinalized ? 'Đã chốt' : 'Đang vote',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isFinalized ? Colors.green : primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: borderPrimary),
                const SizedBox(height: 12),

                // Date & Options count
                Row(
                  children: [
                    const Icon(Icons.event, size: 14, color: textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('HH:mm - dd/MM/yyyy').format(plan.scheduledAt),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: backgroundPrimary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${plan.options.length} địa điểm • $totalVotes phiếu',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Highlights / Leading place
                if (isFinalized && chosen != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Text('👑', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Địa điểm đã chốt:',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.green),
                              ),
                              Text(
                                chosen.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (leading != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFFD48806)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Đang dẫn đầu: ${leading.title} (${leading.voteCount} phiếu)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // Action buttons row
                Row(
                  children: [
                    // Copy / Share
                    IconButton(
                      icon: const Icon(Icons.share_outlined, size: 18, color: textSecondary),
                      tooltip: 'Chia sẻ mã phòng',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => SharePlanDialog(plan: plan),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: textSecondary),
                      tooltip: 'Xóa kế hoạch',
                      onPressed: () => _confirmDeleteGroupPlan(plan),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.push('/date/plan/group/${plan.id}').then((_) {
                          context.read<GroupPlanBloc>().add(const LoadGroupPlans());
                        });
                      },
                      icon: Icon(
                        isFinalized ? Icons.remove_red_eye_outlined : Icons.how_to_vote,
                        size: 15,
                      ),
                      label: Text(
                        isFinalized ? 'Xem kết quả' : 'Vào bình chọn',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: textColor,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeleteGroupPlan(GroupPlan plan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa kế hoạch', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('Bạn chắc chắn muốn xóa kế hoạch "${plan.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<GroupPlanBloc>().add(DeleteGroupPlanSubmitted(plan.id));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyGroupPlansView() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.groups_outlined, size: 40, color: primaryColor),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chưa có kế hoạch nhóm nào',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tạo kế hoạch họp lớp, hẹn hò hoặc tụ tập bạn bè, chia sẻ link để cùng nhau vote địa điểm!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              context.push('/date/plan/group/create').then((_) {
                context.read<GroupPlanBloc>().add(const LoadGroupPlans());
              });
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tạo kế hoạch đầu tiên', style: TextStyle(fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: textColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  // ========== TAB 2: LỊCH TRÌNH CÁ NHÂN (TỪ BACKEND CŨ NẾU CÓ) ==========
  Widget _buildPersonalPlansTab() {
    return BlocBuilder<PlanBloc, PlanState>(
      builder: (context, state) {
        if (state is PlanLoading) {
          return const PlanListSkeleton();
        }

        if (state is PlanError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 48, color: textSecondary),
                  const SizedBox(height: 12),
                  const Text(
                    'Kế hoạch tự động',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tính năng sinh lịch trình theo nhóm hoạt động. Hãy thử tính năng Kế hoạch nhóm & Vote ở tab bên cạnh!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.push(AppRoutes.planCreate),
                    style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: textColor),
                    child: const Text('Tạo lịch trình mới'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is PlanLoaded) {
          if (state.plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 48, color: textSecondary),
                  const SizedBox(height: 12),
                  const Text('Chưa có lịch trình nào', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: () => context.push(AppRoutes.planCreate),
                    style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: textColor),
                    child: const Text('Tạo lịch trình'),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: state.plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final plan = state.plans[index];
              return PlanCard(plan: plan);
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

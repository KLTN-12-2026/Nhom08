import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:trove/presentation/bloc/plan/create_plan/create_plan_bloc.dart';
import 'package:trove/presentation/bloc/plan/plan_bloc.dart';
import 'package:trove/presentation/bloc/plan/plan_event.dart';
import 'package:trove/presentation/widgets/tags/yellow_tag.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';
import 'package:trove/presentation/widgets/button/primary_button.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import 'package:trove/presentation/screen/plan/widgets/plan_preview_dialog.dart';
import 'package:trove/presentation/screen/plan/widgets/activity_skeleton.dart';
import 'package:trove/presentation/widgets/auth_builder.dart';

class CreatePlanScreen extends StatelessWidget {
  const CreatePlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreatePlanBloc()
        ..add(const SetDefaultLocation())
        ..add(const LoadActivityGroups()),
      child: const _CreatePlanView(),
    );
  }
}

class _CreatePlanView extends StatelessWidget {
  const _CreatePlanView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreatePlanBloc, CreatePlanState>(
      listenWhen: (previous, current) {
        // Listen when createdPlan changes from null to non-null
        if (previous is CreatePlanLoaded && current is CreatePlanLoaded) {
          return previous.createdPlan == null && current.createdPlan != null;
        }
        return current is CreatePlanError || current is PlanSaved;
      },
      listener: (context, state) {
        if (state is CreatePlanError) {
          context.error(state.message);
        } else if (state is CreatePlanLoaded && state.createdPlan != null) {
          _showPlanPreview(context, state.createdPlan!);
        } else if (state is PlanSaved) {
          context.success(state.message);
          // Refresh the plans list
          context.read<PlanBloc>().add(const GetPlans(isRefresh: true));
          context.go('/date/plan');
        }
      },
      child: Scaffold(
        backgroundColor: backgroundPrimary,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _BudgetSection(),
                      const SizedBox(height: 18),
                      _DistanceSection(),
                      const SizedBox(height: 18),
                      _ActivitiesSection(),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              _CreateButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 20, 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: textColor),
            onPressed: () => context.pop(),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Tạo kế hoạch',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPlanPreview(BuildContext context, plan) async {
    final goContext = context; // Save outer context

    final result = await showDialog<dynamic>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PlanPreviewDialog(
          plan: plan,
          onRegenerate: () {
            goContext.read<CreatePlanBloc>().add(const CreatePlan());
          },
        );
      },
    );

    if (result is List && context.mounted) {
      context.read<CreatePlanBloc>().add(SavePlan(
        planId: plan.id,
        selectedPlaces: result,
      ));
    } else if (context.mounted) {
      // User clicked "Đóng" or "Tạo lại" - clear the created plan
      context.read<CreatePlanBloc>().add(const ClearCreatedPlan());
    }
  }
}

class _BudgetSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePlanBloc, CreatePlanState>(
      buildWhen: (previous, current) {
        if (previous is CreatePlanLoaded && current is CreatePlanLoaded) {
          return previous.selectedBudget != current.selectedBudget;
        }
        return true;
      },
      builder: (context, state) {
        final selectedBudget =
            state is CreatePlanLoaded ? state.selectedBudget : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                FaIcon(FontAwesomeIcons.wallet, size: 18, color: Colors.black),
                SizedBox(width: 8),
                Text(
                  'Túi tiền',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PriceWidget(
              selectedPrice: selectedBudget,
              onPriceSelected: (priceRange) {
                context.read<CreatePlanBloc>().add(SelectBudget(priceRange));
              },
            ),
          ],
        );
      },
    );
  }
}

class _DistanceSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePlanBloc, CreatePlanState>(
      buildWhen: (previous, current) {
        if (previous is CreatePlanLoaded && current is CreatePlanLoaded) {
          return previous.distance != current.distance ||
              previous.useDistanceFilter != current.useDistanceFilter;
        }
        return true;
      },
      builder: (context, state) {
        final distance = state is CreatePlanLoaded ? state.distance : 5.0;
        final useFilter =
            state is CreatePlanLoaded ? state.useDistanceFilter : false;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.locationArrow,
                    size: 18, color: Colors.black),
                const SizedBox(width: 8),
                const Text(
                  'Khoảng cách',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const Spacer(),
                Checkbox(
                  value: useFilter,
                  onChanged: (value) {
                    context.read<CreatePlanBloc>().add(
                          ToggleDistanceFilter(value ?? false),
                        );
                  },
                  activeColor: const Color(0xFFFFBF1C),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: useFilter ? 1.0 : 0.5,
              child: Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: const Color(0xFFFFBF1C),
                        inactiveTrackColor: Colors.grey.shade300,
                        thumbColor: Colors.grey.shade700,
                        overlayColor:
                            const Color(0xFFFFBF1C).withValues(alpha: 0.2),
                        trackHeight: 4,
                        disabledActiveTrackColor: Colors.grey.shade400,
                        disabledThumbColor: Colors.grey.shade500,
                      ),
                      child: Slider(
                        value: distance,
                        min: 1,
                        max: 20,
                        divisions: 19,
                        onChanged: useFilter
                            ? (value) {
                                context.read<CreatePlanBloc>().add(
                                      UpdateDistance(value),
                                    );
                              }
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${distance.toStringAsFixed(0)} km',
                    style: TextStyle(
                      fontSize: 13,
                      color: useFilter ? Colors.black : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActivitiesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePlanBloc, CreatePlanState>(
      buildWhen: (previous, current) {
        if (previous is CreatePlanLoaded && current is CreatePlanLoaded) {
          return previous.activityGroups != current.activityGroups ||
              previous.selectedActivityGroupIds !=
                  current.selectedActivityGroupIds ||
              previous.activitiesLoading != current.activitiesLoading ||
              previous.activitiesError != current.activitiesError;
        }
        return true;
      },
      builder: (context, state) {
        if (state is! CreatePlanLoaded) {
          return const ActivitySkeleton();
        }

        if (state.activitiesLoading) {
          return const ActivitySkeleton();
        }

        if (state.activitiesError != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  FaIcon(FontAwesomeIcons.heart, size: 18, color: Colors.black),
                  SizedBox(width: 8),
                  Text(
                    'Hoạt động',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.activitiesError!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        context
                            .read<CreatePlanBloc>()
                            .add(const LoadActivityGroups());
                      },
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final availableGroups =
            state.activityGroups.where((group) => group.id != null).toList();

        if (availableGroups.isEmpty) {
          return const Text('Chưa có nhóm hoạt động nào.');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                FaIcon(FontAwesomeIcons.heart, size: 18, color: Colors.black),
                SizedBox(width: 8),
                Text(
                  'Hoạt động',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableGroups.map((group) {
                final isSelected =
                    state.selectedActivityGroupIds.contains(group.id);
                return YellowSelectedTag(
                  text: group.displayName,
                  isSelected: isSelected,
                  onTap: () {
                    context.read<CreatePlanBloc>().add(
                          ToggleActivityGroup(group.id!),
                        );
                  },
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class _CreateButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePlanBloc, CreatePlanState>(
      buildWhen: (previous, current) {
        if (previous is CreatePlanLoaded && current is CreatePlanLoaded) {
          return previous.creatingPlan != current.creatingPlan ||
              previous.selectedBudget != current.selectedBudget;
        }
        return true;
      },
      builder: (context, state) {
        final creatingPlan =
            state is CreatePlanLoaded ? state.creatingPlan : false;
        final selectedBudget =
            state is CreatePlanLoaded ? state.selectedBudget : null;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: creatingPlan
                    ? null
                    : () async {
                        if (selectedBudget == null) {
                          context.warning('Vui lòng chọn mức túi tiền trước khi tạo kế hoạch');
                          return;
                        }
                        final isLoggedIn = await context.requireLogin(
                          actionName: 'tạo kế hoạch',
                        );
                        if (!isLoggedIn) return;

                        if (context.mounted) {
                          context
                              .read<CreatePlanBloc>()
                              .add(const CreatePlan());
                        }
                      },
                child: creatingPlan
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Tạo kế hoạch',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

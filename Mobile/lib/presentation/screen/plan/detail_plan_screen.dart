import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/config/themes/app_colors.dart' as AppColors;
import 'package:trove/models/place.dart';
import 'package:trove/presentation/bloc/plan/plan_detail_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/screen/plan/widgets/detail_plan_skeleton.dart';
import 'package:trove/presentation/widgets/card/place_card.dart';

class DetailPlanScreen extends StatelessWidget {
  final int planId;

  const DetailPlanScreen({super.key, required this.planId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          blocFactory.createPlanDetailBloc()..add(PlanDetailStarted(planId)),
      child: const _DetailPlanView(),
    );
  }
}

class _DetailPlanView extends StatelessWidget {
  const _DetailPlanView();

  Future<void> _showSchedulePicker(
    BuildContext context,
    PlanDetailLoaded state,
  ) async {
    final now = DateTime.now();
    final initialDate = state.localScheduledDate ?? now;

    // Show date picker
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(now) ? initialDate : now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.black,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    // Show time picker
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.black,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime == null) return;

    // Combine date and time
    final scheduledDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    // Cập nhật lịch qua Bloc (bao gồm lưu Hive)
    // ignore: use_build_context_synchronously
    context
        .read<PlanDetailBloc>()
        .add(PlanDetailScheduleUpdated(scheduledDateTime));

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const FaIcon(FontAwesomeIcons.calendarCheck,
                color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
                'Đã lên lịch: ${DateFormat('dd/MM/yyyy HH:mm').format(scheduledDateTime)}'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlanDetailBloc, PlanDetailState>(
      builder: (context, state) {
        if (state is PlanDetailLoading || state is PlanDetailInitial) {
          return const DetailPlanSkeleton();
        }

        if (state is PlanDetailError) {
          return Scaffold(
            backgroundColor: backgroundPrimary,
            appBar: AppBar(
              centerTitle: true,
              title: const Text(
                'Chi tiết kế hoạch',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  const Text('Có lỗi xảy ra',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(state.message,
                      style: const TextStyle(color: textSecondary)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: textColor),
                    onPressed: () => context
                        .read<PlanDetailBloc>()
                        .add(const PlanDetailRefreshed()),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is! PlanDetailLoaded) {
          return const DetailPlanSkeleton();
        }

        final plan = state.plan;
        final localScheduledDate = state.localScheduledDate;

        return Scaffold(
          backgroundColor: backgroundPrimary,
          appBar: AppBar(
            centerTitle: true,
            title: const Text('Chi tiết kế hoạch',
                style:
                    TextStyle(color: textColor, fontWeight: FontWeight.w600)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  plan.title,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: textColor),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showSchedulePicker(context, state),
                  child: Row(
                    children: [
                      const FaIcon(FontAwesomeIcons.calendarDay,
                          size: 12, color: primaryColor),
                      const SizedBox(width: 6),
                      Text(
                        localScheduledDate != null
                            ? 'Đã lên lịch: ${DateFormat('dd/MM/yyyy HH:mm').format(localScheduledDate)}'
                            : 'Chưa lên lịch - Nhấn để đặt lịch',
                        style: TextStyle(
                          color: localScheduledDate != null
                              ? textSecondary
                              : primaryColor,
                          fontSize: 13,
                          decoration: TextDecoration.underline,
                          decorationColor: localScheduledDate != null
                              ? textSecondary
                              : primaryColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      FaIcon(
                        FontAwesomeIcons.penToSquare,
                        size: 10,
                        color: localScheduledDate != null
                            ? textSecondary
                            : primaryColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Metrics Card
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: backgroundPrimary,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MetricItem(
                        icon: FontAwesomeIcons.wallet,
                        label: 'Ngân sách',
                        value: plan.budgetDisplay,
                        iconColor: textColor,
                        textColor: textColor,
                      ),
                      _MetricItem(
                        icon: FontAwesomeIcons.coins,
                        label: 'Ước tính',
                        value: '${plan.totalEstimated / 1000}k',
                        iconColor: textColor,
                        textColor: textColor,
                      ),
                      _MetricItem(
                        icon: FontAwesomeIcons.locationDot,
                        label: 'Địa điểm',
                        value: '${plan.placeCount}',
                        iconColor: textColor,
                        textColor: textColor,
                      ),
                      // _MetricItem(
                      //   icon: FontAwesomeIcons.chartLine,
                      //   label: 'Hiệu quả',
                      //   value: '${plan.budgetEfficiency.toStringAsFixed(0)}%',
                      //   iconColor: textColor,
                      //   textColor:
                      //       plan.isWithinBudget ? Colors.green : Colors.red,
                      // ),
                    ],
                  ),
                ),
                if (!plan.isWithinBudget) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: const [
                        FaIcon(FontAwesomeIcons.triangleExclamation,
                            size: 14, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Vượt ngân sách dự kiến',
                            style: TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Itinerary Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Hành trình của bạn',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                  ],
                ),
                const SizedBox(height: 16),

                // Places List
                if (plan.places.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Center(
                      child: Column(
                        children: [
                          FaIcon(FontAwesomeIcons.mapLocationDot,
                              size: 48, color: textSecondary),
                          SizedBox(height: 12),
                          Text('Chưa có địa điểm nào',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: textSecondary,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  )
                else
                  ...plan.places.asMap().entries.map((entry) {
                    final placeData = entry.value;

                    // Convert Map to Place model
                    final place = Place.fromMap(placeData);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PlaceCard(place: place),
                    );
                  }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricItem extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color textColor;

  const _MetricItem({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor = Colors.black,
    this.textColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FaIcon(icon, color: iconColor, size: 20),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w500, color: textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: textColor),
        ),
      ],
    );
  }
}

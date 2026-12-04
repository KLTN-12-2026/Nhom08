import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/group_plan.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_bloc.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_event.dart';
import 'package:trove/presentation/bloc/group_plan/group_plan_state.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import 'widgets/share_plan_dialog.dart';

class CreateGroupPlanScreen extends StatefulWidget {
  const CreateGroupPlanScreen({super.key});

  @override
  State<CreateGroupPlanScreen> createState() => _CreateGroupPlanScreenState();
}

class _CreateGroupPlanScreenState extends State<CreateGroupPlanScreen> {
  PlanCategoryType _selectedCategory = PlanCategoryType.friends;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _creatorController = TextEditingController(text: 'Bạn');
  final TextEditingController _descController = TextEditingController();

  DateTime _scheduledDate = DateTime.now().add(const Duration(days: 2, hours: 19));
  String _selectedBudget = '200k - 400k / người';

  final List<String> _budgetOptions = [
    'Dưới 100k / người',
    '100k - 200k / người',
    '200k - 400k / người',
    '400k - 800k / người',
    '800k+ / người',
    'Tự do chi tiêu',
  ];

  late List<PlanVoteOption> _options;

  @override
  void initState() {
    super.initState();
    _updateDefaultOptions();
  }

  void _updateDefaultOptions() {
    _titleController.text = _getDefaultTitleForCategory(_selectedCategory);
    switch (_selectedCategory) {
      case PlanCategoryType.dating:
        _options = [
          PlanVoteOption(
            id: 'opt_1',
            title: 'The Deck Saigon - Bờ Sông Thảo Điền',
            address: 'Thảo Điền, Quận 2',
            estimatedPrice: '400k - 700k',
            note: 'Bàn cạnh sông ngắm hoàng hôn cực lãng mạn',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Rooftop Chill Bar ngắm view Sài Gòn',
            address: 'Tầng 26 Bến Nghé, Quận 1',
            estimatedPrice: '250k - 450k',
            note: 'Không gian mở thoáng đãng, cocktail ngon',
            voters: [],
          ),
        ];
        break;
      case PlanCategoryType.classReunion:
        _options = [
          PlanVoteOption(
            id: 'opt_1',
            title: 'Lẩu Nướng Manwah BBQ',
            address: 'Vạn Hạnh Mall, Quận 10',
            estimatedPrice: '380k / người',
            note: 'Rộng rãi cho nhóm đông người, nhiều món buffet',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Nhà Hàng Phố Nướng Beer Garden',
            address: 'Phan Xích Long, Phú Nhuận',
            estimatedPrice: '250k - 350k / người',
            note: 'Không gian thoáng mát, dễ chuyện trò',
            voters: [],
          ),
        ];
        break;
      case PlanCategoryType.party:
        _options = [
          PlanVoteOption(
            id: 'opt_1',
            title: 'Quán Nhậu Bia Tự Do',
            address: 'Hoàng Sa, Quận 3',
            estimatedPrice: '200k - 300k / người',
            note: 'Bia thủ công, mồi ngon, âm nhạc sôi động',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Lẩu Bò Nhà Gỗ Sài Gòn',
            address: 'Lý Thái Tổ, Quận 10',
            estimatedPrice: '150k - 250k / người',
            note: 'Lẩu bò chuẩn vị Đà Lạt, ăn ấm bụng',
            voters: [],
          ),
        ];
        break;
      default:
        _options = [
          PlanVoteOption(
            id: 'opt_1',
            title: 'The Coffee House Signature',
            address: 'Nguyễn Thái Học, Quận 1',
            estimatedPrice: '60k - 100k / người',
            note: 'Cà phê trò chuyện thư giãn',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Khu Boardgame & Vui Chơi D2',
            address: 'Võ Oanh, Bình Thạnh',
            estimatedPrice: '80k - 150k / người',
            note: 'Chơi game cả nhóm bao vui',
            voters: [],
          ),
        ];
    }
  }

  String _getDefaultTitleForCategory(PlanCategoryType category) {
    switch (category) {
      case PlanCategoryType.dating:
        return 'Hẹn hò lãng mạn cuối tuần ❤️';
      case PlanCategoryType.classReunion:
        return 'Họp lớp tụ họp - Gặp nhau nhé các bạn!';
      case PlanCategoryType.friends:
        return 'Tụ tập nhóm bạn cà phê chém gió';
      case PlanCategoryType.party:
        return 'Kèo lẩu nướng & ăn mừng cuối tuần 🍻';
      case PlanCategoryType.picnic:
        return 'Dã ngoại cắm trại trốn thành phố 🌿';
      case PlanCategoryType.entertainment:
        return 'Kèo Karaoke & Boardgame xả stress 🎮';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _creatorController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _scheduledDate.isAfter(now) ? _scheduledDate : now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: primaryColor,
            onPrimary: Colors.black,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledDate),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: primaryColor,
            onPrimary: Colors.black,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (pickedTime == null || !mounted) return;

    setState(() {
      _scheduledDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _showAddOptionModal() {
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
                  'Thêm Địa Điểm Ứng Cử',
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
            const SizedBox(height: 14),
            TextField(
              controller: titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Tên quán / Địa điểm *',
                hintText: 'VD: Buffet Lẩu Haidilao Landmark',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: InputDecoration(
                labelText: 'Địa chỉ / Khu vực',
                hintText: 'VD: Bình Thạnh, TP.HCM',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      labelText: 'Lý do / Điểm nổi bật',
                      hintText: 'VD: Đồ ăn ngon, view đẹp',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                    context.error('Vui lòng nhập tên quán/địa điểm');
                    return;
                  }
                  setState(() {
                    _options.add(
                      PlanVoteOption(
                        id: 'opt_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        address: addressCtrl.text.trim(),
                        estimatedPrice: priceCtrl.text.trim().isNotEmpty
                            ? priceCtrl.text.trim()
                            : null,
                        note: noteCtrl.text.trim().isNotEmpty
                            ? noteCtrl.text.trim()
                            : null,
                        voters: ['Bạn'],
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: textColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Thêm vào danh sách vote', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitCreate() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      context.error('Vui lòng nhập tiêu đề kế hoạch');
      return;
    }
    if (_options.isEmpty) {
      context.error('Vui lòng thêm ít nhất 1 địa điểm để vote');
      return;
    }

    final creator = _creatorController.text.trim().isNotEmpty
        ? _creatorController.text.trim()
        : 'Bạn';

    context.read<GroupPlanBloc>().add(
          CreateGroupPlanSubmitted(
            title: title,
            category: _selectedCategory,
            description: _descController.text.trim().isNotEmpty
                ? _descController.text.trim()
                : null,
            creatorName: creator,
            scheduledAt: _scheduledDate,
            budgetRange: _selectedBudget,
            initialOptions: _options,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GroupPlanBloc, GroupPlanState>(
      listener: (context, state) {
        if (state is GroupPlanError) {
          context.error(state.message);
        } else if (state is GroupPlanCreatedSuccess) {
          // Hiện dialog chia sẻ link và mã phòng
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => SharePlanDialog(
              plan: state.plan,
              onGoToDetail: () {
                context.pushReplacement('/date/plan/group/${state.plan.id}');
              },
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: backgroundPrimary,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: const Text(
            'Tạo Kế Hoạch & Bình Chọn',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bước 1: Chọn Loại kế hoạch
                      _buildSectionHeader('1. Chọn loại kế hoạch', 'Chọn mục đích buổi gặp gỡ để gợi ý địa điểm chuẩn nhất'),
                      const SizedBox(height: 12),
                      _buildCategorySelector(),

                      const SizedBox(height: 24),

                      // Bước 2: Thông tin kế hoạch
                      _buildSectionHeader('2. Thông tin kế hoạch', 'Thời gian, ngân sách và mô tả ngắn'),
                      const SizedBox(height: 12),
                      _buildInfoForm(),

                      const SizedBox(height: 24),

                      // Bước 3: Danh sách địa điểm ứng cử để vote
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _buildSectionHeader(
                              '3. Địa điểm ứng cử (${_options.length})',
                              'Người khác sẽ vào vote các địa điểm này',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _showAddOptionModal,
                            icon: const Icon(Icons.add_circle, color: primaryColor, size: 18),
                            label: const Text(
                              'Thêm quán',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildOptionsList(),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              // Bottom Button
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: BlocBuilder<GroupPlanBloc, GroupPlanState>(
                  builder: (context, state) {
                    final isLoading = state is GroupPlanLoading;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : _submitCreate,
                        icon: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
                              )
                            : const Icon(Icons.send_rounded, size: 20),
                        label: Text(
                          isLoading ? 'Đang tạo kế hoạch...' : 'Tạo kế hoạch & Mở bình chọn',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: textColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: textSecondary),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.05,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: PlanCategoryType.values.length,
      itemBuilder: (context, index) {
        final cat = PlanCategoryType.values[index];
        final isSelected = _selectedCategory == cat;

        return InkWell(
          onTap: () {
            setState(() {
              _selectedCategory = cat;
              _updateDefaultOptions();
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? cat.color.withOpacity(0.12) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? cat.color : borderPrimary,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: cat.color.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(
                  cat.icon,
                  size: 24,
                  color: isSelected ? cat.color : textSecondary,
                ),
                const SizedBox(height: 8),
                Text(
                  cat.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? textColor : textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề kế hoạch
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Tên kế hoạch *',
              hintText: 'VD: Họp lớp 12A3 cuối tuần này',
              prefixIcon: const Icon(Icons.edit_note, color: primaryColor),
              filled: true,
              fillColor: backgroundPrimary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),

          // Tên người tạo
          TextField(
            controller: _creatorController,
            decoration: InputDecoration(
              labelText: 'Tên của bạn (Trưởng nhóm)',
              hintText: 'VD: Tuấn Anh',
              prefixIcon: const Icon(Icons.person_outline, color: primaryColor),
              filled: true,
              fillColor: backgroundPrimary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),

          // Chọn Thời gian
          InkWell(
            onTap: _selectDateTime,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: backgroundPrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: primaryColor, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thời gian dự kiến',
                          style: TextStyle(fontSize: 11, color: textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('EEEE, dd/MM/yyyy - HH:mm', 'vi').format(_scheduledDate),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Ngân sách dự kiến
          DropdownButtonFormField<String>(
            value: _selectedBudget,
            decoration: InputDecoration(
              labelText: 'Ngân sách dự kiến',
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined, color: primaryColor),
              filled: true,
              fillColor: backgroundPrimary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            items: _budgetOptions
                .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 14))))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedBudget = val);
            },
          ),
          const SizedBox(height: 12),

          // Ghi chú thêm
          TextField(
            controller: _descController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Ghi chú / Lời nhắn cho nhóm (không bắt buộc)',
              hintText: 'VD: Mọi người vote trước thứ 6 để mình đặt bàn sớm nhé!',
              prefixIcon: const Icon(Icons.chat_bubble_outline, color: primaryColor),
              filled: true,
              fillColor: backgroundPrimary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsList() {
    if (_options.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderPrimary),
        ),
        child: Column(
          children: [
            const Icon(Icons.add_location_alt_outlined, size: 40, color: textTertiary),
            const SizedBox(height: 8),
            const Text(
              'Chưa có địa điểm ứng cử nào',
              style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
            ),
            const SizedBox(height: 4),
            const Text('Bấm "+ Thêm quán" để bổ sung lựa chọn', style: TextStyle(fontSize: 12, color: textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _options.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final opt = _options[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderPrimary),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opt.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    if (opt.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 12, color: textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              opt.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (opt.note != null && opt.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        opt.note!,
                        style: const TextStyle(fontSize: 11, color: textTertiary, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                tooltip: 'Xóa lựa chọn',
                onPressed: () {
                  setState(() {
                    _options.removeAt(index);
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

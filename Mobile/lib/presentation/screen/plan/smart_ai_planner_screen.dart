import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/core/config/themes/app_colors.dart';

class SmartAIPlannerScreen extends StatefulWidget {
  const SmartAIPlannerScreen({super.key});

  @override
  State<SmartAIPlannerScreen> createState() => _SmartAIPlannerScreenState();
}

class _SmartAIPlannerScreenState extends State<SmartAIPlannerScreen> {
  // Trạng thái: false = Form nhập liệu, true = Kết quả đề xuất AI
  bool _showResult = false;
  bool _generating = false;
  Future<void> _generatePlan() async {
    if (_generating) return;
    setState(() => _generating = true);
    try {
      final response = await serviceProvider.apiClient.dio.post('api/v1/ai/generate', data: {
        'contents': [{'role': 'user', 'parts': [{'text': 'Gợi ý kế hoạch $_selectedPurpose cho ${_memberCount.toInt()} người. Ngân sách $_budget VNĐ, thời gian $_selectedTimeSlot. Ăn chay: $_isVegetarian; không rượu bia: $_isNoAlcohol. Tiện ích: ${_selectedAmenities.join(", ")}. Nêu rõ các thông tin cần xác minh, không khẳng định giá hay tình trạng đặt chỗ.'}]}],
      });
      final text = response.data['data']?['candidates']?[0]?['content']?['parts']?[0]?['text'];
      if (text == null) throw Exception('Không có kết quả');
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (context) => AlertDialog(
        title: const Text('Gợi ý kế hoạch'),
        content: SingleChildScrollView(child: SelectableText(text as String)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
      ));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể tạo kế hoạch. Vui lòng đăng nhập hoặc thử lại sau.')));
    } finally { if (mounted) setState(() => _generating = false); }
  }

  // Bước 1: Mục đích & Loại hình gặp mặt
  String _selectedPurpose = 'Gặp gỡ nhóm bạn bè';
  final List<Map<String, dynamic>> _purposes = [
    {
      'id': 'Họp lớp / Bạn cũ',
      'label': 'Họp lớp / Bạn cũ',
      'icon': Icons.school_rounded,
      'color': const Color(0xFF2563EB),
    },
    {
      'id': 'Tiệc đối tác / Tiếp khách',
      'label': 'Tiệc đối tác / Tiếp khách',
      'icon': Icons.business_center_rounded,
      'color': const Color(0xFFD97706),
    },
    {
      'id': 'Gặp gỡ nhóm bạn bè',
      'label': 'Gặp gỡ nhóm bạn bè',
      'icon': Icons.groups_rounded,
      'color': const Color(0xFF059669),
    },
    {
      'id': 'Hẹn hò lãng mạn',
      'label': 'Hẹn hò lãng mạn',
      'icon': Icons.favorite_rounded,
      'color': const Color(0xFFE11D48),
    },
    {
      'id': 'Gia đình / Sum họp',
      'label': 'Gia đình / Sum họp',
      'icon': Icons.family_restroom_rounded,
      'color': const Color(0xFFEA580C),
    },
    {
      'id': 'Sinh nhật / Tiệc mừng',
      'label': 'Sinh nhật / Tiệc mừng',
      'icon': Icons.cake_rounded,
      'color': const Color(0xFF7C3AED),
    },
  ];

  // Bước 2: Thành phần tham gia & Sở thích
  double _memberCount = 4;
  bool _isVegetarian = false;
  bool _isNoAlcohol = false;

  // Bước 3: Tiện ích mong muốn
  final Set<String> _selectedAmenities = {'Bãi đỗ xe rộng rãi'};
  final List<Map<String, String>> _amenities = [
    {
      'id': 'Bãi đỗ xe rộng rãi',
      'title': 'Bãi đỗ xe rộng rãi',
      'subtitle': 'Đỗ ô tô & xe máy an toàn',
      'icon': 'parking',
    },
    {
      'id': 'Hát Karaoke giải trí',
      'title': 'Hát Karaoke giải trí',
      'subtitle': 'Phòng hát, âm thanh hay',
      'icon': 'mic',
    },
    {
      'id': 'Món đặc sản nổi bật',
      'title': 'Món đặc sản nổi bật',
      'subtitle': 'Ẩm thực bản địa trứ danh',
      'icon': 'food',
    },
    {
      'id': 'Phòng riêng VIP',
      'title': 'Phòng riêng VIP',
      'subtitle': 'Không gian yên tĩnh, kín đáo',
      'icon': 'door',
    },
    {
      'id': 'Check-in view đẹp',
      'title': 'Check-in view đẹp',
      'subtitle': 'Không gian thoáng, cảnh đẹp',
      'icon': 'camera',
    },
  ];

  // Bước 4: Lịch rảnh & Ngân sách
  double _budget = 250000;
  String _selectedTimeSlot = 'Buổi tối';
  final List<Map<String, dynamic>> _timeSlots = [
    {'id': 'Buổi sáng', 'label': 'Buổi sáng', 'time': '08:30 - 11:30', 'icon': Icons.wb_sunny_outlined},
    {'id': 'Buổi trưa', 'label': 'Buổi trưa', 'time': '11:30 - 14:00', 'icon': Icons.restaurant_outlined},
    {'id': 'Buổi chiều', 'label': 'Buổi chiều', 'time': '14:30 - 18:00', 'icon': Icons.coffee_outlined},
    {'id': 'Buổi tối', 'label': 'Buổi tối', 'time': '18:30 - 22:00', 'icon': Icons.nightlight_round_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () {
            if (_showResult) {
              setState(() => _showResult = false);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          _showResult ? 'Kết quả AI đề xuất' : 'Trợ lý AI Lập Kế Hoạch',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFD54F), width: 1),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFFF57F17), size: 14),
                SizedBox(width: 4),
                Text(
                  'AI Smart',
                  style: TextStyle(
                    color: Color(0xFFF57F17),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _showResult ? _buildResultView() : _buildFormView(),
      ),
    );
  }

  // ==========================================
  // VIEW 1: FORM THIẾT LẬP KẾ HOẠCH BẰNG AI
  // ==========================================
  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner giới thiệu
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFA000), Color(0xFFFFB300)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFA000).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'KHỚP LỊCH RẢNH • ĐỌC REVIEWS THẬT • PHÂN TÍCH ƯU & NHƯỢC ĐIỂM',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Trợ lý AI Lập Kế Hoạch Gặp Mặt Thông Minh',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tự động lọc quán có món chay, bãi đỗ xe ô tô, phòng riêng, karaoke theo đúng loại hình gặp mặt và đọc comment thực tế để cảnh báo trước cho nhóm bạn.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // BƯỚC 1: Mục đích & Loại hình gặp mặt
          _buildCardSection(
            stepNumber: '1',
            title: 'Mục đích & Loại hình gặp mặt',
            subtitle: 'Chọn đúng loại hình để AI định hướng không gian và thực đơn chuẩn xác nhất',
            child: Column(
              children: [
                for (int i = 0; i < _purposes.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(child: _buildPurposeItem(_purposes[i])),
                      const SizedBox(width: 10),
                      if (i + 1 < _purposes.length)
                        Expanded(child: _buildPurposeItem(_purposes[i + 1]))
                      else
                        const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                  if (i + 2 < _purposes.length) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // BƯỚC 2: Thành phần tham gia & Sở thích ăn uống
          _buildCardSection(
            stepNumber: '2',
            title: 'Thành phần tham gia & Sở thích ăn uống',
            subtitle: 'Nhập số người và các yêu cầu đặc biệt như ăn chay, kiêng rượu bia',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.group_outlined, size: 18, color: Color(0xFFF59E0B)),
                        SizedBox(width: 6),
                        Text(
                          'Số lượng người tham gia:',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(
                      '${_memberCount.toInt()} người',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: primaryColor,
                    inactiveTrackColor: const Color(0xFFE2E8F0),
                    thumbColor: primaryColor,
                    overlayColor: primaryColor.withOpacity(0.2),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: _memberCount,
                    min: 1,
                    max: 30,
                    divisions: 29,
                    onChanged: (val) => setState(() => _memberCount = val),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'YÊU CẦU ĂN UỐNG & PHỤC VỤ:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildToggleOption(
                        title: 'Dành cho người ăn chay',
                        desc: 'AI sẽ quét quán có menu chay thực tế',
                        icon: Icons.eco_outlined,
                        value: _isVegetarian,
                        onChanged: (val) => setState(() => _isVegetarian = val),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildToggleOption(
                        title: 'Kiêng cồn / Không bia rượu',
                        desc: 'Ưu tiên đồ uống healthy, nước ép, trà',
                        icon: Icons.no_drinks_outlined,
                        value: _isNoAlcohol,
                        onChanged: (val) => setState(() => _isNoAlcohol = val),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // BƯỚC 3: Tiện ích & Loại hình trải nghiệm mong muốn
          _buildCardSection(
            stepNumber: '3',
            title: 'Tiện ích & Loại hình trải nghiệm mong muốn',
            subtitle: 'Chọn các tiện ích để AI đối soát kỹ lưỡng trong các đánh giá của khách',
            child: Column(
              children: [
                for (int i = 0; i < _amenities.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(child: _buildAmenityItem(_amenities[i])),
                      const SizedBox(width: 10),
                      if (i + 1 < _amenities.length)
                        Expanded(child: _buildAmenityItem(_amenities[i + 1]))
                      else
                        const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                  if (i + 2 < _amenities.length) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // BƯỚC 4: Lịch rảnh & Thời gian khớp chung
          _buildCardSection(
            stepNumber: '4',
            title: 'Lịch rảnh & Thời gian khớp chung',
            subtitle: 'Chọn ngày và khung giờ mọi người có thể tham gia đông đủ nhất',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ngày dự kiến & Ngân sách
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 340;
                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '📅 Ngày dự kiến:',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('10/10/2026', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                Icon(Icons.calendar_month_outlined, size: 16, color: Colors.grey),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                '💵 Ngân sách/người:',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${(_budget / 1000).toInt()}.000 đ',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFF59E0B),
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: primaryColor,
                              inactiveTrackColor: const Color(0xFFE2E8F0),
                              thumbColor: primaryColor,
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _budget,
                              min: 50000,
                              max: 1000000,
                              divisions: 19,
                              onChanged: (val) => setState(() => _budget = val),
                            ),
                          ),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '📅 Ngày dự kiến:',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('10/10/2026', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                    Icon(Icons.calendar_month_outlined, size: 16, color: Colors.grey),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      '💵 Ngân sách:',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${(_budget / 1000).toInt()}k',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFF59E0B),
                                    ),
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: primaryColor,
                                  inactiveTrackColor: const Color(0xFFE2E8F0),
                                  thumbColor: primaryColor,
                                  trackHeight: 4,
                                ),
                                child: Slider(
                                  value: _budget,
                                  min: 50000,
                                  max: 1000000,
                                  divisions: 19,
                                  onChanged: (val) => setState(() => _budget = val),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'KHUNG GIỜ RẢNH CHUNG CỦA NHÓM:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (int i = 0; i < _timeSlots.length; i++) ...[
                      Expanded(child: _buildTimeSlotItem(_timeSlots[i])),
                      if (i < _timeSlots.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Nút Tạo kế hoạch AI
          Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFA000), Color(0xFFFFB300)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFA000).withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _generating ? null : _generatePlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Bắt đầu tạo kế hoạch AI',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // VIEW 2: KẾT QUẢ AI ĐỀ XUẤT (LỊCH TRÌNH & ĐÁNH GIÁ)
  // ==========================================
  Widget _buildResultView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Tóm tắt đề xuất
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'AI Plan Đã Sẵn Sàng',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('👥 4 người', style: TextStyle(fontSize: 11, color: Color(0xFF78350F), fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    const Text('📅 10/10/2026', style: TextStyle(fontSize: 11, color: Color(0xFF78350F), fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Buổi gặp gỡ nhóm bạn bè tại BUZZ BBQ & BEER với không gian "chill", đồ ăn đa dạng và bia tươi, phù hợp để trò chuyện và thư giãn trong suốt buổi tối.',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Không khí buổi gặp: Thư giãn, sôi nổi vừa phải, ấm cúng',
                  style: TextStyle(fontSize: 12, color: Color(0xFFB45309), fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lịch trình chi tiết
          const Row(
            children: [
              Icon(Icons.place_outlined, color: Color(0xFFF59E0B), size: 18),
              SizedBox(width: 6),
              Text(
                'Lịch trình chi tiết & Đánh giá ưu - nhược điểm:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Card địa điểm chính đề xuất
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ĂN UỐNG / GẶP MẶT',
                        style: TextStyle(color: Color(0xFFEA580C), fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.access_time_filled, size: 13, color: Color(0xFFF59E0B)),
                        SizedBox(width: 4),
                        Text('18:30 - 22:00', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '#1  BUZZ BBQ & BEER - Nhà hàng Bia tươi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.redAccent),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '35 Núi Thành, Bình Thuận, Hải Châu, Đà Nẵng',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Tag thông tin đặc biệt
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.eco, size: 16, color: Color(0xFF16A34A)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Dành cho người ăn chay: Có thể gọi một số món rau củ nướng hoặc salad phù hợp, nhưng không có menu chay riêng biệt.',
                          style: TextStyle(fontSize: 11.5, color: Color(0xFF15803D)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Lý do phù hợp
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology_alt_outlined, size: 16, color: Color(0xFFA855F7)),
                          SizedBox(width: 6),
                          Text(
                            'Lý do phù hợp:',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF9333EA)),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Quán có không gian "chill" rất phù hợp cho nhóm bạn bè tụ tập, trò chuyện. Menu đa dạng với các món nướng và bia tươi. Đặc biệt, mức giá ước tính 250.000 VNĐ/người nằm trong ngân sách cho phép.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF4B5563), height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Ưu điểm & Nhược điểm
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ưu điểm
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF86EFAC)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.check_circle, size: 14, color: Color(0xFF16A34A)),
                                SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'ƯU ĐIỂM NỔI BẬT:',
                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF16A34A)),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text('• Không gian rộng rãi, thoáng đãng, decor đẹp, rất "chill".', style: TextStyle(fontSize: 11, color: Color(0xFF1F2937))),
                            SizedBox(height: 4),
                            Text('• Menu đa dạng món nướng và đồ ăn kèm, bia tươi phong phú.', style: TextStyle(fontSize: 11, color: Color(0xFF1F2937))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Nhược điểm
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFDC2626)),
                                SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'NHƯỢC ĐIỂM & LƯU Ý:',
                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFFDC2626)),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text('• Không có menu chay thuần, hạn chế cho người ăn chay nghiêm ngặt.', style: TextStyle(fontSize: 11, color: Color(0xFF1F2937))),
                            SizedBox(height: 4),
                            Text('• Quán có thể đông vào cuối tuần, nên đặt bàn trước.', style: TextStyle(fontSize: 11, color: Color(0xFF1F2937))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Khung Đề Xuất Tham Gia Chung & Mời Bạn Bè
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.share, size: 16, color: Color(0xFFD97706)),
                    SizedBox(width: 6),
                    Text(
                      'Đề Xuất Tham Gia Chung & Mời Bạn Bè',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Xuất đường link để người được mời bấm vào xem trực tiếp toàn bộ kế hoạch (địa điểm, bãi đỗ xe...) và xác nhận tham gia ngay mà không cần đăng nhập!',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF78350F), height: 1.35),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.link, size: 16),
                    label: const Text('Xuất link mời tham gia chung (Không cần đăng nhập)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lời khuyên từ AI dành cho người chủ trì
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, size: 18, color: Color(0xFF2563EB)),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LỜI KHUYÊN TỪ AI DÀNH CHO NGƯỜI CHỦ TRÌ:',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Để có trải nghiệm tốt nhất, nhóm bạn nên đặt bàn trước nếu đi vào cuối tuần. Chuẩn bị tinh thần cho một buổi tối vui vẻ và thoải mái!',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF1E3A8A), height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Các nút hành động phía dưới
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              // Lưu vào kế hoạch của tôi
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.bookmark, size: 16),
                label: const Text('Lưu vào Kế Hoạch Của Tôi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
              // Xuất link mời tham gia
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.link, size: 16),
                label: const Text('Xuất link mời tham gia', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
              // Sao chép gửi Zalo/Messenger
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share, size: 16, color: Color(0xFFD97706)),
                label: const Text('Sao chép gửi Zalo/Messenger', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFF59E0B)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              // Tạo kế hoạch khác
              TextButton.icon(
                onPressed: () => setState(() => _showResult = false),
                icon: const Icon(Icons.replay, size: 16, color: Color(0xFF64748B)),
                label: const Text('Tạo kế hoạch khác', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ==========================================
  // HELPER WIDGETS
  // ==========================================
  Widget _buildCardSection({
    required String stepNumber,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    stepNumber,
                    style: const TextStyle(
                      color: Color(0xFFD97706),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildPurposeItem(Map<String, dynamic> item) {
    final isSelected = _selectedPurpose == item['id'];
    return GestureDetector(
      onTap: () => setState(() => _selectedPurpose = item['id']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (item['color'] as Color).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(item['icon'] as IconData, size: 16, color: item['color'] as Color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item['label'] as String,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF92400E) : const Color(0xFF1E293B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleOption({
    required String title,
    required String desc,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: value ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
            width: value ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 16, color: value ? const Color(0xFFD97706) : Colors.grey),
                Icon(
                  value ? Icons.check_circle : Icons.circle_outlined,
                  size: 16,
                  color: value ? const Color(0xFFD97706) : const Color(0xFFCBD5E1),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: value ? FontWeight.w800 : FontWeight.w600,
                color: value ? const Color(0xFF92400E) : const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityItem(Map<String, String> item) {
    final isSelected = _selectedAmenities.contains(item['id']);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedAmenities.remove(item['id']);
          } else {
            _selectedAmenities.add(item['id']!);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: isSelected ? const Color(0xFFD97706) : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title']!,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? const Color(0xFF92400E) : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item['subtitle']!,
                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotItem(Map<String, dynamic> item) {
    final isSelected = _selectedTimeSlot == item['id'];
    return GestureDetector(
      onTap: () => setState(() => _selectedTimeSlot = item['id']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(item['icon'] as IconData, size: 16, color: isSelected ? const Color(0xFFD97706) : Colors.grey),
            const SizedBox(height: 4),
            Text(
              item['label'] as String,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? const Color(0xFF92400E) : const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item['time'] as String,
              style: const TextStyle(fontSize: 8, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}


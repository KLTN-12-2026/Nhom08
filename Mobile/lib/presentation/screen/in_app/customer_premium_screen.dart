import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

enum VipPlanTier { free, gold, diamond }
enum VipPaymentMethod { qr, momo, card }

class VipPlanInfo {
  final String id;
  final String name;
  final String shortName;
  final int price;
  final String priceText;
  final String duration;
  final String tagText;
  final String subtitle;
  final String aiQuotaText;
  final String placesBenefit;
  final String badgeName;
  final String supportText;
  final bool anonymousAllowed;
  final List<String> features;

  const VipPlanInfo({
    required this.id,
    required this.name,
    required this.shortName,
    required this.price,
    required this.priceText,
    required this.duration,
    required this.tagText,
    required this.subtitle,
    required this.aiQuotaText,
    required this.placesBenefit,
    required this.badgeName,
    required this.supportText,
    required this.anonymousAllowed,
    required this.features,
  });
}

const Map<String, VipPlanInfo> kMockVipPlans = {
  'gold': VipPlanInfo(
    id: 'gold',
    name: 'VIP Vàng',
    shortName: 'Vàng',
    price: 59000,
    priceText: '59.000 VNĐ',
    duration: '1 tháng',
    tagText: 'GOLD MEMBER',
    subtitle: 'Trải nghiệm khám phá nâng cao & hỗ trợ ưu tiên mỗi ngày',
    aiQuotaText: '0/3 lượt hôm nay',
    placesBenefit: 'Khám phá các địa điểm độc quyền',
    badgeName: 'Huy hiệu Vàng',
    supportText: 'Hỗ trợ ưu tiên',
    anonymousAllowed: false,
    features: [
      'AI Plan: 3 lượt / ngày',
      'Khám phá các địa điểm độc quyền',
      'Huy hiệu Vàng nổi bật trên hồ sơ & bài viết',
      'Hỗ trợ ưu tiên 24/7',
    ],
  ),
  'diamond': VipPlanInfo(
    id: 'diamond',
    name: 'VIP Kim Cương',
    shortName: 'Kim Cương',
    price: 199000,
    priceText: '199.000 VNĐ',
    duration: '1 tháng',
    tagText: 'BEST VALUE • NỔI BẬT NHẤT',
    subtitle: 'Đặc quyền tối thượng không giới hạn cho tín đồ xê dịch',
    aiQuotaText: 'Không giới hạn ∞',
    placesBenefit: 'Khám phá các địa điểm độc quyền',
    badgeName: 'Huy hiệu Kim Cương',
    supportText: 'Hỗ trợ ưu tiên cao nhất',
    anonymousAllowed: true,
    features: [
      'AI Plan: Không giới hạn (∞)',
      'Khám phá các địa điểm độc quyền',
      'Huy hiệu Kim Cương ánh xanh tím lấp lánh',
      'Hỗ trợ ưu tiên cao nhất',
      'Đặc quyền Đăng bài ẩn danh',
    ],
  ),
};

class CustomerPremiumScreen extends StatefulWidget {
  final int initialStep;
  final String initialPackage;

  const CustomerPremiumScreen({
    super.key,
    this.initialStep = 1,
    this.initialPackage = 'gold',
  });

  @override
  State<CustomerPremiumScreen> createState() => _CustomerPremiumScreenState();
}

class _CustomerPremiumScreenState extends State<CustomerPremiumScreen> {
  // 1: Chọn gói | 2: Xác nhận thanh toán | 3: Quản lý gói VIP
  late int _step;
  late String _selectedPlanId; // 'gold' | 'diamond'
  VipPlanTier _userTier = VipPlanTier.free;
  VipPaymentMethod _paymentMethod = VipPaymentMethod.qr;
  bool _isLoading = false;
  bool _anonymousToggle = true;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep;
    _selectedPlanId = widget.initialPackage == 'diamond' ? 'diamond' : 'gold';
  }

  VipPlanInfo get _currentPlan => kMockVipPlans[_selectedPlanId]!;
  VipPlanInfo get _activeVipPlan =>
      _userTier == VipPlanTier.gold ? kMockVipPlans['gold']! : kMockVipPlans['diamond']!;

  bool get _isUpgradingFromGold =>
      _userTier == VipPlanTier.gold && _selectedPlanId == 'diamond';

  int get _checkoutPrice => _isUpgradingFromGold ? 140000 : _currentPlan.price;
  String get _checkoutPriceText =>
      _isUpgradingFromGold ? '140.000 VNĐ' : _currentPlan.priceText;

  String get _expiryDateStr {
    final d = DateTime.now().add(const Duration(days: 30));
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  void _handleSelectPlan(String planId) {
    setState(() {
      _selectedPlanId = planId;
      _step = 2;
    });
  }

  void _handleUpgradeToDiamond() {
    setState(() {
      _selectedPlanId = 'diamond';
      _step = 2;
    });
  }

  void _handleConfirmPayment() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _userTier = _selectedPlanId == 'gold' ? VipPlanTier.gold : VipPlanTier.diamond;
        _anonymousToggle = _selectedPlanId == 'diamond';
        _step = 3;
      });
    });
  }

  void _handleResetDemo() {
    setState(() {
      _isLoading = false;
      _userTier = VipPlanTier.free;
      _selectedPlanId = 'diamond';
      _paymentMethod = VipPaymentMethod.qr;
      _step = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBEB), // Soft warm cream/gold base matching web
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 18),
          onPressed: () {
            if (_step == 2) {
              setState(() => _step = _userTier == VipPlanTier.gold ? 3 : 1);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          _step == 1
              ? 'Nâng cấp VIP'
              : (_step == 2 ? 'Xác nhận thanh toán' : 'Quản lý gói VIP'),
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopStatusBar(),
              const SizedBox(height: 14),
              if (_step == 1) _buildStep1Pricing(),
              if (_step == 2) _buildStep2Checkout(),
              if (_step == 3) _buildStep3Management(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // THANH TRẠNG THÁI (STATUS BAR)
  // =========================================================
  Widget _buildTopStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_step == 3)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 14, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        'Quản lý gói VIP của bạn',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              else
                Row(
                  children: [
                    _buildStepPill(1, '1. Chọn gói'),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_ios, size: 10, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 6),
                    _buildStepPill(2, '2. Thanh toán'),
                  ],
                ),

              // User Tier Badge
              _buildUserTierBadge(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepPill(int stepNumber, String label) {
    final isCurrent = _step == stepNumber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isCurrent ? Colors.white : const Color(0xFF64748B),
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildUserTierBadge() {
    if (_userTier == VipPlanTier.free) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Free Member',
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
        ),
      );
    }
    if (_userTier == VipPlanTier.gold) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEAB308),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium, size: 13, color: Colors.black),
            SizedBox(width: 3),
            Text(
              'VIP Vàng',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Colors.black),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF4F46E5)]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.diamond_outlined, size: 13, color: Colors.white),
          SizedBox(width: 3),
          Text(
            'VIP Kim Cương',
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MÀN HÌNH 1: CHỌN GÓI VIP (PRICING)
  // =========================================================
  Widget _buildStep1Pricing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title & Intro
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium, size: 14, color: Color(0xFFD97706)),
                    SizedBox(width: 5),
                    Text(
                      'NÂNG CẤP ĐẶC QUYỀN VIP TROVE',
                      style: TextStyle(
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.w900,
                        fontSize: 10.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'CHỌN GÓI VIP CỦA BẠN',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Mở khóa trợ lý lập lịch trình AI, khám phá địa điểm bí mật và sở hữu huy hiệu thành viên danh giá.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Gói Free hiện tại
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person, color: Color(0xFF64748B), size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gói Free (Người dùng thường)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    Text(
                      'AI Plan giới hạn • Không có huy hiệu • Đăng bài công khai',
                      style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // CARD VIP VÀNG
        _buildGoldPricingCard(),
        const SizedBox(height: 16),

        // CARD VIP KIM CƯƠNG
        _buildDiamondPricingCard(),
      ],
    );
  }

  Widget _buildGoldPricingCard() {
    final gold = kMockVipPlans['gold']!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEAB308), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEAB308).withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top stripe
          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFFFACC15), Color(0xFFEAB308), Color(0xFFF59E0B)]),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: Color(0xFFD97706)),
                          const SizedBox(width: 4),
                          Text(
                            gold.tagText,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF92400E)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: const Icon(Icons.workspace_premium, color: Color(0xFFEAB308), size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  gold.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                Text(
                  gold.subtitle,
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),

                // Giá tiền
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFEF3C7)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        gold.priceText,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
                      const Text(
                        ' / tháng',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Danh sách tính năng
                for (final feat in gold.features) ...[
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFFEAB308), size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feat,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                // Tính năng chưa hỗ trợ
                const Row(
                  children: [
                    Icon(Icons.cancel_rounded, color: Color(0xFFCBD5E1), size: 17),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Đăng bài ẩn danh',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Button nâng cấp
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEAB308), Color(0xFFF59E0B)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEAB308).withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => _handleSelectPlan('gold'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.black,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bolt, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Nâng cấp ngay',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiamondPricingCard() {
    final diamond = kMockVipPlans['diamond']!;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF22D3EE), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06B6D4).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top stripe
          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF0EA5E9), Color(0xFF6366F1)]),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF4F46E5)]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.diamond_outlined, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            diamond.tagText,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF06B6D4).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF22D3EE).withOpacity(0.4)),
                      ),
                      child: const Icon(Icons.diamond_outlined, color: Color(0xFF67E8F9), size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  diamond.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                Text(
                  diamond.subtitle,
                  style: TextStyle(fontSize: 11.5, color: Colors.cyan.shade100, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),

                // Giá tiền
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF22D3EE).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        '199.000 VNĐ',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF67E8F9)),
                      ),
                      Text(
                        ' / tháng',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Danh sách tính năng
                for (final feat in diamond.features) ...[
                  Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF22D3EE), size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feat,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 16),

                // Button nâng cấp
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF06B6D4), Color(0xFF0EA5E9), Color(0xFF6366F1)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF06B6D4).withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => _handleSelectPlan('diamond'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.diamond_outlined, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Nâng cấp ngay',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MÀN HÌNH 2: TRANG THANH TOÁN (CHECKOUT UI)
  // =========================================================
  Widget _buildStep2Checkout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. CHỌN GÓI NÂNG CẤP
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Text('1', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Gói VIP đã chọn',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Gold
                  if (_userTier != VipPlanTier.gold) ...[
                    Expanded(
                      child: _buildCheckoutPlanOption(
                        planId: 'gold',
                        title: 'Gói GOLD',
                        price: '59.000đ',
                        sub: 'Đăng bài + Lịch ẩn',
                        isSelected: _selectedPlanId == 'gold',
                        accentColor: const Color(0xFFEAB308),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  // Diamond
                  Expanded(
                    child: _buildCheckoutPlanOption(
                      planId: 'diamond',
                      title: _isUpgradingFromGold ? 'Lên VIP Kim Cương' : 'Gói DIAMOND',
                      price: _isUpgradingFromGold ? '+140.000đ' : '199.000đ',
                      sub: _isUpgradingFromGold ? 'Bù tiền chênh lệch' : 'Độc bản + VIP badge',
                      isSelected: _selectedPlanId == 'diamond',
                      accentColor: const Color(0xFF06B6D4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. CHỌN PHƯƠNG THỨC THANH TOÁN
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Text('2', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Chọn phương thức thanh toán',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildPaymentMethodTile(
                method: VipPaymentMethod.qr,
                icon: Icons.qr_code_2_rounded,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: const Color(0xFF2563EB),
                title: 'Chuyển khoản Ngân hàng (VietQR)',
                sub: 'Quét mã QR chuyển khoản nhanh 24/7',
              ),
              const SizedBox(height: 8),
              _buildPaymentMethodTile(
                method: VipPaymentMethod.momo,
                icon: Icons.account_balance_wallet_outlined,
                iconBg: const Color(0xFFFDF2F8),
                iconColor: const Color(0xFFDB2777),
                title: 'Ví điện tử MoMo',
                sub: 'Thanh toán qua ứng dụng MoMo',
              ),
              const SizedBox(height: 8),
              _buildPaymentMethodTile(
                method: VipPaymentMethod.card,
                icon: Icons.credit_card_outlined,
                iconBg: const Color(0xFFEEF2FF),
                iconColor: const Color(0xFF4F46E5),
                title: 'Thẻ quốc tế (Visa/Mastercard)',
                sub: 'Hỗ trợ thẻ tín dụng và ghi nợ quốc tế',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. THẺ QR CHUYỂN KHOẢN VÀ THÔNG TIN ĐƠN HÀNG
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Quét mã để chuyển khoản',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),

              // VietQR image
              Container(
                width: 170,
                height: 170,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Image.network(
                  'https://vietqr.app/img?acc=54551159888&bank=TPBank&amount=$_checkoutPrice&des=${Uri.encodeComponent(_isUpgradingFromGold ? "TROVEVIP UPGRADE KC" : (_selectedPlanId == "gold" ? "TROVEVIP GOLD" : "TROVEVIP DIAMOND"))}&holder=${Uri.encodeComponent("TRAN QUANG TUAN ANH")}&template=qronly&showinfo=false',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.qr_code_2_rounded, size: 100, color: Color(0xFFCBD5E1)),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Bảng thông tin chuyển khoản
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildBankInfoRow('Ngân hàng:', 'TPBank'),
                    const Divider(height: 16),
                    _buildBankInfoRow('Số tài khoản:', '54551159888', isBold: true, isCopyable: true),
                    const Divider(height: 16),
                    _buildBankInfoRow('Chủ tài khoản:', 'TRAN QUANG TUAN ANH'),
                    const Divider(height: 16),
                    _buildBankInfoRow('Thời hạn gói:', '${_currentPlan.duration} (30 ngày)'),
                    const Divider(height: 16),
                    _buildBankInfoRow(
                      'Nội dung chuyển:',
                      _isUpgradingFromGold
                          ? 'TROVEVIP UPGRADE KC'
                          : (_selectedPlanId == 'gold' ? 'TROVEVIP GOLD' : 'TROVEVIP DIAMOND'),
                      isBold: true,
                      isCopyable: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tổng tiền
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isUpgradingFromGold ? 'Số tiền bù thêm:' : 'Tổng thanh toán:',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                  Text(
                    _checkoutPriceText,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFFEF4444)),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Nút xác nhận thanh toán
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _selectedPlanId == 'gold'
                        ? [const Color(0xFFFFA000), const Color(0xFFFFB300)]
                        : [const Color(0xFF06B6D4), const Color(0xFF4F46E5)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: (_selectedPlanId == 'gold' ? const Color(0xFFFFA000) : const Color(0xFF06B6D4))
                          .withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleConfirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              _isUpgradingFromGold
                                  ? 'Xác nhận nâng cấp (+140.000đ)'
                                  : 'Xác nhận thanh toán',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutPlanOption({
    required String planId,
    required String title,
    required String price,
    required String sub,
    required bool isSelected,
    required Color accentColor,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _selectedPlanId = planId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withOpacity(0.08) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentColor : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: isSelected ? accentColor : const Color(0xFF0F172A),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, size: 16, color: accentColor),
              ],
            ),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
            const SizedBox(height: 6),
            Text(
              price,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required VipPaymentMethod method,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String sub,
  }) {
    final isSelected = _paymentMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFFBEB) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankInfoRow(String label, String value, {bool isBold = false, bool isCopyable = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            if (isCopyable) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã sao chép: $value'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: const Icon(Icons.copy_rounded, size: 14, color: Color(0xFFD97706)),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // =========================================================
  // MÀN HÌNH 3: QUẢN LÝ GÓI VIP ĐÃ KÍCH HOẠT (MANAGEMENT)
  // =========================================================
  Widget _buildStep3Management() {
    final activePlan = _activeVipPlan;
    final isDiamond = _userTier == VipPlanTier.diamond;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header chúc mừng
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDiamond ? const Color(0xFFECFEFF) : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDiamond ? const Color(0xFFA5F3FC) : const Color(0xFFFDE68A),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDiamond
                        ? [const Color(0xFF06B6D4), const Color(0xFF4F46E5)]
                        : [const Color(0xFFEAB308), const Color(0xFFF97316)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ACTIVE STATUS',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF065F46)),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Kích hoạt thành công gói VIP ${activePlan.shortName}!',
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
                    Text(
                      'Chào mừng bạn đến với không gian quản lý đặc quyền VIP ${activePlan.shortName}.',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // MEMBER CARD
        Container(
          height: 190,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: isDiamond
                ? const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF164E63)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFEAB308), Color(0xFFEA580C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(24),
            border: isDiamond ? Border.all(color: const Color(0xFF22D3EE), width: 1.5) : null,
            boxShadow: [
              BoxShadow(
                color: (isDiamond ? const Color(0xFF06B6D4) : const Color(0xFFEAB308)).withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'MEMBER CARD',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(radius: 3, backgroundColor: Color(0xFF4ADE80)),
                        SizedBox(width: 4),
                        Text(
                          'Đang hoạt động (Active)',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo User',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDiamond ? Icons.diamond_outlined : Icons.workspace_premium,
                              size: 13,
                              color: isDiamond ? const Color(0xFF06B6D4) : const Color(0xFFEAB308),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              activePlan.badgeName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: isDiamond ? const Color(0xFF0E7490) : const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ngày hết hạn (+30 ngày)', style: TextStyle(color: Colors.white70, fontSize: 10)),
                      Text(_expiryDateStr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Gói đang dùng', style: TextStyle(color: Colors.white70, fontSize: 10)),
                      Text(activePlan.name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ĐẶC QUYỀN ĐÃ MỞ KHÓA
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Đặc quyền đã mở khóa',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),

              // Thanh hạn mức AI Plan
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isDiamond ? const Color(0xFFCFFAFE) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: isDiamond ? const Color(0xFF0891B2) : const Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Thanh hạn mức AI Plan',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Tạo lịch trình hẹn hò & khám phá',
                                style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDiamond ? const Color(0xFF06B6D4) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                            border: isDiamond ? null : Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Text(
                            activePlan.aiQuotaText,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isDiamond ? Colors.white : const Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: isDiamond ? 1.0 : 0.33,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDiamond ? const Color(0xFF06B6D4) : const Color(0xFFEAB308),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 2 Pill tính năng: xếp dạng List dọc thẻ ngang để chạm bật/tắt cực kỳ dễ dàng
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.location_on, size: 18, color: Color(0xFF059669)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mở khóa địa điểm độc quyền',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            activePlan.placesBenefit,
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Thẻ Đăng bài ẩn danh - Click cả thẻ hoặc gạt Switch đều được
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: isDiamond
                      ? () => setState(() => _anonymousToggle = !_anonymousToggle)
                      : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDiamond ? const Color(0xFFECFEFF) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDiamond ? const Color(0xFFA5F3FC) : const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDiamond ? const Color(0xFFE0E7FF) : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.visibility_off,
                            size: 18,
                            color: isDiamond ? const Color(0xFF4338CA) : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Đăng bài ẩn danh',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (!isDiamond)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE2E8F0),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('🔒 Chỉ Kim Cương', style: TextStyle(fontSize: 9, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isDiamond
                                    ? (_anonymousToggle ? 'Đang BẬT chế độ ẩn danh khi đăng bài.' : 'Đang TẮT chế độ ẩn danh.')
                                    : 'Nâng cấp lên VIP Kim Cương để mở khóa tính năng này.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDiamond
                                      ? (_anonymousToggle ? const Color(0xFF0284C7) : const Color(0xFF64748B))
                                      : const Color(0xFF94A3B8),
                                  fontWeight: isDiamond && _anonymousToggle ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isDiamond)
                          Switch(
                            value: _anonymousToggle,
                            onChanged: (val) => setState(() => _anonymousToggle = val),
                            activeColor: const Color(0xFF0284C7),
                            activeTrackColor: const Color(0xFFBAE6FD),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Banner nâng cấp lên Kim Cương (+140k) nếu đang ở VIP Vàng
              if (_userTier == VipPlanTier.gold)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF164E63)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF22D3EE).withOpacity(0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF06B6D4).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ƯU ĐÃI NÂNG CẤP HẠNG',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF67E8F9)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Nâng lên gói VIP Kim Cương',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      const Text(
                        'Mở khóa AI Không giới hạn (∞) & Đăng ẩn danh — chỉ bù thêm 140.000 VNĐ',
                        style: TextStyle(fontSize: 10.5, color: Color(0xFFCFFAFE)),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _handleUpgradeToDiamond,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF06B6D4),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Nâng lên Kim Cương (+140.000đ)',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}


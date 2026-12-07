import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../bloc/in_app/in_app_state.dart';

class PaymentScreen extends StatefulWidget {
  final List<ProPackage> packages;

  const PaymentScreen({
    super.key,
    required this.packages,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedPackageIndex = 0;
  String _selectedMethod = 'vietqr'; // vietqr, momo, card

  ProPackage get _selectedPackage {
    if (widget.packages.isEmpty) {
      return const ProPackage(
        id: 'mock_gold',
        title: 'Gói GOLD',
        price: '59.000đ',
        period: '/tháng',
      );
    }
    if (_selectedPackageIndex >= widget.packages.length) {
      return widget.packages.first;
    }
    return widget.packages[_selectedPackageIndex];
  }

  @override
  Widget build(BuildContext context) {
    final package = _selectedPackage;
    final isDiamond = package.isPopular ||
        package.title.toLowerCase().contains('year') ||
        package.title.toLowerCase().contains('diamond') ||
        package.id.toLowerCase().contains('year') ||
        package.id.toLowerCase().contains('diamond');

    final String displayTitle = isDiamond ? 'Gói DIAMOND' : 'Gói GOLD';
    final String displayPrice = package.price;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F0F1A), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thanh toán VIP',
          style: TextStyle(
            color: Color(0xFF0F0F1A),
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. SELECT PACKAGE SECTION
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. Chọn gói nâng cấp',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F0F1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Gold Option
                      Expanded(
                        child: _buildPackageSelectorCard(
                          title: 'Gói GOLD',
                          subtitle: 'Đăng bài + Lịch ẩn',
                          price: widget.packages.isNotEmpty ? widget.packages.first.price : '59.000đ',
                          isSelected: _selectedPackageIndex == 0,
                          activeColor: const Color(0xFFF57C00),
                          activeBgColor: const Color(0xFFFFF9C4),
                          onTap: () {
                            setState(() {
                              _selectedPackageIndex = 0;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Diamond Option
                      Expanded(
                        child: _buildPackageSelectorCard(
                          title: 'Gói DIAMOND',
                          subtitle: 'Độc bản + VIP badge',
                          price: widget.packages.length > 1 ? widget.packages[1].price : '199.000đ',
                          isSelected: _selectedPackageIndex == 1 || (widget.packages.length == 1 && _selectedPackageIndex == 0),
                          activeColor: const Color(0xFF00ACC1),
                          activeBgColor: const Color(0xFFE0F7FA),
                          onTap: () {
                            if (widget.packages.length > 1) {
                              setState(() {
                                _selectedPackageIndex = 1;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. PAYMENT METHODS SECTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. Chọn phương thức thanh toán',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F0F1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentMethodTile(
                    id: 'vietqr',
                    title: 'Chuyển khoản Ngân hàng (VietQR)',
                    subtitle: 'Quét mã QR chuyển khoản nhanh 24/7',
                    icon: Icons.qr_code_scanner_rounded,
                    iconColor: Colors.blue,
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentMethodTile(
                    id: 'momo',
                    title: 'Ví điện tử MoMo',
                    subtitle: 'Thanh toán qua ứng dụng MoMo',
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: const Color(0xFFA50064),
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentMethodTile(
                    id: 'card',
                    title: 'Thẻ quốc tế (Visa/Mastercard)',
                    subtitle: 'Hỗ trợ thẻ tín dụng và ghi nợ quốc tế',
                    icon: Icons.credit_card_rounded,
                    iconColor: Colors.purple,
                  ),
                ],
              ),
            ),

            // 3. PAYMENT DETAIL OPTIONS PANEL
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildPaymentDetailPanel(displayTitle, displayPrice),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageSelectorCard({
    required String title,
    required String subtitle,
    required String price,
    required bool isSelected,
    required Color activeColor,
    required Color activeBgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? activeBgColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: isSelected ? activeColor : const Color(0xFF0F0F1A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isSelected ? activeColor.withOpacity(0.8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              price,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F0F1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    final isSelected = _selectedMethod == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFFFB74D) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F0F1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFFFFB74D) : const Color(0xFFCBD5E1),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.circle, size: 10, color: Color(0xFFFFB74D)),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailPanel(String title, String price) {
    if (_selectedMethod == 'vietqr') {
      return _buildVietQRPanel(title, price);
    } else if (_selectedMethod == 'momo') {
      return _buildMomoPanel(title, price);
    } else {
      return _buildCardPanel(title, price);
    }
  }

  Widget _buildVietQRPanel(String title, String price) {
    const String bankName = 'MB BANK (Ngân hàng Quân Đội)';
    const String accountNum = '0987654321';
    const String accountOwner = 'CONG TY TROVE VIETNAM';
    final String transferContent = 'TROVEVIP ${_selectedPackage.id.toUpperCase()}';

    return Container(
      key: const ValueKey('vietqr_panel'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Text(
            'Quét mã để chuyển khoản',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F0F1A),
            ),
          ),
          const SizedBox(height: 16),
          // Mock QR Code Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              children: [
                // Simulating a VietQR code
                Container(
                  width: 180,
                  height: 180,
                  color: const Color(0xFFF1F5F9),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code_2_rounded, size: 100, color: Color(0xFF0F0F1A)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade900,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'VietQR / NAPAS247',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Ngân hàng:', bankName),
          _buildInfoRow('Số tài khoản:', accountNum, showCopy: true),
          _buildInfoRow('Chủ tài khoản:', accountOwner),
          _buildInfoRow('Số tiền:', price),
          _buildInfoRow('Nội dung chuyển khoản:', transferContent, showCopy: true),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFF57C00)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Hệ thống sẽ tự động kích hoạt VIP trong vòng 1-3 phút sau khi nhận được chuyển khoản đúng nội dung.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFEF6C00),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildConfirmButton('Tôi đã chuyển khoản'),
        ],
      ),
    );
  }

  Widget _buildMomoPanel(String title, String price) {
    return Container(
      key: const ValueKey('momo_panel'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.account_balance_wallet_rounded, size: 48, color: Color(0xFFA50064)),
          const SizedBox(height: 12),
          Text(
            'Thanh toán qua Ví điện tử MoMo',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bạn sẽ được tự động mở ứng dụng MoMo để thanh toán số tiền $price.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          _buildConfirmButton('Thanh toán qua MoMo'),
        ],
      ),
    );
  }

  Widget _buildCardPanel(String title, String price) {
    return Container(
      key: const ValueKey('card_panel'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Nhập thông tin thẻ tín dụng',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F0F1A),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildTextField('Số thẻ', '0000 0000 0000 0000'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildTextField('Hạn dùng (MM/YY)', '12/29')),
              const SizedBox(width: 12),
              Expanded(child: _buildTextField('Mã bảo mật CVV', '123')),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField('Tên trên thẻ', 'NGUYEN VAN A'),
          const SizedBox(height: 24),
          _buildConfirmButton('Thanh toán $price'),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String placeholder) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 6),
        TextField(
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFFB74D)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool showCopy = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F0F1A),
              ),
            ),
          ),
          if (showCopy)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã sao chép vào bộ nhớ tạm'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: const Icon(
                Icons.copy_rounded,
                size: 16,
                color: Color(0xFFFFB74D),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(String text) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8A65).withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          // Mock payment click
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Đang xử lý'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFFFFB74D)),
                  SizedBox(height: 16),
                  Text('Đang xác thực thông tin thanh toán của bạn...', textAlign: TextAlign.center),
                ],
              ),
            ),
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.pop(context); // Close loading dialog
              Navigator.pop(context); // Close Payment Screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🎉 Cảm ơn bạn! Đơn hàng đang được duyệt.'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

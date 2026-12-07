import 'package:flutter/material.dart';

class FeaturesList extends StatelessWidget {
  const FeaturesList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. GOLD PACKAGE DETAILS
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFFFE082),
              width: 1.5,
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFFB74D)),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: Color(0xFFE65100),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    '1. Gói GOLD',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                '(Đăng bài thoải mái + Mở khóa dị)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF6C00),
                ),
              ),
              const SizedBox(height: 14),
              _buildBulletItem(
                title: 'Đăng bài không giới hạn:',
                desc: 'Tự do chia sẻ review, bài viết và địa điểm mới mà không bị giới hạn số lượng bài/ngày.',
              ),
              const SizedBox(height: 12),
              _buildBulletItem(
                title: 'Mở khóa địa điểm ẩn (Secret Spots):',
                desc: 'Xem được danh sách các quán cà phê, góc hẹn hò ẩn mình, yên tĩnh, ít người biết do cộng đồng VIP đóng góp.',
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // 2. DIAMOND PACKAGE DETAILS
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFB2EBF2),
              width: 1.5,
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F7FA),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF00ACC1)),
                    ),
                    child: const Icon(
                      Icons.diamond_rounded,
                      size: 18,
                      color: Color(0xFF00838F),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    '2. Gói DIAMOND',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF006064),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                '(Tất cả đặc quyền Gold + Thu tệp "Độc bản")',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00838F),
                ),
              ),
              const SizedBox(height: 14),
              _buildBulletItem(
                title: 'Quyền lợi Gói Gold:',
                desc: 'Đầy đủ tất cả tính năng của gói GOLD.',
              ),
              const SizedBox(height: 12),
              _buildBulletItem(
                title: 'Mở khóa địa điểm "Độc bản" (Diamond Exclusive):',
                desc: 'Xem các tọa độ độc lạ, View triệu đô, địa điểm giới hạn khách hoặc cần đặt trước.',
              ),
              const SizedBox(height: 12),
              _buildBulletItem(
                title: 'Đăng bài ẩn danh:',
                desc: 'Tự do chia sẻ các trải nghiệm, bài review hẹn hò hoặc góc khuất mà không cần hiển thị tên thật.',
              ),
              const SizedBox(height: 12),
              _buildBulletItem(
                title: 'Huy hiệu Kim Cương:',
                desc: 'Nổi bật hoàn toàn trên các bài đăng và bình luận.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBulletItem({required String title, required String desc}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4.0),
          child: Icon(
            Icons.brightness_1_rounded,
            size: 6,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF334155),
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: '$title ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

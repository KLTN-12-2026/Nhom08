import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/group_plan.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';

class SharePlanDialog extends StatelessWidget {
  final GroupPlan plan;
  final VoidCallback? onGoToDetail;

  const SharePlanDialog({
    super.key,
    required this.plan,
    this.onGoToDetail,
  });

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    context.success('Đã sao chép $label vào bộ nhớ tạm!');
  }

  void _shareViaApps(BuildContext context) {
    final message = '''
🎉 Kế hoạch: "${plan.title}"
👉 Tham gia vote địa điểm cùng mình tại Trove nhé!
Mã phòng: ${plan.code}
Link vote: ${plan.shareLink}
''';
    Share.share(message, subject: 'Tham gia bình chọn địa điểm đi chơi cùng Trove');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon chúc mừng
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.celebration, color: primaryColor, size: 32),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Tạo Kế Hoạch Thành Công!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Gửi link hoặc mã phòng để bạn bè vào tham gia bình chọn địa điểm nhé.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),

            // Box mã phòng
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: backgroundPrimary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MÃ PHÒNG BÌNH CHỌN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plan.code,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: textColor,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: primaryColor),
                    tooltip: 'Sao chép mã',
                    onPressed: () => _copyToClipboard(context, plan.code, 'mã phòng'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Box Link chia sẻ
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: backgroundPrimary,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderPrimary),
              ),
              child: Row(
                children: [
                  const FaIcon(FontAwesomeIcons.link, size: 16, color: textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      plan.shareLink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: primaryColor, size: 20),
                    tooltip: 'Sao chép link',
                    onPressed: () => _copyToClipboard(context, plan.shareLink, 'link chia sẻ'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Nút Chia sẻ qua Apps
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _shareViaApps(context),
                icon: const Icon(Icons.share, size: 18),
                label: const Text(
                  'Chia sẻ qua Zalo, Messenger...',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: textColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Nút Vào xem phòng
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onGoToDetail?.call();
                },
                child: const Text(
                  'Vào phòng bình chọn ngay',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

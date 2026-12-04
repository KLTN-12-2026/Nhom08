import 'dart:math';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/group_plan.dart';

/// Dialog Vòng Quay Quyết Định để hệ thống chọn ngẫu nhiên địa điểm giữa các phương án ứng cử
class DecisionSpinDialog extends StatefulWidget {
  final GroupPlan plan;
  final Function(PlanVoteOption chosenOption) onWinnerSelected;

  const DecisionSpinDialog({
    super.key,
    required this.plan,
    required this.onWinnerSelected,
  });

  @override
  State<DecisionSpinDialog> createState() => _DecisionSpinDialogState();
}

class _DecisionSpinDialogState extends State<DecisionSpinDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isSpinning = false;
  PlanVoteOption? _selectedWinner;
  double _finalAngle = 0;

  final List<Color> _wheelColors = [
    const Color(0xFFFF5722),
    const Color(0xFF4CAF50),
    const Color(0xFF2196F3),
    const Color(0xFFFF9800),
    const Color(0xFF9C27B0),
    const Color(0xFF00BCD4),
    const Color(0xFFE91E63),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startSpin() {
    if (_isSpinning || widget.plan.options.isEmpty) return;

    setState(() {
      _isSpinning = true;
      _selectedWinner = null;
    });

    final random = Random();
    // Chọn ngẫu nhiên index người thắng
    final winningIndex = random.nextInt(widget.plan.options.length);
    final count = widget.plan.options.length;
    final sliceAngle = 2 * pi / count;

    // Góc quay: quay ít nhất 5-8 vòng + góc đến tâm của slice được chọn
    final totalRounds = 5 + random.nextInt(4);
    // Lưu ý: kim chỉ ở đỉnh (top: -pi/2), bánh xe quay theo chiều kim đồng hồ
    final targetSliceCenter = (winningIndex + 0.5) * sliceAngle;
    final targetAngle = (totalRounds * 2 * pi) + (2 * pi - targetSliceCenter) - (pi / 2);

    _finalAngle = targetAngle;

    _animation = Tween<double>(begin: 0, end: targetAngle).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _isSpinning = false;
            _selectedWinner = widget.plan.options[winningIndex];
          });
        }
      });

    _controller.reset();
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.plan.options;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '🎯 Vòng Quay Quyết Định',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: textSecondary),
                    onPressed: _isSpinning ? null : () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Để hệ thống chọn ngẫu nhiên địa điểm công bằng nhất cho cả nhóm!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),

              // Bánh xe vòng quay
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final angle = _isSpinning ? _animation.value : _finalAngle;
                        return Transform.rotate(
                          angle: angle,
                          child: CustomPaint(
                            painter: _WheelPainter(
                              options: options,
                              colors: _wheelColors,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Kim chỉ đỉnh
                  Positioned(
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_drop_down,
                        size: 32,
                        color: Colors.red,
                      ),
                    ),
                  ),
                  // Tâm vòng quay
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.star, color: primaryColor, size: 22),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Kết quả khi quay xong
              if (_selectedWinner != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryColor.withOpacity(0.4)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '🎉 VÒNG QUAY ĐÃ CHỌN:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _selectedWinner!.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                      if (_selectedWinner!.address.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _selectedWinner!.address,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _startSpin,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Quay lại', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onWinnerSelected(_selectedWinner!);
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 20),
                        label: const Text('Chốt quán này', style: TextStyle(fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: textColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Nút quay
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSpinning ? null : _startSpin,
                    icon: _isSpinning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
                          )
                        : const FaIcon(FontAwesomeIcons.arrowsRotate, size: 16),
                    label: Text(
                      _isSpinning ? 'Đang quay...' : 'Bắt đầu quay ngay',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<PlanVoteOption> options;
  final List<Color> colors;

  _WheelPainter({required this.options, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (options.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sliceAngle = 2 * pi / options.length;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < options.length; i++) {
      paint.color = colors[i % colors.length];
      final startAngle = i * sliceAngle;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sliceAngle,
        true,
        paint,
      );

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sliceAngle,
        true,
        borderPaint,
      );

      // Vẽ text tên quán bên trong slice
      canvas.save();
      final textAngle = startAngle + sliceAngle / 2;
      canvas.translate(center.dx, center.dy);
      canvas.rotate(textAngle);

      final textSpan = TextSpan(
        text: _truncate(options[i].title, 14),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(1, 1)),
          ],
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: radius * 0.65);

      textPainter.paint(canvas, Offset(radius * 0.28, -textPainter.height / 2));
      canvas.restore();
    }

    // Viền ngoài cùng
    final outerRingPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, outerRingPaint);
  }

  String _truncate(String text, int max) {
    return text.length > max ? '${text.substring(0, max)}...' : text;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

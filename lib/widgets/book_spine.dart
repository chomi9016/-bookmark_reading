import 'package:flutter/material.dart';

import '../theme.dart';

/// 표지 이미지 대신 쓰는 미니멀한 책 표지 (제목 첫 글자 + 책갈피 끈)
class BookSpine extends StatelessWidget {
  final String title;
  final double width;
  final double height;

  const BookSpine({
    super.key,
    required this.title,
    this.width = 44,
    this.height = 62,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.spineFor(title);
    final initial = title.trim().isEmpty ? '책' : title.trim().characters.first;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(width * 0.08),
                  bottomLeft: Radius.circular(width * 0.08),
                  topRight: Radius.circular(width * 0.14),
                  bottomRight: Radius.circular(width * 0.14),
                ),
              ),
            ),
          ),
          // 책등 선
          Positioned(
            left: width * 0.12,
            top: 0,
            bottom: 0,
            child: Container(
              width: 1.2,
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          Center(
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontSize: width * 0.42,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // 책갈피 끈
          Positioned(
            right: width * 0.16,
            top: 0,
            child: CustomPaint(
              size: Size(width * 0.16, height * 0.32),
              painter: _RibbonPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height * 0.78)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.ribbon);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

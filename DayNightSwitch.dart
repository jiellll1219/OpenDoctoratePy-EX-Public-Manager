import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// 以下控件代码由Gemini3Pro移植并由人工加以改进完善
// 仿照源码 https://github.com/wuyongxiang/DayNightSwitch/blob/main/app/src/main/java/com/xz/daynightswitch/view/DayNightSwitch.java
class DayNightSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  const DayNightSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 120.0,
    this.height = 50.0,
  });

  @override
  State<DayNightSwitch> createState() => _DayNightSwitchState();
}

class _DayNightSwitchState extends State<DayNightSwitch>

with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: widget.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(DayNightSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onChanged(!widget.value);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.width, widget.height),
            painter: DayNightSwitchPainter(
              progress: _controller.value,
              width: widget.width,
              height: widget.height,
            ),
          );
        },
      ),
    );
  }
}

class DayNightSwitchPainter extends CustomPainter {
  final double progress;
  final double width;
  final double height;

  DayNightSwitchPainter({
    required this.progress,
    required this.width,
    required this.height,
  });

  Path _getStarPath(Offset p, double r) {
    Path path = Path();
    path.moveTo(p.dx, p.dy - r);
    // 使用二阶贝塞尔曲线向中心收缩，形成四个尖角
    path.quadraticBezierTo(p.dx, p.dy, p.dx - r, p.dy);
    path.quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r);
    path.quadraticBezierTo(p.dx, p.dy, p.dx + r, p.dy);
    path.quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // progress 为 0 时是白天，为 1 时是黑夜
    final double nightOffset = -height * (1 - progress); // 黑夜元素（星星）随进度从上方移入
    final double radius = height / 2;

    final Color bgColorDay = const Color.fromARGB(255, 69, 164, 222);
    final Color bgColorNight = const Color.fromARGB(255, 14, 22, 33);
    final Color thumbColorDay = const Color.fromARGB(255, 254, 230, 0);
    final Color thumbColorNight = const Color.fromARGB(255, 181, 213, 226);
    final Color craterColor = const Color.fromARGB(165, 0, 116, 135);
    final Color cloudColor1 = const Color.fromARGB(255, 246, 250, 255);
    final Color cloudColor2 = const Color.fromARGB(255, 145, 201, 236);
    final Color starColor = const Color.fromARGB(255, 255, 255, 255);

    final Color bgColor = Color.lerp(bgColorDay, bgColorNight, progress)!;
    final Color thumbColor = Color.lerp(thumbColorDay, thumbColorNight, progress)!;

    final RRect bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height),
      Radius.circular(radius),
    );
    final RRect bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height),
      Radius.circular(radius),
    );
    final Paint externalShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha:0.2) // 阴影颜色
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0); // 模糊效果

    // 绘制一个比背景稍微向下的圆角矩形作为阴影
    canvas.drawRRect(bgRRect.shift(const Offset(0, 2)), externalShadowPaint);
    canvas.clipRRect(bgRect);

    final Paint bgPaint = Paint()..color = bgColor..style = PaintingStyle.fill;
    canvas.drawRRect(bgRRect, bgPaint);
    canvas.drawRRect(bgRect, bgPaint);

    canvas.save();

    final double bR = height * 0.75;
    final Paint starPaint = Paint()..color = starColor.withValues(alpha:progress)..style = PaintingStyle.fill;
    final List<Offset> pStars = [
      Offset(width * 0.15, height * 0.28 + nightOffset), // index 0
      Offset(width * 0.13, height * 0.80 + nightOffset), // index 1
      Offset(width * 0.17, height * 0.70 + nightOffset), // index 2
      Offset(width * 0.25, height * 0.20 + nightOffset), // index 3
      Offset(width * 0.26, height * 0.45 + nightOffset), // index 4
      Offset(width * 0.26, height * 0.85 + nightOffset), // index 5
      Offset(width * 0.38, height * 0.50 + nightOffset), // index 6
      Offset(width * 0.43, height * 0.25 + nightOffset), // index 7
      Offset(width * 0.45, height * 0.75 + nightOffset), // index 8
      Offset(width * 0.50, height * 0.55 + nightOffset), // index 9
      Offset(width * 0.53, height * 0.30 + nightOffset), // index 10
    ];

    for (int i = 0; i < pStars.length; i++) {
      Offset p = pStars[i];
      if (i == 3) {
        // index 3 是四角星
        canvas.drawPath(_getStarPath(p, bR / 15), starPaint);
      } else if (i == 8) {
        // index 8 是四角星
        canvas.drawPath(_getStarPath(p, bR / 20), starPaint);
      } else if (i == 10) {
        // index 10 是大四角星
        canvas.drawPath(_getStarPath(p, bR / 10), starPaint);
      } else {
        double sR;
        sR = bR / 60;
        
        canvas.drawCircle(p, sR, starPaint);
      }
    }
    
    final double padding = height * 0.1;
    final double thumbRadius = radius - padding;

    if (progress < 1) {
      final Paint cloudPaint1 = Paint()..color = cloudColor1..style = PaintingStyle.fill;
      final Paint cloudPaint2 = Paint()..color = cloudColor2..style = PaintingStyle.fill;

      // 视差位移
      final double moveDistance = height; 
      final double offsetCloud1 = moveDistance * progress;
      final double offsetCloud2 = (moveDistance * 2.0) * progress; // 背景云两倍速

      // 控件中心 centerF 为基准点
      final double centerX = width / 2;
      final double centerY = height / 2;

      // 定义专用于云层计算的基准半径
      // 源码中 buttonR = switch_height * 0.75f;
      final double cloudBaseRadius = height * 0.75; 
      final double bR = cloudBaseRadius;

      // 绘制深色云层
      // 将 offsetCloud2 应用于 Y 轴，实现向下平滑切出
      final Offset b2 = Offset(centerX, centerY + offsetCloud2);
      canvas.drawCircle(Offset(b2.dx + bR * 1.4, b2.dy - bR * 0.1), bR / 1.5, cloudPaint2);
      canvas.drawCircle(Offset(b2.dx + bR * 0.9, b2.dy + bR * 0.1), bR * 0.4, cloudPaint2);
      canvas.drawCircle(Offset(b2.dx + bR * 0.5, b2.dy + bR * 0.5), bR * 0.6, cloudPaint2);
      canvas.drawCircle(Offset(b2.dx - bR * 0.2, b2.dy + bR * 0.6), bR * 0.4, cloudPaint2);
      canvas.drawCircle(Offset(b2.dx - bR, b2.dy + bR * 1.1), bR, cloudPaint2);

      // 绘制浅色云层
      // 将 offsetCloud1 应用于 Y 轴，实现向下平滑切出
      final Offset b1 = Offset(centerX, centerY + offsetCloud1);
      canvas.drawCircle(Offset(b1.dx + bR * 1.6, b1.dy + bR / 9), bR / 1.5, cloudPaint1);
      canvas.drawCircle(Offset(b1.dx + bR * 1.5, b1.dy + bR * 0.9), bR, cloudPaint1);
      canvas.drawCircle(Offset(b1.dx + bR * 0.7, b1.dy + bR * 0.6), bR * 0.4, cloudPaint1);
      canvas.drawCircle(Offset(b1.dx + bR * 0.5, b1.dy + bR * 1.1), bR * 0.75, cloudPaint1);
      canvas.drawCircle(Offset(b1.dx - bR * 0.2, b1.dy + bR * 0.8), bR * 0.4, cloudPaint1);
      canvas.drawCircle(Offset(b1.dx - bR, b1.dy + bR * 1.3), bR, cloudPaint1);
    }
    
    canvas.restore();

    final double thumbTravelDistance = width - 2 * radius;
    final double thumbCx = radius + thumbTravelDistance * progress;
    final double thumbCy = radius;

    final Paint haloPaint = Paint()
      ..color = Colors.white.withValues(alpha:0.1) // 对应源码约 25/255 的透明度
      ..style = PaintingStyle.fill;

    // 1. 最外层光圈 (1.4倍半径)
    canvas.drawCircle(Offset(thumbCx, thumbCy), bR * 1.4, haloPaint);
    // 2. 中间层光圈 (1.1倍半径)
    canvas.drawCircle(Offset(thumbCx, thumbCy), bR * 1.1, haloPaint);
    // 3. 最内层光圈 (0.8倍半径)
    canvas.drawCircle(Offset(thumbCx, thumbCy), bR * 0.8, haloPaint);

    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha:0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(Offset(thumbCx, thumbCy + 2), thumbRadius, shadowPaint);

    final Paint thumbPaint = Paint()..color = thumbColor..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(thumbCx, thumbCy), thumbRadius, thumbPaint);

    if (progress > 0) {
      final Paint craterPaint = Paint()
        ..color = craterColor.withValues(alpha:craterColor.a * progress)
        ..style = PaintingStyle.fill;
        final double craterOffset = thumbRadius * (1 - progress);

      canvas.save();
      canvas.clipRRect(bgRect);
      final Path clipPath = Path()..addOval(Rect.fromCircle(center: Offset(thumbCx, thumbCy), radius: thumbRadius));
      canvas.clipPath(clipPath);
      
      canvas.drawCircle(
        Offset(thumbCx - thumbRadius * 0.3 + craterOffset, thumbCy + thumbRadius * 0.2),
        thumbRadius * 0.25,
        craterPaint,
      );
      canvas.drawCircle(
        Offset(thumbCx + thumbRadius * 0.3 + craterOffset, thumbCy - thumbRadius * 0.3),
        thumbRadius * 0.2,
        craterPaint,
      );
      canvas.drawCircle(
        Offset(thumbCx + thumbRadius * 0.1 + craterOffset, thumbCy + thumbRadius * 0.4),
        thumbRadius * 0.15,
        craterPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(DayNightSwitchPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

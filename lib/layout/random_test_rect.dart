import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

/// 随机生成一些矩形来测试
class RandomTestRect {
  final _random = Random();
  final p = Paint()
    ..color = Colors.red
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;

  List<Rect> _getTestRect({
    required int length,
    required Offset start,
    required Offset end,
    required Function(Rect value) onRect,
  }) {
    final d = end.dx - start.dx;

    /// 这里宽度不重要，考虑高度即可
    final w = 20.0;
    double s = d - (w * length);
    if (s < 0) {
      s = 0;
    }
    final t = s / length;
    final List<Rect> list = [];
    for (var i = 1; i < length - 1; i++) {
      final h = _random.nextDouble() * 60;
      final rect =
          start.translate((i * (w + t)) + (w / 2), -h) &
          Size(
            w,
            h,
          );
      list.add(rect);
      onRect(rect);
    }
    return list;
  }

  List<Rect> test({
    required int length,
    required Offset start,
    required Offset end,
    required Canvas canvas,
  }) {
    final list = _getTestRect(
      length: length,
      start: start,
      end: end,
      onRect: (Rect value) {
        canvas.drawRect(value, p);
      },
    );

    return list;
  }
}

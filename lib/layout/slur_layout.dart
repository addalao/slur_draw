import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/layout/random_test_rect.dart';
import 'package:flutter_app/layout/sampling.dart';

class SlurLayout {
  static const _oValue = 100.0;
  late Path _path;
  bool _layouted = false;
  final _sampling = Sampling();
  late Offset _start;
  late Offset _end;

  /// 第一条曲线的控制点1
  late Offset _c1_1;

  /// 第一条曲线的控制点2
  late Offset _c1_2;

  /// 第二条曲线的控制点1
  late Offset _c2_1;

  /// 第二条曲线的控制点2
  late Offset _c2_2;

  /// 采样点
  late List<Offset> _samps;

  final _testRect = RandomTestRect();

  static final _paint = Paint()..style = PaintingStyle.fill;
  static final _debugPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.red
    ..strokeWidth = 3;
  static final _debugPaint2 = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.blue
    ..strokeWidth = 3;

  bool get isLayout {
    return _layouted;
  }

  layout({
    required Offset startOffset,
    required Offset endOffset,
    Color color = Colors.black,
  }) {
    _paint.color = color;
    _start = startOffset;
    _end = endOffset;
    _path = Path();

    /// 缩放比例
    final value = (endOffset.dx - startOffset.dx).abs() / _oValue;
    final gapX = 10.0 * value;
    final gapY = -10;
    // 第一条贝塞尔曲线的控制点
    double gap1Y = gapY * value;
    if (gap1Y < -80) {
      gap1Y = -80;
    }
    // 计算从start到end的向量
    final dx = endOffset.dx - startOffset.dx;
    final dy = endOffset.dy - startOffset.dy;
    final distance = sqrt(dx * dx + dy * dy);

    // 计算连线方向的单位向量
    final unitX = distance > 0 ? dx / distance : 1;
    final unitY = distance > 0 ? dy / distance : 0;

    // 计算垂直于连线的单位向量（左侧垂直）
    final perpX = -unitY;
    final perpY = unitX;

    // 第一条贝塞尔曲线的控制点
    _c1_1 = Offset(
      startOffset.dx + gapX * unitX + gap1Y * perpX,
      startOffset.dy + gapX * unitY + gap1Y * perpY,
    );
    _c1_2 = Offset(
      endOffset.dx - gapX * unitX + gap1Y * perpX,
      endOffset.dy - gapX * unitY + gap1Y * perpY,
    );
    double gap = (5 - (3 * (1 - value)));
    if (gap > 5) {
      gap = 5;
    }
    // 第二条贝塞尔曲线的控制点
    final double gap2Y = gap1Y - gap;
    _c2_1 = Offset(
      startOffset.dx + gapX * unitX + gap2Y * perpX,
      startOffset.dy + gapX * unitY + gap2Y * perpY,
    );
    _c2_2 = Offset(
      endOffset.dx - gapX * unitX + gap2Y * perpX,
      endOffset.dy - gapX * unitY + gap2Y * perpY,
    );
    _samps = _sampling.sampleCubicBezier(
      start: startOffset,
      end: endOffset,
      c1: _c2_1,
      c2: _c2_2,
    );

    // 从起点开始,绘制第一条曲线
    _path.moveTo(startOffset.dx, startOffset.dy);
    _path.cubicTo(_c1_1.dx, _c1_1.dy, _c1_2.dx, _c1_2.dy, endOffset.dx, endOffset.dy);

    // 从终点沿第二条曲线返回起点
    _path.cubicTo(_c2_2.dx, _c2_2.dy, _c2_1.dx, _c2_1.dy, startOffset.dx, startOffset.dy);

    // 关闭路径
    _path.close();
    _layouted = true;
  }

  List<Rect> draw({
    required Canvas canvas,
  }) {
    if (!_layouted) {
      throw "需要先执行 layout";
    }
    canvas.drawPath(_path, _paint);
    return _testRect.test(
      length: _samps.length,
      canvas: canvas,
      start: _start,
      end: _end,
    );
  }

  _drawText({
    required String text,
    required Offset offset,
    required Canvas canvas,
    bool up = false,
  }) {
    final textP = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.black,
          fontSize: 16,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textP.layout();
    Offset of = offset.translate(-textP.width / 2, 0);
    if (up) {
      of = of.translate(0, -textP.height);
    }
    textP.paint(
      canvas,
      of,
    );
  }

  drawDebugInfo({
    required Canvas canvas,
    required List<Rect> rs,
  }) {
    if (!kDebugMode) return;
    canvas.drawLine(_start, _c1_1, _paint);
    canvas.drawLine(_end, _c1_2, _paint);
    _drawText(text: "s1", offset: _start, canvas: canvas);
    _drawText(text: "s2", offset: _end, canvas: canvas);
    _drawText(
      text: "c1",
      offset: _c1_1,
      canvas: canvas,
      up: true,
    );
    _drawText(
      text: "c2",
      offset: _c1_2,
      canvas: canvas,
      up: true,
    );
    canvas.drawPoints(
      PointMode.points,
      _samps,
      _debugPaint,
    );

    if (_samps.length > 2) {
      for (var i = 1; i < _samps.length; i++) {
        final start = _samps[i - 1];
        final end = _samps[i];
        canvas.drawLine(start, end, _debugPaint);

        for (var element in rs) {
          _overlapLineAndRectTest(
            start: start,
            end: end,
            rect: element,
            canvas: canvas,
          );
        }
      }
    }
  }

  List<Offset> _overlapLineAndRectTest({
    required Offset start,
    required Offset end,
    required Rect rect,
    required Canvas canvas,
  }) {
    final p1 = overlap(
      line1Start: rect.topLeft,
      line1End: rect.bottomLeft,
      line2Statr: start,
      line2End: end,
    );
    final p2 = overlap(
      line1Start: rect.topLeft,
      line1End: rect.topRight,
      line2Statr: start,
      line2End: end,
    );
    final p3 = overlap(
      line1Start: rect.topRight,
      line1End: rect.bottomRight,
      line2Statr: start,
      line2End: end,
    );
    final p4 = overlap(
      line1Start: rect.bottomRight,
      line1End: rect.bottomLeft,
      line2Statr: start,
      line2End: end,
    );
    final List<Offset> list = [];
    if (p1 != null) {
      list.add(p1);
    }

    if (p2 != null) {
      list.add(p2);
    }
    if (p3 != null) {
      list.add(p3);
    }

    if (p4 != null) {
      list.add(p4);
    }

    canvas.drawPoints(PointMode.points, list, _debugPaint2);
    return list;
  }

  static const double _eps = 1e-6;

  /// 叉积 (OA x OB)
  double _cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;

  /// 向量减法
  Offset _sub(Offset a, Offset b) => Offset(a.dx - b.dx, a.dy - b.dy);

  /// 点是否在线段包围盒内
  // bool _inBox(Offset p, Offset a, Offset b) {
  //   return p.dx >= (a.dx < b.dx ? a.dx : b.dx) - _eps &&
  //          p.dx <= (a.dx > b.dx ? a.dx : b.dx) + _eps &&
  //          p.dy >= (a.dy < b.dy ? a.dy : b.dy) - _eps &&
  //          p.dy <= (a.dy > b.dy ? a.dy : b.dy) + _eps;
  // }

  // /// 方向判断
  // double _orient(Offset a, Offset b, Offset c) {
  //   return _cross(_sub(b, a), _sub(c, a));
  // }
  /// 返回的Offset 不是null代表重叠
  /// Offset本身就是重叠的地方
  Offset? overlap({
    required Offset line1Start,
    required Offset line1End,
    required Offset line2Statr, // 保持你原命名
    required Offset line2End,
  }) {
    final p = line1Start;
    final p2 = line1End;
    final q = line2Statr;
    final q2 = line2End;

    final r = _sub(p2, p);
    final s = _sub(q2, q);

    final rxs = _cross(r, s);
    final qpxr = _cross(_sub(q, p), r);

    // ===== 1️⃣ 共线情况 =====
    if (rxs.abs() < _eps && qpxr.abs() < _eps) {
      // 投影到 x 或 y 轴判断重叠
      double t0, t1;

      if (r.dx.abs() > r.dy.abs()) {
        t0 = (q.dx - p.dx) / (r.dx == 0 ? _eps : r.dx);
        t1 = (q2.dx - p.dx) / (r.dx == 0 ? _eps : r.dx);
      } else {
        t0 = (q.dy - p.dy) / (r.dy == 0 ? _eps : r.dy);
        t1 = (q2.dy - p.dy) / (r.dy == 0 ? _eps : r.dy);
      }

      if (t0 > t1) {
        final tmp = t0;
        t0 = t1;
        t1 = tmp;
      }

      final start = t0.clamp(0.0, 1.0);
      final end = t1.clamp(0.0, 1.0);

      if (start <= end) {
        // 返回重叠区间的起点
        return Offset(p.dx + r.dx * start, p.dy + r.dy * start);
      }
      return null;
    }

    // ===== 2️⃣ 平行但不共线 =====
    if (rxs.abs() < _eps) {
      return null;
    }

    // ===== 3️⃣ 计算交点参数 =====
    final t = _cross(_sub(q, p), s) / rxs;
    final u = _cross(_sub(q, p), r) / rxs;

    if (t >= -_eps && t <= 1 + _eps && u >= -_eps && u <= 1 + _eps) {
      // 线段相交
      return Offset(p.dx + t * r.dx, p.dy + t * r.dy);
    }

    return null;
  }
}

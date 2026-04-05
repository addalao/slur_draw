import 'dart:ui';

class Sampling {
  Offset _cubicBezierPoint(
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
    double t,
  ) {
    final u = 1 - t;
    final tt = t * t;
    final uu = u * u;
    final uuu = uu * u;
    final ttt = tt * t;

    return Offset(
      uuu * p0.dx + 3 * uu * t * p1.dx + 3 * u * tt * p2.dx + ttt * p3.dx,
      uuu * p0.dy + 3 * uu * t * p1.dy + 3 * u * tt * p2.dy + ttt * p3.dy,
    );
  }

  double _approximateCubicLength(
    Offset p0,
    Offset p1,
    Offset p2,
    Offset p3,
  ) {
    return (p0 - p1).distance + (p1 - p2).distance + (p2 - p3).distance;
  }

  int _computeSampleCount(double length) {
    const double step = 100.0; // 每 12px 一个点（可调）
    final count = (length / step).ceil();
    return count.clamp(3, 200); // 上限防止极端情况
  }

  /// 获取贝塞尔曲线采样点
  List<Offset> sampleCubicBezier({
    /// 开始点
    required Offset start,

    /// 结束点
    required Offset end,

    /// 控制点1
    required Offset c1,

    /// 控制点2
    required Offset c2,
  }) {
    final length = _approximateCubicLength(start, c1, c2, end);
    final count = _computeSampleCount(length);

    final points = <Offset>[];

    for (int i = 0; i <= count; i++) {
      final t = i / count;
      points.add(
        _cubicBezierPoint(start, c1, c2, end, t),
      );
    }

    return points;
  }
}

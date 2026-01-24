import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final sliderValue = ValueNotifier<double>(1);
  @override
  Widget build(BuildContext context) {
    double w = 100;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder(
              builder: (context, value, _) {
                final start = Offset(0, 200);
                // final offsetValue = -(1 - value) * w;
                final end = start.translate(w * value, 0);
                return CustomPaint(
                  painter: _TestP(
                    startOffset: start,
                    endOffset: end,
                    value: value,
                  ),
                );
              },
              valueListenable: sliderValue,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder(
              builder: (context, value, _) {
                return SizedBox(
                  height: 20,
                  width: double.infinity,
                  child: Slider(
                    max: 50,
                    min: .1,
                    value: value,
                    onChanged: (v) {
                      sliderValue.value = v;
                    },
                  ),
                );
              },
              valueListenable: sliderValue,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestP extends CustomPainter {
  final Offset startOffset;
  final Offset endOffset;
  final double value;
  _TestP({
    required this.startOffset,
    required this.endOffset,
    required this.value,
  });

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

  _drawSulr({required Canvas canvas}) {
    final p = Paint()
      ..color = const Color.fromRGBO(0, 0, 0, 1)
      ..style = PaintingStyle.fill;
    // 创建月牙形状的封闭路径
    final path = Path();

    final gapX = 10.0 * value;
    final gapY = -10;
    // 第一条贝塞尔曲线的控制点
    double gap1Y = gapY * value;
    if (gap1Y < -80) {
      gap1Y = -80;
    }
    final c1_1 = startOffset.translate(gapX, gap1Y);
    final c1_2 = endOffset.translate(-gapX, gap1Y);
    double gap = (5 - (3 * (1 - value)));
    if (gap > 5) {
      gap = 5;
    }
    // 第二条贝塞尔曲线的控制点
    final double gap2Y = gap1Y - gap;

    // final gap2Y = (-15.0 - 5) * value;

    final c2_1 = startOffset.translate(gapX, gap2Y);
    final c2_2 = endOffset.translate(-gapX, gap2Y);

    // 从起点开始,绘制第一条曲线
    path.moveTo(startOffset.dx, startOffset.dy);
    path.cubicTo(c1_1.dx, c1_1.dy, c1_2.dx, c1_2.dy, endOffset.dx, endOffset.dy);

    // 从终点沿第二条曲线返回起点
    path.cubicTo(c2_2.dx, c2_2.dy, c2_1.dx, c2_1.dy, startOffset.dx, startOffset.dy);

    // 关闭路径
    path.close();

    // 填充月牙形状
    canvas.drawPath(
      path,
      p,
    );
    _drawDebugInfo(
      canvas: canvas,
      start: startOffset,
      end: endOffset,
      c1: c1_1,
      c2: c1_2,
      p: p,
    );
  }

  _drawDebugInfo({
    required Canvas canvas,
    required Offset start,
    required Offset end,

    /// 第一个控制点
    required Offset c1,

    /// 第二个控制点
    required Offset c2,
    required Paint p,
  }) {
    if (!kDebugMode) return;
    canvas.drawLine(start, c1, p);
    canvas.drawLine(end, c2, p);
    _drawText(text: "s1", offset: start, canvas: canvas);
    _drawText(text: "s2", offset: end, canvas: canvas);
    _drawText(
      text: "c1",
      offset: c1,
      canvas: canvas,
      up: true,
    );
    _drawText(
      text: "c2",
      offset: c2,
      canvas: canvas,
      up: true,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawSulr(canvas: canvas);
  }

  @override
  bool shouldRepaint(covariant _TestP oldDelegate) {
    return true;
  }
}

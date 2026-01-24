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

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final w = 100.0;
    final start = Offset(100, 200);
    final end = start.translate(w, 0);
    return Scaffold(
      body: CustomPaint(
        painter: _TestP(
          startOffset: start,
          endOffset: end,
        ),
      ),
    );
  }
}

class _TestP extends CustomPainter {
  _TestP({
    required this.startOffset,
    required this.endOffset,
  });
  final Offset startOffset;
  final Offset endOffset;

  _drawText({
    required String text,
    required Offset offset,
    required Canvas canvas,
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
    textP.paint(
      canvas,
      offset.translate(-textP.width / 2, 0),
    );
  }

  _drawCubic({
    required Canvas canvas,
    required Offset start,
    required Offset end,
    double up = 0,
  }) {
    final gap = -15.0 - up;

    /// 控制点1
    final c1 = start.translate(10, gap);

    /// 控制点2
    final c2 = end.translate(-10, gap);

    final path = Path()
      ..moveTo(
        start.dx,
        start.dy,
      );
    path.cubicTo(
      c1.dx,
      c1.dy,
      c2.dx,
      c2.dy,
      end.dx,
      end.dy,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawCubic(
      canvas: canvas,
      start: startOffset,
      end: endOffset,
    );

    _drawCubic(
      canvas: canvas,
      start: startOffset,
      end: endOffset,
      up: 5,
    );
    // _drawText(
    //   text: "s1",
    //   offset: startOffset,
    //   canvas: canvas,
    // );
    // _drawText(
    //   text: "s2",
    //   offset: endOffset,
    //   canvas: canvas,
    // );
    // _drawText(
    //   text: "c1",
    //   offset: c1,
    //   canvas: canvas,
    // );
    // _drawText(
    //   text: "c2",
    //   offset: c2,
    //   canvas: canvas,
    // );
  }

  @override
  bool shouldRepaint(covariant _TestP oldDelegate) {
    return true;
  }
}

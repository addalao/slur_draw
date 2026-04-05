import 'package:flutter/material.dart';

import 'package:flutter_app/layout/slur_layout.dart';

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
                // final start = Offset(100, (1 - value) * testValue);
                final start = Offset(100, 200);

                // final offsetValue = -(1 - value) * w;
                final end = start.translate(w * value, -w * value);
                // final end = start.translate(w * value, 0);
                return CustomPaint(
                  painter: _TestP(
                    startOffset: start,
                    endOffset: end,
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
                    max: 100,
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
  final slurLayout = SlurLayout();
  _TestP({
    required this.startOffset,
    required this.endOffset,
  });

  //   final oStart = Offset(0, 200);
  //   late final oEnd = oStart.translate(100, 0);

  _drawSulr({required Canvas canvas}) {
    final rs = slurLayout.draw(
      canvas: canvas,
    );

    slurLayout.drawDebugInfo(
      canvas: canvas,
      rs: rs,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(2);
    if (!slurLayout.isLayout) {
      slurLayout.layout(
        startOffset: startOffset,
        endOffset: endOffset,
      );
    }
    _drawSulr(canvas: canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TestP oldDelegate) {
    final sx = oldDelegate.startOffset.dx != startOffset.dx;
    final sy = oldDelegate.startOffset.dy != startOffset.dy;
    final ex = oldDelegate.endOffset.dx != endOffset.dx;
    final ey = oldDelegate.endOffset.dy != endOffset.dy;
    final v = sx || sy || ex || ey;
    if (v) {
      slurLayout.layout(
        startOffset: startOffset,
        endOffset: endOffset,
      );
    }
    return v;
  }
}

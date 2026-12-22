import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network.dart';
import '../../core/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  late final Timer _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), () => context.go('/home'));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: ink,
        body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(size: Size(120, 120), painter: _Logo()),
          SizedBox(height: 16),
          Text('VYBE', style: TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
          Text('Your campus. Your events. Your moment.', style: TextStyle(color: Colors.white70)),
        ])),
      );
}

class _Logo extends CustomPainter {
  const _Logo();
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108;
    final line = Paint()
      ..color = marigold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(30 * s, 38 * s)
          ..lineTo(52 * s, 76 * s)
          ..lineTo(70 * s, 46 * s),
        line);
    canvas.drawCircle(Offset(79 * s, 31 * s), 8 * s, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Logo old) => false;
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('VYBE')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            health.when(
              skipLoadingOnRefresh: false,
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text(
                  'Cannot reach the server. Check that the backend is running and the API address is correct.',
                  textAlign: TextAlign.center),
              data: (message) => Text(message),
            ),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: () => ref.invalidate(healthProvider),
                child: const Text('Test connection')),
          ]),
        ),
      ),
    );
  }
}

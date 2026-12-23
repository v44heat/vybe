import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../authentication.dart';
import '../../core/theme.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return Scaffold(
        backgroundColor: ink,
        body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CustomPaint(size: Size(120, 120), painter: _Logo()),
          const SizedBox(height: 16),
          const Text('VYBE', style: TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
          const Text('Your campus. Your events. Your moment.', style: TextStyle(color: Colors.white70)),
          if (auth.hasError && !auth.isLoading) ...[
            const SizedBox(height: 24),
            const Text('Cannot reach the server.', style: TextStyle(color: Colors.white)),
            TextButton(
                onPressed: () => ref.invalidate(authProvider),
                child: const Text('Try again', style: TextStyle(color: marigold))),
          ],
        ])),
      );
  }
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
    final user = ref.watch(authProvider).value;
    final title = switch (user?.role) {
      'ADMIN' => 'Admin dashboard',
      'ORGANIZER' => 'Organizer dashboard',
      _ => 'Student dashboard',
    };
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: [
        IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout()),
      ]),
      body: Center(child: Text('Welcome, ${user?.name ?? ''}')),
    );
  }
}

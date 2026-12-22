import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'features/home/screens.dart';

final routerProvider = Provider((ref) => GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ]));

class VybeApp extends ConsumerWidget {
  const VybeApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
      title: 'VYBE', theme: vybeTheme, routerConfig: ref.watch(routerProvider));
}

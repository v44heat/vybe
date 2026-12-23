import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'features/authentication.dart';
import 'features/home/screens.dart';

final routerProvider = Provider((ref) {
  final changes = ValueNotifier(0);
  ref.listen(authProvider, (_, __) => changes.value++);
  ref.onDispose(changes.dispose);

  return GoRouter(
    refreshListenable: changes,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final path = state.matchedLocation;
      if (auth.isLoading || auth.hasError) return path == '/' ? null : '/';
      final user = auth.value;
      if (user == null) {
        final public = path == '/login' || path == '/forgot' || path.startsWith('/register/');
        return public ? null : '/login';
      }
      final home = '/${user.role.toLowerCase()}';
      return path == home ? null : home;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const AuthScreen('login')),
      for (final kind in ['student', 'organizer'])
        GoRoute(path: '/register/$kind', builder: (_, __) => AuthScreen(kind)),
      GoRoute(
          path: '/forgot',
          builder: (_, __) => Scaffold(
              appBar: AppBar(title: const Text('Forgot password')),
              body: const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Password reset by email is not available yet. Contact your VYBE administrator.')))),
      for (final role in ['student', 'organizer', 'admin'])
        GoRoute(path: '/$role', builder: (_, __) => const HomeScreen()),
    ],
  );
});

class VybeApp extends ConsumerWidget {
  const VybeApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
      title: 'VYBE', theme: vybeTheme, routerConfig: ref.watch(routerProvider));
}

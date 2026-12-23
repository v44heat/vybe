import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/network.dart';

class User {
  User(Map<String, dynamic> json)
      : name = json['full_name'] as String,
        role = json['role'] as String;
  final String name, role;
}

class AuthController extends AsyncNotifier<User?> {
  Dio get _dio => ref.read(dioProvider);

  @override
  Future<User?> build() async {
    final storage = ref.read(storageProvider);
    final dio = _dio;
    final interceptor = InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await storage.read(key: 'token');
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }, onError: (error, handler) async {
      // An expired or revoked token ends the session
      if (error.response?.statusCode == 401 &&
          error.requestOptions.headers.containsKey('Authorization')) {
        await storage.delete(key: 'token');
        state = const AsyncData(null);
      }
      handler.next(error);
    });
    dio.interceptors.add(interceptor);
    ref.onDispose(() => dio.interceptors.remove(interceptor));

    if (await storage.read(key: 'token') == null) return null;
    try {
      final res = await dio.get('/auth/me');
      return User(res.data['data']);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      rethrow;
    }
  }

  Future<void> submit(String path, Map<String, String> body) async {
    final res = await _dio.post('/auth/$path', data: body);
    await ref.read(storageProvider).write(key: 'token', value: res.data['data']['token']);
    state = AsyncData(User(res.data['data']['user']));
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException {
      // Still sign out on this phone if the server is unreachable
    }
    await ref.read(storageProvider).delete(key: 'token');
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthController, User?>(AuthController.new);

/// mode: login, student or organizer
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen(this.mode, {super.key});
  final String mode;
  @override
  ConsumerState<AuthScreen> createState() => _AuthState();
}

class _AuthState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _values = <String, TextEditingController>{};
  bool _busy = false;
  String? _error;

  bool get _login => widget.mode == 'login';

  @override
  void dispose() {
    for (final c in _values.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(String key, String label, {bool secret = false, TextInputType? type}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: _values.putIfAbsent(key, TextEditingController.new),
          obscureText: secret,
          keyboardType: type,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: (v) {
            final value = v ?? '';
            if (value.trim().isEmpty) return 'Enter your ${label.toLowerCase()}';
            if (key == 'email' && !value.contains('@')) return 'Enter a valid email address';
            if (key == 'password' && !_login &&
                (value.length < 8 || !RegExp(r'(?=.*[A-Za-z])(?=.*\d)').hasMatch(value))) {
              return 'Use 8+ characters with a letter and a number';
            }
            if (key == 'confirm' && value != _values['password']!.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
      );

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final body = {for (final e in _values.entries) if (e.key != 'confirm') e.key: e.value.text};
    try {
      await ref.read(authProvider.notifier)
          .submit(_login ? 'login' : 'register/${widget.mode}', body);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (mounted) {
        setState(() => _error = data is Map
            ? data['message'] as String
            : 'Cannot reach the server. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_login ? 'Log in to VYBE' : 'Create ${widget.mode} account')),
        body: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              if (!_login) _field('fullName', 'Full name'),
              if (widget.mode == 'student') _field('studentId', 'Student ID'),
              _field('email', widget.mode == 'student' ? 'University email' : 'Email',
                  type: TextInputType.emailAddress),
              if (!_login) _field('phone', 'Phone number', type: TextInputType.phone),
              if (widget.mode == 'organizer') _field('organization', 'Organization or department'),
              _field('password', 'Password', secret: true),
              if (!_login) _field('confirm', 'Confirm password', secret: true),
              if (_error != null)
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const CircularProgressIndicator()
                      : Text(_login ? 'Log in' : 'Create account')),
              if (_login) ...[
                TextButton(onPressed: () => context.push('/register/student'), child: const Text('Register as a student')),
                TextButton(onPressed: () => context.push('/register/organizer'), child: const Text('Register as an organizer')),
                TextButton(onPressed: () => context.push('/forgot'), child: const Text('Forgot password?')),
              ],
            ]),
          ),
        ),
      );
}

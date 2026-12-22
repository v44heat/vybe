import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  ErrorWidget.builder = (_) => const Material(
      child: Center(child: Text('This screen could not load. Restart VYBE.')));
  runApp(ProviderScope(retry: (_, __) => null, child: const VybeApp()));
}

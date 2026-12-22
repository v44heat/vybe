import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const apiBaseUrl = String.fromEnvironment('API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api');

final storageProvider = Provider((_) => const FlutterSecureStorage());

final dioProvider = Provider((_) => Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8))));

final healthProvider = FutureProvider.autoDispose((ref) async {
  await ref.watch(dioProvider).get('/health');
  return 'Connected to VYBE';
});

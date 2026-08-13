import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/configuration/app_config_provider.dart';
import '../storage/storage_provider.dart';
import 'api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient(baseUrl: config.apiBaseUrl, tokenStorage: tokenStorage);
});

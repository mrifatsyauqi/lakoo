import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/supabase_theme_repository.dart';
import '../domain/theme_repository.dart';
import 'theme_service.dart';

final themeRepositoryProvider = Provider<ThemeRepository>((ref) {
  return SupabaseThemeRepository();
});

final themeServiceProvider = Provider<ThemeService>((ref) {
  return ThemeService(ref.watch(themeRepositoryProvider));
});

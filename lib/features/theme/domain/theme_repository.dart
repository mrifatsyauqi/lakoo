import '../../../core/error/result.dart';
import 'entities/theme.dart';
import 'entities/theme_preset.dart';

/// Backs `ThemeService`. Phase 2 scope is theme-preset-foundation only:
/// listing presets for the onboarding "choose theme" step and reading the
/// store's assigned theme -- the full theme customizer is out of scope.
abstract interface class ThemeRepository {
  Future<Result<List<ThemePreset>>> listPresets();

  Future<Result<StoreTheme?>> currentTheme();
}

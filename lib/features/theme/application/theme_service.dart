import '../../../core/error/result.dart';
import '../domain/entities/theme.dart';
import '../domain/entities/theme_preset.dart';
import '../domain/theme_repository.dart';

/// `ThemeService` -- read-oriented application-layer facade over
/// [ThemeRepository]. Phase 2 is theme-preset-foundation only: listing
/// presets for the onboarding "choose theme" step and reading the store's
/// assigned theme -- the full theme customizer is a later phase.
class ThemeService {
  ThemeService(this._repository);

  final ThemeRepository _repository;

  Future<Result<List<ThemePreset>>> listPresets() => _repository.listPresets();

  Future<Result<StoreTheme?>> currentTheme() => _repository.currentTheme();
}

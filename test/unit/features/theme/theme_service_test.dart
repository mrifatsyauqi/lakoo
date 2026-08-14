import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/result.dart';
import 'package:laqoo/features/theme/application/theme_service.dart';
import 'package:laqoo/features/theme/domain/entities/theme.dart';
import 'package:laqoo/features/theme/domain/entities/theme_preset.dart';
import 'package:laqoo/features/theme/domain/theme_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockThemeRepository extends Mock implements ThemeRepository {}

void main() {
  late _MockThemeRepository repository;
  late ThemeService service;

  setUp(() {
    repository = _MockThemeRepository();
    service = ThemeService(repository);
  });

  test(
      'listPresets should return the presets from the repository, never a '
      'hardcoded list', () async {
    const presets = [
      ThemePreset(
          id: 'preset-1', slug: 'minimal', name: 'Minimal', defaultConfig: {}),
      ThemePreset(
          id: 'preset-2', slug: 'fashion', name: 'Fashion', defaultConfig: {}),
    ];
    when(() => repository.listPresets())
        .thenAnswer((_) async => const Result.success(presets));

    final result = await service.listPresets();

    expect(result.valueOrNull, presets);
  });

  test('currentTheme should return null when the store has no theme yet',
      () async {
    when(() => repository.currentTheme())
        .thenAnswer((_) async => const Result.success(null));

    final result = await service.currentTheme();

    expect(result.valueOrNull, isNull);
  });

  test('currentTheme should return the store theme from the repository',
      () async {
    const theme = StoreTheme(
      id: 'theme-1',
      storeId: 'store-1',
      presetId: 'preset-1',
      name: 'Budi Fashion Theme',
      status: ThemeStatus.published,
      currentVersionId: 'version-1',
    );
    when(() => repository.currentTheme())
        .thenAnswer((_) async => const Result.success(theme));

    final result = await service.currentTheme();

    expect(result.valueOrNull, theme);
  });
}

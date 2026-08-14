import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/result.dart';
import 'package:laqoo/features/store/application/store_defaults_service.dart';
import 'package:laqoo/features/store/domain/entities/menu.dart';
import 'package:laqoo/features/store/domain/store_defaults_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockStoreDefaultsRepository extends Mock
    implements StoreDefaultsRepository {}

void main() {
  late _MockStoreDefaultsRepository repository;
  late StoreDefaultsService service;

  setUp(() {
    repository = _MockStoreDefaultsRepository();
    service = StoreDefaultsService(repository);
  });

  test('currentMainMenu should return the provisioned default menu', () async {
    const menu = Menu(
      id: 'menu-1',
      storeId: 'store-1',
      name: 'Main Menu',
      location: 'main',
      items: [
        MenuItem(
            id: 'item-1',
            menuId: 'menu-1',
            label: 'Home',
            sortOrder: 0,
            url: '/'),
      ],
    );
    when(() => repository.currentMainMenu())
        .thenAnswer((_) async => const Result.success(menu));

    final result = await service.currentMainMenu();

    expect(result.valueOrNull, menu);
  });

  test('currentMainMenu should return null when no menu has been provisioned',
      () async {
    when(() => repository.currentMainMenu())
        .thenAnswer((_) async => const Result.success(null));

    final result = await service.currentMainMenu();

    expect(result.valueOrNull, isNull);
  });
}

import '../../../core/error/result.dart';
import 'entities/menu.dart';

/// Store-defaults access (default navigation menu and other provisioned
/// starter content), backing `StoreDefaultsService`
/// (MERCHANT_ONBOARDING_LAKOO_v2.0.md).
abstract interface class StoreDefaultsRepository {
  Future<Result<Menu?>> currentMainMenu();
}

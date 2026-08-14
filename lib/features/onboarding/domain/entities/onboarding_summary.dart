import 'package:equatable/equatable.dart';

import '../../../store/domain/entities/menu.dart';
import '../../../store/domain/entities/store.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../tenant/domain/entities/membership.dart';
import '../../../tenant/domain/entities/tenant.dart';
import '../../../theme/domain/entities/theme.dart';

/// Consolidated post-provisioning read, assembled by
/// `MerchantOnboardingService.loadSummary()` from the tenant/membership/
/// store/subscription/theme/store-defaults services, for the "StoreReady"
/// confirmation screen.
class OnboardingSummary extends Equatable {
  const OnboardingSummary({
    this.tenant,
    this.memberships = const [],
    this.store,
    this.subscription,
    this.theme,
    this.mainMenu,
  });

  final Tenant? tenant;
  final List<Membership> memberships;
  final Store? store;
  final Subscription? subscription;
  final StoreTheme? theme;
  final Menu? mainMenu;

  @override
  List<Object?> get props =>
      [tenant, memberships, store, subscription, theme, mainMenu];
}

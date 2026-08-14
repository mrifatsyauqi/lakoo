import 'package:equatable/equatable.dart';

/// Pre-authentication, public storefront context resolved from a hostname,
/// per ARCHITECTURE_LAAQO_v2.0.md SS16 and the Store Resolver contract in
/// API_SPEC_LAAQO_v2.0.md ("Resolve Store by Host"). Carries only fields
/// safe to expose to anonymous customers -- never conflate with the
/// authenticated `TenantContext` (see [Store] / tenant feature).
class StoreContext extends Equatable {
  const StoreContext({
    required this.storeId,
    required this.storeName,
    required this.domain,
    required this.subscriptionStatus,
    this.themeVersionId,
    this.settings = const {},
    this.featureFlags = const {},
  });

  final String storeId;
  final String storeName;
  final String domain;
  final String subscriptionStatus;
  final String? themeVersionId;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> featureFlags;

  @override
  List<Object?> get props => [
        storeId,
        storeName,
        domain,
        subscriptionStatus,
        themeVersionId,
        settings,
        featureFlags,
      ];
}

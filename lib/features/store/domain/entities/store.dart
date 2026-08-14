import 'package:equatable/equatable.dart';

/// Storefront/business boundary owned by a tenant, mirroring the `stores`
/// table (DATABASE_SCHEMA_LAKOO_v2.0.md SS8). MVP policy is
/// `1 Tenant = 1 Store`, but the schema remains multi-store ready.
class Store extends Equatable {
  const Store({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.slug,
    required this.currency,
    required this.timezone,
    required this.status,
    this.description,
    this.logoUrl,
    this.whatsappNumber,
  });

  final String id;
  final String tenantId;
  final String name;
  final String slug;
  final String currency;
  final String timezone;
  final StoreStatus status;
  final String? description;
  final String? logoUrl;
  final String? whatsappNumber;

  @override
  List<Object?> get props => [
        id,
        tenantId,
        name,
        slug,
        currency,
        timezone,
        status,
        description,
        logoUrl,
        whatsappNumber,
      ];
}

enum StoreStatus { active, suspended, pending }

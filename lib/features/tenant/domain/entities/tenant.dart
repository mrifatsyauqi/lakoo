import 'package:equatable/equatable.dart';

/// SaaS customer/business boundary, mirroring the `tenants` table
/// (DATABASE_SCHEMA_LAKOO_v2.0.md SS7). This is the primary tenant
/// isolation boundary -- never conflate with [Store].
class Tenant extends Equatable {
  const Tenant({
    required this.id,
    required this.name,
    required this.slug,
    required this.status,
  });

  final String id;
  final String name;
  final String slug;
  final TenantStatus status;

  @override
  List<Object?> get props => [id, name, slug, status];
}

enum TenantStatus { active, suspended, pending }

import 'package:equatable/equatable.dart';

/// A domain bound to a store, mirroring the `domains` table
/// (DATABASE_SCHEMA_LAAQO_v2.0.md SS46). Every store has exactly one
/// [DomainType.subdomain] row provisioned automatically during onboarding;
/// [DomainType.customDomain] rows are optional and added later.
class StoreDomain extends Equatable {
  const StoreDomain({
    required this.id,
    required this.storeId,
    required this.domain,
    required this.type,
    required this.verificationStatus,
    required this.isPrimary,
  });

  final String id;
  final String storeId;
  final String domain;
  final DomainType type;
  final DomainVerificationStatus verificationStatus;
  final bool isPrimary;

  @override
  List<Object?> get props =>
      [id, storeId, domain, type, verificationStatus, isPrimary];
}

/// Canonical lowercase values, identical across database, API payloads, and
/// this enum (BLUEPRINT_LAAQO_v2.0.md SS41).
enum DomainType { subdomain, customDomain }

enum DomainVerificationStatus { pending, verified, failed }

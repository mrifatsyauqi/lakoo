import 'package:equatable/equatable.dart';

/// Controls a user's access to a [Tenant], mirroring the `memberships`
/// table (DATABASE_SCHEMA_LAKOO_v2.0.md SS9).
class Membership extends Equatable {
  const Membership({
    required this.id,
    required this.tenantId,
    required this.userId,
    required this.role,
    required this.status,
  });

  final String id;
  final String tenantId;
  final String userId;
  final MembershipRole role;
  final MembershipStatus status;

  @override
  List<Object?> get props => [id, tenantId, userId, role, status];
}

enum MembershipRole { owner, admin, staff }

enum MembershipStatus { active, invited, suspended }

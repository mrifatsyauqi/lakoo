import 'package:equatable/equatable.dart';

/// Authenticated identity, mirroring the `users` table
/// (DATABASE_SCHEMA_LAAQO_v2.0.md SS6). Does not carry role/membership --
/// that is resolved separately once a tenant/store context exists
/// (BLUEPRINT_LAAQO_v2.0.md SS4).
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    this.email,
    this.phone,
    this.fullName,
  });

  final String id;
  final String? email;
  final String? phone;
  final String? fullName;

  @override
  List<Object?> get props => [id, email, phone, fullName];
}

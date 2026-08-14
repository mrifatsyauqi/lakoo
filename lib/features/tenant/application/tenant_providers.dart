import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/supabase_tenant_repository.dart';
import '../domain/tenant_repository.dart';
import 'membership_service.dart';
import 'tenant_service.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return SupabaseTenantRepository();
});

final tenantServiceProvider = Provider<TenantService>((ref) {
  return TenantService(ref.watch(tenantRepositoryProvider));
});

final membershipServiceProvider = Provider<MembershipService>((ref) {
  return MembershipService(ref.watch(tenantRepositoryProvider));
});

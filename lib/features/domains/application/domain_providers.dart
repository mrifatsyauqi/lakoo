import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/supabase_domain_repository.dart';
import '../domain/domain_repository.dart';
import 'domain_service.dart';

final domainRepositoryProvider = Provider<DomainRepository>((ref) {
  return SupabaseDomainRepository();
});

final domainServiceProvider = Provider<DomainService>((ref) {
  return DomainService(ref.watch(domainRepositoryProvider));
});

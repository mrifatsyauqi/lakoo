import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../core/error/result.dart';
import '../../../core/networking/supabase_error_mapper.dart';
import '../domain/entities/onboarding_result.dart';
import '../domain/onboarding_repository.dart';

/// [OnboardingRepository] backed by the `provision_merchant_onboarding`
/// Postgres RPC function
/// (`supabase/migrations/20260814000001_phase2_tenant_store_foundation.sql`),
/// which performs the entire tenant/membership/store/subscription/theme/
/// domain/menu insert sequence atomically as a single `SECURITY DEFINER`
/// transaction -- solving the RLS bootstrap problem for a brand-new user
/// who has no membership yet to authorize their own first rows.
class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<Result<OnboardingResult>> provisionMerchant({
    required String idempotencyKey,
    required String storeName,
    required String storeSlug,
    required String subdomain,
    required String platformDomain,
    String? themePresetSlug,
    String? planSlug,
  }) async {
    try {
      final result = await _client
          .rpc<Map<String, dynamic>>('provision_merchant_onboarding', params: {
        'p_idempotency_key': idempotencyKey,
        'p_store_name': storeName,
        'p_store_slug': storeSlug,
        'p_subdomain': subdomain,
        'p_platform_domain': platformDomain,
        'p_theme_preset_slug': themePresetSlug ?? 'minimal',
        'p_plan_slug': planSlug ?? 'starter',
      });
      return Result.success(_toOnboardingResult(result));
    } catch (e) {
      return Result.failure(mapSupabaseError(e,
          fallbackMessage: 'Gagal membuat toko. Coba lagi.'));
    }
  }

  OnboardingResult _toOnboardingResult(Map<String, dynamic> map) =>
      OnboardingResult(
        tenantId: map['tenant_id'] as String,
        storeId: map['store_id'] as String,
        domain: map['domain'] as String,
        role: map['role'] as String,
        onboardingStatus: map['onboarding_status'] as String,
        themeId: map['theme_id'] as String?,
        subscriptionId: map['subscription_id'] as String?,
      );
}

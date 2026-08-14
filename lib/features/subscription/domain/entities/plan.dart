import 'package:equatable/equatable.dart';

/// Platform-level (not tenant-owned) subscription plan, mirroring the
/// `plans` table (DATABASE_SCHEMA_LAKOO_v2.0.md SS47). Referenced by
/// `slug`, never by a hardcoded id.
class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.name,
    required this.slug,
    required this.priceMonthly,
    required this.priceYearly,
    required this.currency,
  });

  final String id;
  final String name;
  final String slug;
  final double priceMonthly;
  final double priceYearly;
  final String currency;

  @override
  List<Object?> get props =>
      [id, name, slug, priceMonthly, priceYearly, currency];
}

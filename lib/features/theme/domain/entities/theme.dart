import 'package:equatable/equatable.dart';

/// The active theme assignment for a store, mirroring the `themes` table
/// (DATABASE_SCHEMA_LAQOO_v2.0.md SS41). One active theme per store (MVP).
class StoreTheme extends Equatable {
  const StoreTheme({
    required this.id,
    required this.storeId,
    required this.presetId,
    required this.name,
    required this.status,
    this.currentVersionId,
  });

  final String id;
  final String storeId;
  final String presetId;
  final String name;
  final ThemeStatus status;
  final String? currentVersionId;

  @override
  List<Object?> get props =>
      [id, storeId, presetId, name, status, currentVersionId];
}

enum ThemeStatus { draft, published, archived }

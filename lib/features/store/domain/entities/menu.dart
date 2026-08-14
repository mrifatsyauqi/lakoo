import 'package:equatable/equatable.dart';

/// Store-defaults navigation menu, mirroring the `menus`/`menu_items`
/// tables (DATABASE_SCHEMA_LAKOO_v2.0.md SS45). Provisioned with a default
/// "Main Menu" during onboarding.
class Menu extends Equatable {
  const Menu({
    required this.id,
    required this.storeId,
    required this.name,
    required this.location,
    this.items = const [],
  });

  final String id;
  final String storeId;
  final String name;
  final String location;
  final List<MenuItem> items;

  @override
  List<Object?> get props => [id, storeId, name, location, items];
}

class MenuItem extends Equatable {
  const MenuItem({
    required this.id,
    required this.menuId,
    required this.label,
    required this.sortOrder,
    this.url,
  });

  final String id;
  final String menuId;
  final String label;
  final int sortOrder;
  final String? url;

  @override
  List<Object?> get props => [id, menuId, label, sortOrder, url];
}

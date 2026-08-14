import 'package:flutter/widgets.dart';

/// Corner-radius scale, per THEME_SYSTEM_LAQOO_v2.0.md SS9 layout tokens.
abstract final class LaqooRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

import 'package:flutter/widgets.dart';

/// Responsive breakpoints, per PROMPT_02B SS10 ("use a consistent strategy
/// ... do not scatter arbitrary breakpoint values throughout widgets") and
/// LAQOO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS3/SS15 reference targets
/// (390x844 mobile, 768x1024 tablet, 1440x900 desktop).
abstract final class LaqooBreakpoints {
  /// Below this width: mobile layout.
  static const double tablet = 600;

  /// Below this width (and >= [tablet]): tablet layout. At or above: desktop.
  static const double desktop = 1024;
}

enum ScreenSize { mobile, tablet, desktop }

extension ResponsiveContext on BuildContext {
  ScreenSize get screenSize {
    final width = MediaQuery.sizeOf(this).width;
    if (width >= LaqooBreakpoints.desktop) return ScreenSize.desktop;
    if (width >= LaqooBreakpoints.tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  bool get isMobile => screenSize == ScreenSize.mobile;
  bool get isTablet => screenSize == ScreenSize.tablet;
  bool get isDesktop => screenSize == ScreenSize.desktop;
}

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Sets the test surface to a logical-pixel size (devicePixelRatio pinned
/// to 1.0, since [WidgetTester.binding]'s `setSurfaceSize` operates in
/// physical pixels and would otherwise be scaled by the test binding's
/// default devicePixelRatio, silently landing every "desktop" test back in
/// the mobile breakpoint). Reference targets per
/// LAAQO_PHASE_2_UI_UX_DESIGN_BRIEF_v1.0.md SS3/SS15: 390x844 (mobile),
/// 768x1024 (tablet), 1440x900 (desktop).
void setTestViewportSize(WidgetTester tester, Size logicalSize) {
  tester.view.physicalSize = logicalSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const mobileViewport = Size(390, 844);
const tabletViewport = Size(768, 1024);
const desktopViewport = Size(1440, 900);

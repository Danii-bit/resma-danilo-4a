import 'package:flutter/widgets.dart';

import 'platform_motion_stub.dart'
    if (dart.library.js_interop) 'platform_motion_web.dart'
    as platform;

/// Whether motion should be kept still for this build.
///
/// On Android and iOS the operating system reports its reduction setting
/// through [MediaQuery.disableAnimations]. Flutter's web engine does not expose
/// the browser's `prefers-reduced-motion` media query there, so the web build
/// reads that query directly. Both signals are combined so an in-app override
/// or a desktop accessibility setting is never ignored.
bool prefersReducedMotion(BuildContext context) =>
    (MediaQuery.maybeOf(context)?.disableAnimations ?? false) ||
    platform.platformPrefersReducedMotion();

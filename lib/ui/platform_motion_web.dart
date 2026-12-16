import 'dart:js_interop';

/// The browser's own `prefers-reduced-motion` setting.
///
/// Flutter's web engine currently only forwards high-contrast accessibility
/// features to Dart, so this query is the reliable web equivalent of the
/// `disableAnimations` flag used on phones.
bool platformPrefersReducedMotion() =>
    _window.matchMedia('(prefers-reduced-motion: reduce)').matches;

@JS('window')
external _Window get _window;

extension type _Window(JSObject _) implements JSObject {
  external _MediaQueryList matchMedia(String query);
}

extension type _MediaQueryList(JSObject _) implements JSObject {
  external bool get matches;
}

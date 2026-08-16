// This file is only ever compiled in on web builds -- see
// browser_url_cleaner.dart's conditional export
// (`if (dart.library.html) 'browser_url_cleaner_web.dart'`); the stub
// implementation is used everywhere else (including `flutter test`, which
// runs on the Dart VM, not web).
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Strips query parameters from the real (pre-hash) browser URL, without
/// touching the hash portion GoRouter owns, and without a page reload.
///
/// Called once by [AuthCallbackErrorPage] after it renders. Without this,
/// the Supabase confirmation-link error (e.g. `?error=access_denied&...`)
/// would stay in `Uri.base` for the lifetime of the page, and
/// `authCallbackRedirect` would keep redirecting the user back to the
/// callback page every time they try to navigate elsewhere (Login,
/// Register, ...).
void clearBrowserQueryParameters() {
  final uri = Uri.parse(html.window.location.href);
  if (uri.queryParameters.isEmpty) return;

  final cleaned = Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: uri.path,
    fragment: uri.fragment,
  ).toString();

  html.window.history.replaceState(null, '', cleaned);
}

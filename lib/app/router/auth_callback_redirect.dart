import 'app_router.dart';

/// Pure redirect-decision helper, kept separate from [goRouterProvider]'s
/// `redirect:` closure so it is unit-testable without needing to fake
/// `Uri.base` (the closure calls this with the real `Uri.base` and
/// `state.uri`).
///
/// Supabase Auth appends confirmation-link errors as plain query
/// parameters on the page's real (pre-hash) URL -- e.g.
/// `?error=access_denied&error_code=otp_expired&error_description=...`.
/// This app uses Flutter Web's default hash URL strategy (no
/// `usePathUrlStrategy()` call anywhere), so GoRouter's own `state.uri`
/// never sees that -- it only parses whatever follows `#`. Left
/// unhandled, the error is silently lost and the user lands on whatever
/// the normal auth/onboarding redirect resolves to, or -- on the raw
/// `https://host/?error=...` URL Supabase actually produces -- there is
/// no `#` at all, so this is the *only* place in the app that ever sees
/// it.
///
/// Also defensively checks the hash-portion query, in case a future
/// Supabase flow ever places the error there instead (`#error=...`)
/// rather than on the bare URL.
String? authCallbackRedirect({
  required Uri baseUri,
  required Uri hashUri,
  required String matchedLocation,
}) {
  // Already on the callback page -- do not redirect again. Without this
  // guard, `baseUri` (the real browser URL) keeps the error query string
  // for as long as the page lives, which would otherwise re-trigger this
  // redirect forever.
  if (matchedLocation == AppRoutes.authCallback) return null;

  final params = baseUri.queryParameters.containsKey('error')
      ? baseUri.queryParameters
      : hashUri.queryParameters;

  if (!params.containsKey('error')) return null;

  return Uri(path: AppRoutes.authCallback, queryParameters: params).toString();
}

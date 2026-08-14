/// Converts free text into a URL/subdomain-safe slug: lowercase,
/// alphanumeric, single hyphens, no leading/trailing hyphen.
///
/// Used both for `stores.slug`/`tenants.slug` (business identifier) and as
/// a starting suggestion for the onboarding subdomain -- the merchant may
/// still edit the subdomain separately (PROMPT_02 "ChooseURL" step).
String slugify(String input) {
  final lower = input.trim().toLowerCase();
  final replaced = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  return replaced.replaceAll(RegExp(r'^-+|-+$'), '');
}

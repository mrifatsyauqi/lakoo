/// Deployment environment, per ARCHITECTURE_LAQOO_v2.0.md SS43.
enum Environment {
  development,
  staging,
  production;

  static Environment fromName(String name) {
    return Environment.values.firstWhere(
      (env) => env.name == name,
      orElse: () => Environment.development,
    );
  }

  bool get isProduction => this == Environment.production;
}

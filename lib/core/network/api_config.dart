class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get hasApi => baseUrl.isNotEmpty;

  const ApiConfig._();
}

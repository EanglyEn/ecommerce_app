class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ecommerce-backend-api.onrender.com',
  );

  const ApiConfig._();
}

// Единая конфигурация сетевого слоя.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ApiConfig {
  final String baseUrl;
  final Duration timeout;
  final Map<String, String> headers;

  const ApiConfig({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 15),
    this.headers = const {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    },
  });
}

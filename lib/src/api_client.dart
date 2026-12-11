// Абстракция HTTP-клиента, независимая от пакета http.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
abstract interface class ApiClient {
  /// Выполняет [method] по [path], отправляет [body], разбирает ответ [parse].
  Future<T> request<T>(String method, String path, T Function(Object?) parse,
      {Map<String, dynamic>? body});

  /// Сохраняет токен для следующих запросов или очищает его при null.
  void setToken(String? token);

  /// Освобождает ресурсы клиента.
  void close();
}

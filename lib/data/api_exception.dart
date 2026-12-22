// Ошибка сетевого запроса
// Дата создания: 17-12-2026
// Автор создания: 1

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

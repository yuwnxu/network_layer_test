// Общая ошибка сетевого слоя.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

// Ошибка соединения с сервером.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class NoInternetException extends ApiException {
  const NoInternetException() : super('Нет соединения с сервером');
}

// Ошибка HTTP с кодом ответа.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ServerException extends ApiException {
  final int statusCode;
  const ServerException(this.statusCode, super.message);
}

// Превышено время ожидания.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class TimeoutApiException extends ApiException {
  const TimeoutApiException() : super('Превышено время ожидания');
}

// Ответ не соответствует ожидаемому формату.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ParseException extends ApiException {
  const ParseException() : super('Не удалось обработать ответ сервера');
}

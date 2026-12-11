import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import 'package:logger/logger.dart';

// Преобразование HTTP и транспортных ошибок.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ErrorHandler {
  /// Возвращает ошибку для кода HTTP и необязательного JSON-сообщения.
  static ServerException server(int code, String body) {
    String message = 'Ошибка сервера ($code)';
    // Не разбираем HTML и обычный текст как JSON.
    if (body.trimLeft().startsWith('{')) {
      try {
        final data = jsonDecode(body);
        if (data is Map && data['message'] is String) {
          message = data['message'] as String;
        }
      } on FormatException catch (error) {
        Logger().e('[ErrorHandler]: Ошибка — Некорректное тело HTTP $code',
            error: error.runtimeType);
        // Невалидное тело не должно скрывать исходный HTTP-код.
        // Итоговая ServerException логируется в HttpApiClient.
      }
    }
    return ServerException(code, message);
  }

  /// Преобразует исключение [error] в общую ошибку библиотеки.
  static ApiException convert(Object error) {
    if (error is ApiException) return error;
    if (error is TimeoutException) return const TimeoutApiException();
    if (error is http.ClientException) return const NoInternetException();
    if (error is FormatException || error is TypeError) {
      return const ParseException();
    }
    return const ApiException('Не удалось выполнить запрос');
  }
}

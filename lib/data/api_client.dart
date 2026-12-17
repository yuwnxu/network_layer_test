import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'api_exception.dart';

// Абстракция сетевого клиента
// Дата создания: 17-12-2026
// Автор создания: 1

abstract class ApiClient {
  // Отправляет запрос по method и path, передаёт body и возвращает результат parse.
  Future<T> request<T>(String method, String path, T Function(dynamic) parse,
      {Map<String, dynamic>? body});

  // Сохраняет токен для следующих запросов; null удаляет токен.
  void setToken(String? token);

  // Закрывает сетевой клиент.
  void close();
}

// HTTP-клиент: отправка запросов, логирование и обработка ошибок
// Дата создания: 17-12-2026
// Автор создания: 1

class HttpApiClient implements ApiClient {
  final String baseUrl;
  final http.Client _client;
  final Logger _log = Logger(printer: SimplePrinter(), level: Level.debug);
  String? _token;

  HttpApiClient(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  @override
  void setToken(String? token) {
    _token = token;
  }

  @override
  Future<T> request<T>(String method, String path, T Function(dynamic) parse,
      {Map<String, dynamic>? body}) async {
    _log.i('[HttpApiClient]: Запрос — $method $path');
    try {
      // Создаём HTTP-запрос и добавляем JSON-заголовки и токен.
      var request = http.Request(method, Uri.parse('$baseUrl$path'));
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.headers['Accept'] = 'application/json';
      if (_token != null) {
        request.headers['Authorization'] = 'Bearer $_token';
      }
      if (body != null) {
        request.body = jsonEncode(body);
      }

      // Отправляем запрос и проверяем код ответа.
      var response = await _client.send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('Ошибка сервера: ${response.statusCode}',
            statusCode: response.statusCode);
      }

      // В ответе 204 нет JSON; остальные ответы преобразуем в модель.
      var data = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      var result = parse(data);
      _log.d('[HttpApiClient]: Ответ — ${response.statusCode} $path');
      return result;
    } catch (error) {
      // Все ошибки преобразуем в один понятный тип.
      ApiException failure;
      if (error is ApiException) {
        failure = error;
      } else if (error is http.ClientException) {
        failure = ApiException('Нет соединения с сервером');
      } else if (error is TimeoutException) {
        failure = ApiException('Превышено время ожидания');
      } else {
        failure = ApiException('Не удалось обработать ответ сервера');
      }
      _log.e('[HttpApiClient]: Ошибка — $method $path: ${failure.message} (${error.runtimeType})');
      throw failure;
    }
  }

  @override
  void close() {
    _client.close();
  }
}

// Сетевой клиент
// Автор создания: 1
// Дата создания: 17-12-2026
// Изменено: 22-12-2026

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'api_exception.dart';

// HTTP-клиент для отправки запросов, авторизации и обработки ошибок
// Автор создания: 1
// Дата создания: 17-12-2026
class ApiClient {
  final String baseUrl; // Базовый адрес сервера
  final http.Client _client; // HTTP-клиент (можно заменить в тестах)
  final Logger _log = Logger(printer: SimplePrinter(), level: Level.debug);
  String? _token; // Токен авторизации

  ApiClient(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();

  // Установка или удаление токена
  void setToken(String? token) {
    _token = token;
  }

  // Формирование заголовков запроса
  Map<String, String> getHeaders() {
    var headers = {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Преобразование адреса запроса в объект Uri
  Uri getUrl(String path) {
    return Uri.parse('$baseUrl$path');
  }

  // Проверка успешности ответа сервера
  void checkResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Ошибка сервера: ${response.statusCode}',
          statusCode: response.statusCode);
    }
  }

  // Отправка GET-запроса
  Future<http.Response> get(String path) async {
    return await _send('GET', path);
  }

  // Отправка POST-запроса
  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    return await _send('POST', path, body);
  }

  // Отправка PUT-запроса
  Future<http.Response> put(String path, Map<String, dynamic> body) async {
    return await _send('PUT', path, body);
  }

  // Общая отправка запроса, проверка ответа и логирование
  Future<http.Response> _send(String method, String path,
      [Map<String, dynamic>? body]) async {
    _log.i('[ApiClient]: Запрос — $method $path');
    try {
      // Формируем HTTP-запрос с заголовками и JSON-телом.
      var request = http.Request(method, getUrl(path));
      request.headers.addAll(getHeaders());
      if (body != null) {
        request.body = jsonEncode(body);
      }

      // Ждём полный ответ не более 15 секунд.
      var response = await _client.send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));

      checkResponse(response);
      _log.d('[ApiClient]: Ответ — ${response.statusCode} $path');
      return response;
    } catch (error) {
      // Преобразуем сетевые исключения в понятную ошибку.
      var failure = ApiException('Не удалось выполнить запрос');
      if (error is ApiException) {
        failure = error;
      } else if (error is TimeoutException) {
        failure = ApiException('Превышено время ожидания');
      } else if (error is http.ClientException) {
        failure = ApiException('Нет соединения с сервером');
      }
      _log.e('[ApiClient]: Ошибка — $method $path: ${failure.message} (${error.runtimeType})');
      throw failure;
    }
  }

  // Закрытие HTTP-клиента
  void close() {
    _client.close();
  }
}

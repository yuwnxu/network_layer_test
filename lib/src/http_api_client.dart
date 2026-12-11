import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'api_config.dart';
import 'api_client.dart';
import 'error_handler.dart';
import 'response_parser.dart';

// HTTP-клиент: отправка, логирование и единая обработка ошибок.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class HttpApiClient implements ApiClient {
  final ApiConfig config;
  final http.Client _client;
  var log = Logger();
  String? _token;

  HttpApiClient(this.config, {http.Client? client})
      : _client = client ?? http.Client();

  @override
  void setToken(String? token) {
    _token = token;
  }

  /// Собирает стандартные заголовки и добавляет токен авторизации.
  Map<String, String> _headers() {
    var headers = Map<String, String>.from(config.headers);
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  @override
  Future<T> request<T>(String method, String path, T Function(Object?) parse,
      {Map<String, dynamic>? body}) async {
    log.i('[HttpApiClient]: Запрос — $method $path');
    try {
      var base = config.baseUrl;
      if (base.endsWith('/')) base = base.substring(0, base.length - 1);
      var request = http.Request(method, Uri.parse('$base$path'));
      request.headers.addAll(_headers());
      if (body != null) request.body = jsonEncode(body);

      // Таймаут распространяется и на отправку, и на чтение ответа.
      var response = await _client.send(request)
          .then(http.Response.fromStream).timeout(config.timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ErrorHandler.server(response.statusCode,
            utf8.decode(response.bodyBytes, allowMalformed: true));
      }

      var result = parse(ResponseParser.decode(response.bodyBytes));
      log.d('[HttpApiClient]: Ответ — ${response.statusCode} $path');
      return result;
    } catch (error) {
      var failure = ErrorHandler.convert(error);
      // Не выводим пароль, токен или тело запроса в логи.
      log.e('[HttpApiClient]: Ошибка — $method $path (${error.runtimeType})',
          error: failure.runtimeType);
      throw failure;
    }
  }

  @override
  void close() {
    _client.close();
  }
}

// // Модели приходящие от сервера
// // Автор создания: 2
// // Дата создания: 18-12-2026
//
// // Модель пользователя
// // Автор создания: 2
// // Дата создания: 18-12-2026
// class UserDto {
//   final String id; // Идентификатор
//   final String name; // Имя
//   final String email; // Почта
//
//   UserDto(this.id, this.name, this.email);
//
//   // Преобразование JSON в модель
//   factory UserDto.fromJson(Map<String, dynamic> json) {
//     return UserDto(json['id'] as String, json['name'] as String, json['email'] as String);
//   }
// }
//
// // Модель авторизации
// // Автор создания: 2
// // Дата создания: 18-12-2026
// class AuthResultDto {
//   final String token; // Токен
//   final UserDto user; // Пользователь
//
//   AuthResultDto(this.token, this.user);
//
//   // Преобразование JSON в модель
//   factory AuthResultDto.fromJson(Map<String, dynamic> json) {
//     return AuthResultDto(json['token'] as String, UserDto.fromJson(json['user'] as Map<String, dynamic>));
//   }
// }
//
// // Модель статистики
// // Автор создания: 2
// // Дата создания: 18-12-2026
// class StatsDto {
//   final int earnings; // Заработанные средства
//   final int imageWins; // Победы в image
//   final int circleWins; // Победы в circle
//   final int scheduledGames; // Количество запланированных игр
//
//   StatsDto(this.earnings, this.imageWins, this.circleWins, this.scheduledGames);
//
// // Преобразование JSON в модель
//   factory StatsDto.fromJson(Map<String, dynamic> json) {
//     return StatsDto(json['earnings'] as int, json['imageWins'] as int, json['circleWins'] as int, json['scheduledGames'] as int);
//   }
// }
//
// // Модель игры
// // Автор создания: 2
// // Дата создания: 18-12-2026
// class GameDto {
//   final String id; // Идентификатор
//   final String title; // Заголовок
//   final String category; // Категория
//   final String startAt; // Дата и время старта
//
//   GameDto(this.id, this.title, this.category, this.startAt);
//
// // Преобразование JSON в модель
//   factory GameDto.fromJson(Map<String, dynamic> json) {
//     return GameDto(json['id'] as String, json['title'] as String, json['category'] as String, json['startAt'] as String);
//   }
// }

// import 'dart:convert';
// import 'package:http/http.dart' as http;
//
// // Сетевой клиент
// // Автор создания: 2
// // Дата создания: 18-12-2026
//
// // HTTP-клиент для взаимодействия с сервером
// class HttpApiClient {
//   final String baseUrl; // Базовый адрес сервера
//
//   HttpApiClient(this.baseUrl);
//
//   // Заголовки для передачи данных в формате JSON
//   static const _headers = {
//     'Content-Type': 'application/json',
//   };
//
//   // Преобразование адреса запроса в объект Uri
//   Uri getUrl(String path) {
//     return Uri.parse('$baseUrl$path');
//   }
//
//   // Отправка GET-запроса по указанному пути
//   Future<http.Response> get(String path) => http.get(getUrl(path));
//
//   // Отправка POST-запроса с передачей данных
//   Future<http.Response> post(String path, Map<String, dynamic> body) => _send(http.post, path, body);
//
//   // Отправка PUT-запроса с передачей данных
//   Future<http.Response> put(String path, Map<String, dynamic> body) => _send(http.put, path, body);
//
//   // Общая отправка запроса с JSON-телом
//   Future<http.Response> _send(
//     Future<http.Response> Function(Uri, {Map<String, String>? headers, Object? body}) method,
//     String path,
//     Map<String, dynamic> body,
//   ) =>
//       method(getUrl(path), headers: _headers, body: jsonEncode(body));
// }

// Сетевой клиент
// Автор создания: 2
// Дата создания: 18-12-2026

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'models.dart';

// HTTP-клиент для взаимодействия с сервером
// Автор создания: 2
// Дата создания: 18-12-2026

class ApiClient {
  final String baseUrl; // Базовый адрес сервера
  String? _token; // Токен авторизации

  ApiClient(this.baseUrl);

  // Установка токена авторизации
  void setToken(String? token) {
    _token = token;
  }

  // Формирование заголовков запроса
  Map<String, String> getHeaders() {
    var headers = {
      'Content-Type': 'application/json',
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
      throw Exception('Ошибка: ${response.statusCode}');
    }
  }

  // Отправка GET-запроса по указанному пути
  Future<http.Response> get(String path) async {
    var url = getUrl(path);
    var response = await http.get(
      url,
      headers: getHeaders(),
    );
    checkResponse(response);
    return response;
  }

  // Отправка POST-запроса с передачей данных
  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    var url = getUrl(path);
    var response = await http.post(
      url,
      headers: getHeaders(),
      body: jsonEncode(body),
    );
    checkResponse(response);
    return response;
  }

  // Отправка PUT-запроса с передачей данных
  Future<http.Response> put(String path, Map<String, dynamic> body) async {
    var url = getUrl(path);
    var response = await http.put(
      url,
      headers: getHeaders(),
      body: jsonEncode(body),
    );
    checkResponse(response);
    return response;
  }
}

// API авторизации
// Автор создания: 2
// Дата создания: 21-12-2026

// Класс для авторизации и регистрации пользователя
// Автор создания: 2
// Дата создания: 21-12-2026
class AuthApi {
  final ApiClient client; // Сетевой клиент

  AuthApi(this.client);

  // Авторизация пользователя
  Future<AuthResultDto> login(String email, String password) async {
    var response = await client.post('/auth/login', {
      'email': email,
      'password': password,
    });

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = AuthResultDto.fromJson(json);

    client.setToken(result.token);

    return result;
  }

  // Регистрация пользователя
  Future<AuthResultDto> register(
    String name,
    String email,
    String password,
  ) async {
    var response = await client.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = AuthResultDto.fromJson(json);

    client.setToken(result.token);

    return result;
  }

// Выход из аккаунта
  Future<void> logout() async {
    await client.post('/auth/logout', {});
    client.setToken(null);
  }
}


// API профиля
// Автор создания: 2
// Дата создания: 21-12-2026


// Класс для взаимодействия с профилем пользователя
// Автор создания: 2
// Дата создания: 21-12-2026
class ProfileApi {
  final ApiClient client; // Сетевой клиент

  ProfileApi(this.client);

  // Получение профиля пользователя по идентификатору
  Future<UserDto> getProfile(String id) async {
    var response = await client.get('/users/$id');

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = UserDto.fromJson(json);

    return result;
  }

  // Обновление профиля пользователя
  Future<UserDto> updateProfile(String id, String name, String email) async {
    var response = await client.put('/users/$id', {
      'name': name,
      'email': email,
    });

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = UserDto.fromJson(json);

    return result;
  }

  // Получение статистики пользователя
  Future<StatsDto> getStats(String id) async {
    var response = await client.get('/users/$id/statistics');

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = StatsDto.fromJson(json);

    return result;
  }
}
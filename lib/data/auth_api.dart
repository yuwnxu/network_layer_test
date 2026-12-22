// API авторизации
// Автор создания: 1
// Дата создания: 17-12-2026
// Изменено: 22-12-2026

import 'dart:convert';
import 'api_client.dart';
import 'models.dart';

// Класс для авторизации, регистрации и выхода из аккаунта
// Автор создания: 1
// Дата создания: 17-12-2026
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
  Future<AuthResultDto> register(String name, String email, String password) async {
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

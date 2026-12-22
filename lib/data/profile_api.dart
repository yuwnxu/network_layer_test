// API профиля
// Автор создания: 1
// Дата создания: 17-12-2026
// Изменено: 22-12-2026

import 'dart:convert';
import 'api_client.dart';
import 'models.dart';

// Класс для взаимодействия с профилем пользователя
// Автор создания: 1
// Дата создания: 17-12-2026
class ProfileApi {
  final ApiClient client; // Сетевой клиент

  ProfileApi(this.client);

  // Получение профиля пользователя
  Future<UserDto> getProfile(String id) async {
    var response = await client.get('/users/${Uri.encodeComponent(id)}');

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = UserDto.fromJson(json);

    return result;
  }

  // Обновление профиля пользователя
  Future<UserDto> updateProfile(String id, String name, String email) async {
    var response = await client.put('/users/${Uri.encodeComponent(id)}', {
      'name': name,
      'email': email,
    });

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = UserDto.fromJson(json);

    return result;
  }

  // Получение статистики пользователя
  Future<StatsDto> getStats(String id) async {
    var response = await client.get('/users/${Uri.encodeComponent(id)}/statistics');

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = StatsDto.fromJson(json);

    return result;
  }
}

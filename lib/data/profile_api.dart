import 'api_client.dart';
import 'models.dart';

// Абстракция работы с профилем.
// Дата создания: 17-12-2026
// Автор создания: 1
abstract class ProfileApi {
  // Возвращает профиль пользователя по [id].
  Future<UserDto> getProfile(String id);
  // Обновляет имя и email профиля и возвращает обновлённую модель.
  Future<UserDto> updateProfile(String id, String name, String email);
  // Возвращает статистику пользователя по [id].
  Future<StatsDto> getStats(String id);
}

// Реализация запросов профиля.
// Дата создания: 17-12-2026
// Автор создания: 1
class ProfileApiImpl implements ProfileApi {
  final ApiClient client;
  ProfileApiImpl(this.client);

  @override
  Future<UserDto> getProfile(String id) {
    return client.request<UserDto>('GET', '/users/${Uri.encodeComponent(id)}',
        (data) => UserDto.fromJson(data));
  }

  @override
  Future<UserDto> updateProfile(String id, String name, String email) {
    return client.request<UserDto>('PUT', '/users/${Uri.encodeComponent(id)}',
        (data) => UserDto.fromJson(data),
        body: {'name': name, 'email': email});
  }

  @override
  Future<StatsDto> getStats(String id) {
    return client.request<StatsDto>('GET', '/users/${Uri.encodeComponent(id)}/statistics',
        (data) => StatsDto.fromJson(data));
  }
}

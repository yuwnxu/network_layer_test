import 'api_client.dart';
import 'models.dart';
import 'response_parser.dart';

// Абстракция работы с профилем.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
abstract interface class ProfileApi {
  /// Возвращает профиль пользователя по [id].
  Future<UserDto> getProfile(String id);
  /// Обновляет имя и email профиля и возвращает обновлённую модель.
  Future<UserDto> updateProfile(String id, String name, String email);
  /// Возвращает статистику пользователя по [id].
  Future<StatsDto> getStats(String id);
}

// Реализация запросов профиля.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ProfileApiImpl implements ProfileApi {
  final ApiClient client;
  ProfileApiImpl(this.client);

  @override
  Future<UserDto> getProfile(String id) {
    return client.request<UserDto>('GET', '/users/${Uri.encodeComponent(id)}',
        (data) => ResponseParser.object(data, UserDto.fromJson));
  }

  @override
  Future<UserDto> updateProfile(String id, String name, String email) {
    return client.request<UserDto>('PUT', '/users/${Uri.encodeComponent(id)}',
        (data) => ResponseParser.object(data, UserDto.fromJson),
        body: {'name': name, 'email': email});
  }

  @override
  Future<StatsDto> getStats(String id) {
    return client.request<StatsDto>('GET', '/users/${Uri.encodeComponent(id)}/statistics',
        (data) => ResponseParser.object(data, StatsDto.fromJson));
  }
}

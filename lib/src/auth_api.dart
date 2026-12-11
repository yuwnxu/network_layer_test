import 'api_client.dart';
import 'models.dart';
import 'response_parser.dart';

// Абстракция авторизации.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
abstract interface class AuthApi {
  /// Авторизует по [email] и [password], возвращает токен и пользователя.
  Future<AuthResultDto> login(String email, String password);
  /// Регистрирует пользователя и возвращает токен и профиль.
  Future<AuthResultDto> register(String name, String email, String password);
  /// Завершает текущую сессию.
  Future<void> logout();
}

// Реализация запросов авторизации.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class AuthApiImpl implements AuthApi {
  final ApiClient client;
  AuthApiImpl(this.client);

  @override
  Future<AuthResultDto> login(String email, String password) async {
    var result = await client.request<AuthResultDto>('POST', '/auth/login',
        (data) => ResponseParser.object(data, AuthResultDto.fromJson),
        body: {'email': email, 'password': password});
    client.setToken(result.token);
    return result;
  }

  @override
  Future<AuthResultDto> register(String name, String email, String password) async {
    var result = await client.request<AuthResultDto>('POST', '/auth/register',
        (data) => ResponseParser.object(data, AuthResultDto.fromJson),
        body: {'name': name, 'email': email, 'password': password});
    client.setToken(result.token);
    return result;
  }

  @override
  Future<void> logout() async {
    await client.request<void>('POST', '/auth/logout', (data) {});
    client.setToken(null);
  }
}

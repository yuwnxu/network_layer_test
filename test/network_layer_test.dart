import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:network_layer/network_layer.dart';

void main() {
  const userJson = {'id': '123', 'name': 'Анна', 'email': 'anna@example.com'};
  const authJson = {'token': 'test-token', 'user': userJson};
  const gameJson = {
    'id': '42', 'title': 'Combat', 'category': 'Image',
    'startAt': '2026-12-11T12:00:00.000Z'
  };
  const statsJson = {
    'earnings': 100, 'imageWins': 3, 'circleWins': 2, 'scheduledGames': 1
  };
  late http.Request captured;

  // Создаёт тестовый клиент, записывает запрос и возвращает заданный ответ.
  ApiClient mockApi(Object? data, {int status = 200}) {
    final mock = MockClient((request) async {
      captured = request;
      return http.Response.bytes(
        data == null ? [] : utf8.encode(jsonEncode(data)), status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final client = HttpApiClient(
      'https://test.example', client: mock,
    );
    addTearDown(client.close);
    return client;
  }

  // Проверяет HTTP-метод и путь отправленного запроса.
  void checkRequest(String method, String path) {
    expect(captured.method, method);
    expect(captured.url.path, path);
    expect(captured.url.host, 'test.example');
  }

  test('1. Авторизация', () async {
    final client = mockApi(authJson);
    AuthApi api = AuthApiImpl(client);
    final result = await api.login('anna@example.com', 'test-password');
    expect(result.token, 'test-token');
    expect(result.user.id, '123');
    checkRequest('POST', '/auth/login');
    expect(jsonDecode(captured.body), {
      'email': 'anna@example.com', 'password': 'test-password'
    });
    await client.request<void>('GET', '/check', (_) {});
    expect(captured.headers['authorization'], 'Bearer test-token');
  });

  test('2. Регистрация', () async {
    AuthApi api = AuthApiImpl(mockApi(authJson, status: 201));
    final result = await api.register('Анна', 'anna@example.com', 'test-password');
    expect(result.user.name, 'Анна');
    expect(result.token, 'test-token');
    checkRequest('POST', '/auth/register');
    expect(jsonDecode(captured.body), {
      'name': 'Анна', 'email': 'anna@example.com', 'password': 'test-password'
    });
  });

  test('3. Изменение профиля', () async {
    ProfileApi api = ProfileApiImpl(mockApi(userJson));
    final user = await api.updateProfile('123', 'Анна', 'anna@example.com');
    expect(user.name, 'Анна');
    checkRequest('PUT', '/users/123');
    expect(jsonDecode(captured.body), {
      'name': 'Анна', 'email': 'anna@example.com'
    });
  });

  test('4. Получение профиля', () async {
    final client = mockApi(userJson);
    client.setToken('test-token');
    ProfileApi api = ProfileApiImpl(client);
    final user = await api.getProfile('123');
    expect(user.id, '123');
    expect(user.name, 'Анна');
    expect(user.email, 'anna@example.com');
    checkRequest('GET', '/users/123');
    expect(captured.headers['authorization'], 'Bearer test-token');
  });

  test('5. Выход и очистка токена', () async {
    final client = mockApi(null, status: 204);
    client.setToken('test-token');
    AuthApi api = AuthApiImpl(client);
    await api.logout();
    checkRequest('POST', '/auth/logout');
    expect(captured.headers['authorization'], 'Bearer test-token');
    await client.request<void>('GET', '/check', (_) {});
    expect(captured.headers['authorization'], isNull);
  });

  test('6. Создание игры', () async {
    GameApi api = GameApiImpl(mockApi(gameJson, status: 201));
    final date = DateTime.parse('2026-12-11T12:00:00.000Z');
    final game = await api.createGame('Combat', 'Image', date);
    expect(game.id, '42');
    expect(game.startAt, date);
    checkRequest('POST', '/games');
    expect(jsonDecode(captured.body), {
      'title': 'Combat', 'category': 'Image', 'startAt': date.toIso8601String()
    });
  });

  test('7. Список игр', () async {
    GameApi api = GameApiImpl(mockApi([gameJson]));
    final games = await api.getGames();
    expect(games.length, 1);
    expect(games.first.title, 'Combat');
    checkRequest('GET', '/games');
  });

  test('8. Информация об игре', () async {
    GameApi api = GameApiImpl(mockApi(gameJson));
    final game = await api.getGame('42');
    expect(game.id, '42');
    expect(game.category, 'Image');
    checkRequest('GET', '/games/42');
  });

  test('9. Подключение к игре', () async {
    GameApi api = GameApiImpl(mockApi(gameJson));
    final game = await api.joinGame('42');
    expect(game.id, '42');
    checkRequest('POST', '/games/42/join');
  });

  test('10. Статистика игрока', () async {
    ProfileApi api = ProfileApiImpl(mockApi(statsJson));
    final stats = await api.getStats('123');
    expect(stats.earnings, 100);
    expect(stats.circleWins, 2);
    expect(stats.imageWins, 3);
    expect(stats.scheduledGames, 1);
    checkRequest('GET', '/users/123/statistics');
  });

  test('11. Сохранение результата', () async {
    GameApi api = GameApiImpl(mockApi(null, status: 204));
    await api.saveResult('42', 100, 25);
    checkRequest('POST', '/games/42/result');
    expect(jsonDecode(captured.body), {'score': 100, 'seconds': 25});
  });

  test('Ошибка сервера 500', () async {
    ProfileApi api = ProfileApiImpl(mockApi({'message': 'Ошибка сервера'}, status: 500));
    await expectLater(api.getProfile('123'), throwsA(isA<ApiException>()
        .having((error) => error.statusCode, 'statusCode', 500)
        .having((error) => error.message, 'message', 'Ошибка сервера: 500')));
  });

  test('Нет соединения', () async {
    final client = HttpApiClient('https://test.example',
      client: MockClient((_) async => throw http.ClientException('offline')));
    addTearDown(client.close);
    await expectLater(ProfileApiImpl(client).getProfile('123'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Нет соединения с сервером')));
  });

  test('Превышено время ожидания', () async {
    final client = HttpApiClient('https://test.example',
      client: MockClient((_) async => throw TimeoutException('timeout')));
    addTearDown(client.close);
    await expectLater(ProfileApiImpl(client).getProfile('123'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Превышено время ожидания')));
  });

  test('Некорректная модель JSON', () async {
    ProfileApi api = ProfileApiImpl(mockApi({'id': '123'}));
    await expectLater(api.getProfile('123'), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Не удалось обработать ответ сервера')));
  });
}

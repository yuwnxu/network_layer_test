import 'api_client.dart';
import 'models.dart';
import 'response_parser.dart';

// Абстракция работы с играми.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
abstract interface class GameApi {
  /// Создаёт игру по названию, категории и дате, возвращает модель.
  Future<GameDto> createGame(String title, String category, DateTime startAt);
  /// Возвращает список игр.
  Future<List<GameDto>> getGames();
  /// Возвращает информацию об игре по [id].
  Future<GameDto> getGame(String id);
  /// Подключается к игре по [id] и возвращает обновлённую модель.
  Future<GameDto> joinGame(String id);
  /// Сохраняет результат игры: очки [score] и время [seconds].
  Future<void> saveResult(String id, int score, int seconds);
}

// Реализация запросов игр.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class GameApiImpl implements GameApi {
  final ApiClient client;
  GameApiImpl(this.client);

  @override
  Future<GameDto> createGame(String title, String category, DateTime startAt) {
    return client.request<GameDto>('POST', '/games',
        (data) => ResponseParser.object(data, GameDto.fromJson),
        body: {'title': title, 'category': category,
          'startAt': startAt.toUtc().toIso8601String()});
  }

  @override
  Future<List<GameDto>> getGames() {
    return client.request<List<GameDto>>('GET', '/games',
        (data) => ResponseParser.list(data, GameDto.fromJson));
  }

  @override
  Future<GameDto> getGame(String id) {
    return client.request<GameDto>('GET', '/games/${Uri.encodeComponent(id)}',
        (data) => ResponseParser.object(data, GameDto.fromJson));
  }

  @override
  Future<GameDto> joinGame(String id) {
    return client.request<GameDto>('POST', '/games/${Uri.encodeComponent(id)}/join',
        (data) => ResponseParser.object(data, GameDto.fromJson));
  }

  @override
  Future<void> saveResult(String id, int score, int seconds) {
    return client.request<void>('POST', '/games/${Uri.encodeComponent(id)}/result',
        (data) {}, body: {'score': score, 'seconds': seconds});
  }
}

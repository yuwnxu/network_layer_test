// API игр
// Автор создания: 1
// Дата создания: 17-12-2026
// Изменено: 22-12-2026

import 'dart:convert';
import 'api_client.dart';
import 'models.dart';

// Класс для взаимодействия с играми
// Автор создания: 1
// Дата создания: 17-12-2026
class GameApi {
  final ApiClient client; // Сетевой клиент

  GameApi(this.client);

  // Создание новой игры (startAt — строка даты в формате ISO 8601)
  Future<GameDto> createGame(String title, String category, String startAt) async {
    var response = await client.post('/games', {
      'title': title,
      'category': category,
      'startAt': startAt,
    });

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = GameDto.fromJson(json);

    return result;
  }

  // Получение списка игр
  Future<List<GameDto>> getGames() async {
    var response = await client.get('/games');
    var json = jsonDecode(response.body) as List;
    var result = <GameDto>[];

    // Преобразуем каждый JSON-объект в модель игры.
    for (var item in json) {
      result.add(GameDto.fromJson(item as Map<String, dynamic>));
    }

    return result;
  }

  // Получение игры по идентификатору
  Future<GameDto> getGame(String id) async {
    var response = await client.get('/games/${Uri.encodeComponent(id)}');

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = GameDto.fromJson(json);

    return result;
  }

  // Подключение к игре
  Future<GameDto> joinGame(String id) async {
    var response = await client.post('/games/${Uri.encodeComponent(id)}/join', {});

    var json = jsonDecode(response.body) as Map<String, dynamic>;
    var result = GameDto.fromJson(json);

    return result;
  }

  // Сохранение результата игры
  Future<void> saveResult(String id, int score, int seconds) async {
    await client.post('/games/${Uri.encodeComponent(id)}/result', {
      'score': score,
      'seconds': seconds,
    });
  }
}

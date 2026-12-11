# Network Layer — учебный спринт 2

Самостоятельный Dart-пакет для приложения Combat. Это пример архитектуры, а не реализация реального API чемпионата. Все URL, методы, поля JSON и ожидаемые ответы условные. На чемпионате сверить их с документацией сервера и выданными тест-кейсами. Номер участника в комментариях также заменить при необходимости.

## Как запустить

Распакуй папку `network_layer`, открой её в VS Code / Android Studio. В терминале из этой папки:

```bash
dart pub get
dart run example/main.dart
dart test
```

Это Dart-пакет, интерфейс Flutter здесь не нужен. Если Flutter установлен, но команда `dart` недоступна, проверь PATH к Flutter SDK. Пример использует MockClient, не обращается к настоящему серверу. 15 тестов: 11 запросов и 4 проверки ошибок. Запуск тестов и анализ Dart в среде подготовки архива не выполнялись (SDK отсутствует).

## Что читать в первую очередь

1. `lib/src/models.dart` — классы и `fromJson`.
2. `lib/src/profile_api.dart` — запрос получения профиля.
3. `lib/src/api_client.dart` — интерфейс клиента.
4. `lib/src/http_api_client.dart` — единый HTTP-запрос, заголовки, токен, логирование.
5. `lib/src/api_config.dart`, `response_parser.dart`, `error_handler.dart`, `api_exception.dart` — конфигурация, разбор JSON и ошибки.
6. `auth_api.dart`, `game_api.dart` — остальные однотипные запросы.
7. `test/network_layer_test.dart` — проверка каждого метода и ошибок.

## Условный контракт API

| Метод | Путь | Тело | Ответ |
|---|---|---|---|
| POST | /auth/login | email, password | token, user |
| POST | /auth/register | name, email, password | token, user |
| PUT | /users/{id} | name, email | UserDto |
| GET | /users/{id} | — | UserDto |
| POST | /auth/logout | — | 204 |
| POST | /games | title, category, startAt (UTC ISO) | GameDto |
| GET | /games | — | JSON-массив GameDto |
| GET | /games/{id} | — | GameDto |
| POST | /games/{id}/join | — | GameDto |
| GET | /users/{id}/statistics | — | StatsDto |
| POST | /games/{id}/result | score, seconds | 204 |

## Подключение к основному Flutter-проекту

В его pubspec.yaml в блоке dependencies (если папки рядом):

```yaml
  network_layer:
    path: ../network_layer
```

Затем `flutter pub get`. Для настоящего сервера создавай `HttpApiClient(ApiConfig(baseUrl: 'https://...'))` без MockClient, но только после адаптации контрактов. Используй общий экземпляр клиента для AuthApi, ProfileApi, GameApi, чтобы после входа токен использовался в других запросах. Токен хранится только в памяти; сохранение между запусками — отдельная задача приложения. Не выводи пароль и токен в логи. Не обращайся к реальному серверу с тестовыми данными.

## Git на чемпионате

Создай собственный репозиторий для пакета, ветку спринта, коммит, push и pull request в main по конкурсному заданию. Архив не содержит Git-историю и не меняет существующие репозитории. Версия пакета задана в pubspec.yaml.

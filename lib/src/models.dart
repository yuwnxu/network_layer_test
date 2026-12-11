// Модель пользователя, полученного от сервера.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class UserDto {
  final String id;
  final String name;
  final String email;

  const UserDto(this.id, this.name, this.email);

  /// Создаёт пользователя из JSON [json].
  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(json['id'] as String, json['name'] as String,
        json['email'] as String);
  }
}

// Ответ авторизации или регистрации.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class AuthResultDto {
  final String token;
  final UserDto user;

  const AuthResultDto(this.token, this.user);

  /// Создаёт результат авторизации из JSON [json].
  factory AuthResultDto.fromJson(Map<String, dynamic> json) {
    return AuthResultDto(json['token'] as String,
        UserDto.fromJson(json['user'] as Map<String, dynamic>));
  }
}

// Модель игры.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class GameDto {
  final String id;
  final String title;
  final String category;
  final DateTime startAt;

  const GameDto(this.id, this.title, this.category, this.startAt);

  /// Создаёт игру из JSON [json].
  factory GameDto.fromJson(Map<String, dynamic> json) {
    return GameDto(json['id'] as String, json['title'] as String,
        json['category'] as String, DateTime.parse(json['startAt'] as String));
  }
}

// Модель статистики игрока.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class StatsDto {
  final int earnings;
  final int imageWins;
  final int circleWins;
  final int scheduledGames;

  const StatsDto(this.earnings, this.imageWins, this.circleWins, this.scheduledGames);

  /// Создаёт статистику из JSON [json].
  factory StatsDto.fromJson(Map<String, dynamic> json) {
    return StatsDto(json['earnings'] as int, json['imageWins'] as int,
        json['circleWins'] as int, json['scheduledGames'] as int);
  }
}

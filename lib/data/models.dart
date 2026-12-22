// Модели приходящие от сервера
// Автор создания: 2
// Дата создания: 18-12-2026

// Модель пользователя
// Автор создания: 2
// Дата создания: 18-12-2026
class UserDto {
  final String id; // Идентификатор
  final String name; // Имя
  final String email; // Почта

  UserDto(this.id, this.name, this.email);

  // Преобразование JSON в модель
  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(json['id'] as String, json['name'] as String, json['email'] as String);
  }
}

// Модель авторизации
// Автор создания: 2
// Дата создания: 18-12-2026
class AuthResultDto {
  final String token; // Токен
  final UserDto user; // Пользователь

  AuthResultDto(this.token, this.user);

  // Преобразование JSON в модель
  factory AuthResultDto.fromJson(Map<String, dynamic> json) {
    return AuthResultDto(json['token'] as String, UserDto.fromJson(json['user'] as Map<String, dynamic>));
  }
}

// Модель статистики
// Автор создания: 2
// Дата создания: 18-12-2026
class StatsDto {
  final int earnings; // Заработанные средства
  final int imageWins; // Победы в image
  final int circleWins; // Победы в circle
  final int scheduledGames; // Количество запланированных игр

  StatsDto(this.earnings, this.imageWins, this.circleWins, this.scheduledGames);

// Преобразование JSON в модель
  factory StatsDto.fromJson(Map<String, dynamic> json) {
    return StatsDto(json['earnings'] as int, json['imageWins'] as int, json['circleWins'] as int, json['scheduledGames'] as int);
  }
}

// Модель игры
// Автор создания: 2
// Дата создания: 18-12-2026
class GameDto {
  final String id; // Идентификатор
  final String title; // Заголовок
  final String category; // Категория
  final String startAt; // Дата и время старта

  GameDto(this.id, this.title, this.category, this.startAt);

// Преобразование JSON в модель
  factory GameDto.fromJson(Map<String, dynamic> json) {
    return GameDto(json['id'] as String, json['title'] as String, json['category'] as String, json['startAt'] as String);
  }
}

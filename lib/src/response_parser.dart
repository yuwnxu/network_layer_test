import 'dart:convert';
import 'api_exception.dart';

// Общий разбор JSON и преобразование ответа в модель.
// Автор создания: 1 (учебный пример)
// Дата создания: 11-12-2026
class ResponseParser {
  /// Декодирует UTF-8 ответ [bytes]; пустой ответ возвращает null.
  static Object? decode(List<int> bytes) {
    if (bytes.isEmpty) return null;
    return jsonDecode(utf8.decode(bytes));
  }

  /// Преобразует JSON-объект [data] в модель через [fromJson].
  static T object<T>(Object? data, T Function(Map<String, dynamic>) fromJson) {
    if (data is! Map<String, dynamic>) throw const ParseException();
    return fromJson(data);
  }

  /// Преобразует JSON-массив [data] в список моделей.
  static List<T> list<T>(Object? data, T Function(Map<String, dynamic>) fromJson) {
    if (data is! List) throw const ParseException();
    return data.map((item) => object(item, fromJson)).toList();
  }
}

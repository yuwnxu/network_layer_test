import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:network_layer/network_layer.dart';
import 'package:logger/logger.dart';

Future<void> main() async {
  // Учебный ответ вместо настоящего сервера.
  final mock = MockClient((request) async {
    return http.Response.bytes(utf8.encode(jsonEncode({
      'id': '123', 'name': 'Анна', 'email': 'anna@example.com'
    })), 200, headers: {'content-type': 'application/json; charset=utf-8'});
  });
  ApiClient client = HttpApiClient(
      const ApiConfig(baseUrl: 'https://test.example'), client: mock);
  ProfileApi profile = ProfileApiImpl(client);
  try {
    var user = await profile.getProfile('123');
    print('Пользователь: ${user.name}, ${user.email}');
  } on ApiException catch (error) {
    Logger().e('[Example]: Ошибка — ${error.runtimeType}', error: error.message);
  } finally {
    client.close();
  }
}

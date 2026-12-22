import 'package:network_layer/network_layer.dart';

// Проверка сетевого слоя с запущенным учебным сервером.
Future<void> main() async {
  ApiClient client = ApiClient('http://127.0.0.1:8080');
  AuthApi auth = AuthApi(client);
  ProfileApi profile = ProfileApi(client);
  GameApi games = GameApi(client);

  try {
    var result = await auth.login('anna@example.com', 'test-password');
    var user = await profile.getProfile(result.user.id);
    var list = await games.getGames();
    print('Профиль: ${user.name}, ${user.email}');
    print('Количество игр: ${list.length}');
    await auth.logout();
  } finally {
    client.close();
  }
}

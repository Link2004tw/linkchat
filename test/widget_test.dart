import 'package:flutter_test/flutter_test.dart';

import 'package:chat_app/core/api_client.dart';
import 'package:chat_app/core/config.dart';

void main() {
  test('Clerk publishable key defaults to a test key, never a live key', () {
    // The default is a shared Clerk *test* key (public by design) so plain
    // `flutter run` works without flags. Per-environment keys override it
    // via --dart-define=CLERK_PUBLISHABLE_KEY. Committing a live key here
    // would be a security bug, so assert the default is only ever a test key.
    expect(AppConfig.clerkPublishableKey, startsWith('pk_test_'));
  });

  test('API host defaults to a local http backend on port 3001', () {
    // The default is the local Fastify backend (chat-system on the same
    // machine). Emulator/device/deployed setups override it via
    // --dart-define=API_HOST.
    expect(AppConfig.apiHost, 'localhost');
    expect(AppConfig.useHttps, isFalse);
    expect(AppConfig.api('/chats/all'), 'http://localhost:3001/api/chats/all');
    expect(
      AppConfig.chatWsUrl(chatId: 'c1'),
      'ws://localhost:3001/ws/chat?chatId=c1',
    );
  });

  test('ApiClient rejects calls when no session token is available', () async {
    final client = ApiClient(getToken: () async => null);

    await expectLater(
      client.get('/chats/all'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });
}

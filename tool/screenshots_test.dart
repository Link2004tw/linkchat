// Screenshot generator for the README and portfolio.
//
// Run from the package root:
//
//   flutter test tool/screenshots_test.dart
//
// It renders the real screens with mocked providers (no network) at a phone
// viewport (390 x 844 logical, captured at 2x = 780 x 1688) and writes PNGs
// to screenshots/. Text is rendered with Roboto + MaterialIcons loaded from
// the Flutter SDK cache — the test runner's default test font would render
// boxes instead.
//
// This file lives in tool/ (not test/) so it does not run as part of
// `flutter test`; it always overwrites the files in screenshots/.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chat_app/core/api_client.dart';
import 'package:chat_app/models/chat.dart';
import 'package:chat_app/models/dictionary.dart';
import 'package:chat_app/models/friend.dart';
import 'package:chat_app/models/friend_request.dart';
import 'package:chat_app/models/message.dart';
import 'package:chat_app/models/user.dart';
import 'package:chat_app/providers/auth_providers.dart';
import 'package:chat_app/providers/chat_list_provider.dart';
import 'package:chat_app/providers/chat_room_provider.dart';
import 'package:chat_app/providers/dictionary_provider.dart';
import 'package:chat_app/providers/friends_providers.dart';
import 'package:chat_app/providers/repository_providers.dart';
import 'package:chat_app/providers/theme_provider.dart';
import 'package:chat_app/repositories/chats_repository.dart';
import 'package:chat_app/screens/chat_room_screen.dart';
import 'package:chat_app/screens/dictionary_screen.dart';
import 'package:chat_app/screens/home_shell.dart';
import 'package:chat_app/screens/room_details_screen.dart';

// ── Rendering harness ────────────────────────────────────────────────────

const double _logicalWidth = 390;
const double _logicalHeight = 844;

final GlobalKey _shotKey = GlobalKey();

Future<void> _loadFonts() async {
  final dir = _materialFontsDir();
  Future<ByteData> read(String name) async {
    final bytes = await File('${dir.path}/$name').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Light.ttf'))
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'))
    ..addFont(read('Roboto-Italic.ttf'));
  await roboto.load();
  await (FontLoader('MaterialIcons')
        ..addFont(read('MaterialIcons-Regular.otf')))
      .load();
}

Directory _materialFontsDir() {
  final candidates = <String>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    candidates.add('$root/bin/cache/artifacts/material_fonts');
  }
  // Walk up from the flutter_tester executable to the SDK cache.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidates.add('${dir.path}/artifacts/material_fonts');
    dir = dir.parent;
  }
  for (final candidate in candidates) {
    if (File('$candidate/Roboto-Regular.ttf').existsSync()) {
      return Directory(candidate);
    }
  }
  throw StateError(
    'Could not find the Flutter SDK material fonts. '
    'Set FLUTTER_ROOT to your Flutter SDK checkout.',
  );
}

Widget _app({
  required Widget home,
  List<Override> overrides = const [],
  ThemeMode mode = ThemeMode.light,
}) {
  final seed = AppColorSeed.indigo.color;
  return ProviderScope(
    overrides: overrides,
    child: RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: seed),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: mode,
        home: home,
      ),
    ),
  );
}

Future<void> _writePng(WidgetTester tester, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final dir = Directory('screenshots')..createSync(recursive: true);
    await File('${dir.path}/$name.png').writeAsBytes(
      data!.buffer.asUint8List(),
    );
  });
  // Restore the test-mode shadow stub before the test body returns —
  // flutter_test asserts painting debug variables are back to their
  // defaults at the end of every test.
  debugDisableShadows = true;
}

Future<void> _pumpScreen(WidgetTester tester, Widget app) async {
  // flutter_test replaces shadows with solid outlines by default; paint
  // the app's real elevation instead.
  debugDisableShadows = false;
  tester.view.physicalSize = const Size(_logicalWidth, _logicalHeight);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(app);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _pumpAndCapture(
  WidgetTester tester,
  Widget app,
  String name,
) async {
  await _pumpScreen(tester, app);
  await _writePng(tester, name);
}

// ── Fake controllers ─────────────────────────────────────────────────────

class _StaticChatList extends ChatListController {
  _StaticChatList(this._chats);
  final List<ChatSummary> _chats;

  @override
  AsyncValue<List<ChatSummary>> build() => AsyncData(_chats);
}

class _StaticConnection extends ChatListConnectionController {
  _StaticConnection(this._connection);
  final ChatListConnection _connection;

  @override
  ChatListConnection build() => _connection;
}

class _FakeRoomController extends ChatRoomController {
  _FakeRoomController(this._state);
  final ChatRoomState _state;

  @override
  ChatRoomState build(String chatId) => _state;

  @override
  void acknowledgeRead(String? messageId) {}
}

class _FakeDictionaryController extends DictionaryController {
  _FakeDictionaryController(this._state);
  final DictionaryState _state;

  @override
  DictionaryState build(String chatId) => _state;
}

// ── Fixtures ─────────────────────────────────────────────────────────────

const _me = ChatUser(
  backendId: 'user_me',
  clerkId: 'clerk_me',
  username: 'fady',
  firstName: 'Fady',
);

DateTime _at(int hour, int minute) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour, minute);
}

DateTime _yesterday(int hour, int minute) =>
    _at(hour, minute).subtract(const Duration(days: 1));

ChatMessage _msg(
  String id,
  String content, {
  ChatUser? author,
  bool mine = false,
  required DateTime at,
  bool edited = false,
  List<SeenByUser> seenBy = const [],
  List<MentionUser> mentions = const [],
  String contentType = 'text',
}) => ChatMessage(
  id: id,
  content: content,
  author: mine ? _me : author,
  createdAt: at,
  isEdited: edited,
  seenBy: seenBy,
  mentions: mentions,
  contentType: contentType,
);

const _alice = ChatUser(
  backendId: 'user_alice',
  clerkId: 'clerk_alice',
  username: 'alice',
  firstName: 'Alice',
);
const _bob = ChatUser(
  backendId: 'user_bob',
  clerkId: 'clerk_bob',
  username: 'bob',
  firstName: 'Bob',
);
const _priya = ChatUser(
  backendId: 'user_priya',
  clerkId: 'clerk_priya',
  username: 'priya',
  firstName: 'Priya',
);
const _maya = ChatUser(
  backendId: 'user_maya',
  clerkId: 'clerk_maya',
  username: 'maya',
  firstName: 'Maya',
);

ChatSummary _designRoom() => ChatSummary(
  id: 'c1',
  name: 'Design Team',
  access: 'public',
  participantCount: 5,
  unreadCount: 3,
  updatedAt: _at(9, 41),
  lastMessage: ChatLastMessage(
    content: '@fady can you check the empty state copy too?',
    sentAt: _at(9, 41),
    senderName: 'priya',
  ),
);

ChatSummary _mayaDm() => ChatSummary(
  id: 'dm_maya',
  access: 'direct',
  unreadCount: 1,
  updatedAt: _at(13, 41),
  otherUser: const ChatOtherUser(clerkId: 'clerk_maya', name: 'Maya Chen'),
  lastMessage: ChatLastMessage(
    content: 'Are we still on for tomorrow?',
    sentAt: _at(13, 41),
    senderName: 'maya',
  ),
);

List<ChatSummary> _chats() => [
  _designRoom(),
  _mayaDm(),
  ChatSummary(
    id: 'c_trip',
    name: 'Weekend Trip',
    access: 'protected',
    participantCount: 9,
    unreadCount: 4,
    mentionedCount: 2,
    mutedByUser: true,
    updatedAt: _at(8, 55),
    lastMessage: ChatLastMessage(
      content: '@everyone the poll is up, vote now',
      sentAt: _at(8, 55),
      senderName: 'sam',
    ),
  ),
  ChatSummary(
    id: 'c_book',
    name: 'Book Club',
    access: 'public',
    participantCount: 6,
    updatedAt: _at(8, 10),
    lastMessage: ChatLastMessage(
      content: 'Chapter 4 is my favourite so far',
      sentAt: _at(8, 10),
      senderName: 'priya',
    ),
  ),
  ChatSummary(
    id: 'dm_alex',
    access: 'direct',
    updatedAt: _yesterday(21, 30),
    otherUser: const ChatOtherUser(clerkId: 'clerk_alex', name: 'Alex Rivera'),
    lastMessage: ChatLastMessage(
      content: 'Thanks for the review!',
      sentAt: _yesterday(21, 30),
      senderName: 'alex',
    ),
  ),
  ChatSummary(
    id: 'dm_sam',
    access: 'direct',
    updatedAt: _yesterday(18, 12),
    otherUser: const ChatOtherUser(clerkId: 'clerk_sam', name: 'Sam Okafor'),
    lastMessage: ChatLastMessage(
      content: 'See you at the demo',
      sentAt: _yesterday(18, 12),
      senderName: 'sam',
    ),
  ),
];

const _dictMembers = [
  DictionaryMember(
    userId: 'user_me',
    clerkId: 'clerk_me',
    username: 'fady',
    deviceId: 'default',
    encPublicKey: 'cHVibGljLWtleS1tZQ==',
    encPublicKeyVersion: 1,
  ),
  DictionaryMember(
    userId: 'user_alice',
    clerkId: 'clerk_alice',
    username: 'alice',
    deviceId: 'default',
    encPublicKey: 'cHVibGljLWtleS1hbGljZQ==',
    encPublicKeyVersion: 1,
  ),
  DictionaryMember(
    userId: 'user_bob',
    clerkId: 'clerk_bob',
    username: 'bob',
    deviceId: 'default',
    encPublicKey: 'cHVibGljLWtleS1ib2I=',
    encPublicKeyVersion: 1,
  ),
];

const _dictWraps = {
  'user_me:default': DictionaryWrap(
    userId: 'user_me',
    deviceKeyVersion: 1,
    encKey: 'ZW5jcnlwdGVkLWtleQ==',
    iv: 'aXYtbWUtMTI=',
    authTag: 'dGFnLW1l',
    wrapPub: 'd3JhcC1wdWItbWU=',
  ),
  'user_alice:default': DictionaryWrap(
    userId: 'user_alice',
    deviceKeyVersion: 1,
    encKey: 'ZW5jcnlwdGVkLWtleQ==',
    iv: 'aXYtYWxpY2U=',
    authTag: 'dGFnLWFsaWNl',
    wrapPub: 'd3JhcC1wdWItYWxpY2U=',
  ),
  'user_bob:default': DictionaryWrap(
    userId: 'user_bob',
    deviceKeyVersion: 1,
    encKey: 'ZW5jcnlwdGVkLWtleQ==',
    iv: 'aXYtYm9iLTEy',
    authTag: 'dGFnLWJvYg==',
    wrapPub: 'd3JhcC1wdWItYm9i',
  ),
};

const _dictState = DictionaryState(
  isLoading: false,
  hasDictionary: true,
  version: 3,
  entries: [
    DictEntry(code: 'm', meaning: 'Mark'),
    DictEntry(code: 'h', meaning: 'home'),
    DictEntry(code: 'l', meaning: 'lunch'),
    DictEntry(code: 't', meaning: 'tomorrow'),
    DictEntry(code: 's', meaning: 'Saturday'),
  ],
  participants: _dictMembers,
  wraps: _dictWraps,
);

const _emptyDict = DictionaryState(
  isLoading: false,
  hasDictionary: true,
  version: 1,
);

const ChatListConnection _connected = (
  isConnected: true,
  attempts: 0,
  lastError: null,
);

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

http.Response _json(Object body) =>
    http.Response(jsonEncode(body), 200, headers: _jsonHeaders);

Map<String, dynamic> _groupInfoJson() => {
  '_id': 'c1',
  'name': 'Design Team',
  'description': 'Product and design coordination for the new chat client',
  'access': 'public',
  'canSendMessages': 'everyone',
  'createdBy': 'clerk_me',
  'myRelation': 'owner',
  'participants': [
    {
      'user': {'userId': 'clerk_me', 'username': 'fady'},
      'role': 'owner',
    },
    {
      'user': {'userId': 'clerk_alice', 'username': 'alice'},
      'role': 'admin',
    },
    {
      'user': {'userId': 'clerk_bob', 'username': 'bob'},
      'role': 'member',
    },
    {
      'user': {'userId': 'clerk_priya', 'username': 'priya'},
      'role': 'member',
    },
    {
      'user': {'userId': 'clerk_sam', 'username': 'sam'},
      'role': 'guest',
    },
  ],
};

Map<String, dynamic> _dmInfoJson() => {
  '_id': 'dm_maya',
  'access': 'direct',
  'canSendMessages': 'everyone',
  'participants': [
    {
      'user': {'userId': 'clerk_me', 'username': 'fady'},
      'role': 'member',
    },
    {
      'user': {'userId': 'clerk_maya', 'username': 'maya'},
      'role': 'member',
    },
  ],
};

ChatsRepository _chatsRepo(Map<String, dynamic> info) {
  final mock = MockClient((request) async {
    if (request.url.path.endsWith('/info')) return _json(info);
    return _json(const {});
  });
  return ChatsRepository(
    ApiClient(getToken: () async => 'jwt', httpClient: mock),
  );
}

List<Friend> _friends() => const [
  Friend(
    clerkId: 'clerk_maya',
    username: 'maya.chen',
    firstName: 'Maya Chen',
    dmChatId: 'dm_maya',
  ),
  Friend(
    clerkId: 'clerk_alice',
    username: 'alice',
    firstName: 'Alice Park',
    dmChatId: 'dm_alice',
  ),
  Friend(
    clerkId: 'clerk_bob',
    username: 'bob',
    firstName: 'Bob Torres',
    dmChatId: 'dm_bob',
  ),
  Friend(
    clerkId: 'clerk_priya',
    username: 'priya',
    firstName: 'Priya Nair',
    dmChatId: 'dm_priya',
  ),
  Friend(
    clerkId: 'clerk_sam',
    username: 'sam',
    firstName: 'Sam Okafor',
    dmChatId: 'dm_sam',
  ),
  Friend(
    clerkId: 'clerk_diego',
    username: 'diego',
    firstName: 'Diego Morales',
    dmChatId: 'dm_diego',
  ),
];

FriendRequests _requests() => FriendRequests(
  ingoing: [
    FriendRequest(
      id: 'req1',
      from: const ChatUser(
        clerkId: 'clerk_carol',
        username: 'carol',
        firstName: 'Carol',
      ),
      to: _me,
      message: 'Hi! We met at the meetup.',
      createdAt: _at(8, 20),
    ),
    FriendRequest(
      id: 'req2',
      from: const ChatUser(
        clerkId: 'clerk_diego',
        username: 'diego',
        firstName: 'Diego',
      ),
      to: _me,
      createdAt: _at(7, 55),
    ),
  ],
  outgoing: [
    FriendRequest(
      id: 'req3',
      from: _me,
      to: const ChatUser(
        clerkId: 'clerk_nadia',
        username: 'nadia',
        firstName: 'Nadia',
      ),
      createdAt: _yesterday(19, 40),
    ),
    FriendRequest(
      id: 'req4',
      from: _me,
      to: const ChatUser(
        clerkId: 'clerk_omar',
        username: 'omar',
        firstName: 'Omar',
      ),
      createdAt: _yesterday(15, 5),
    ),
  ],
);

List<Override> _homeShellOverrides() => [
  currentUserProvider.overrideWithValue(_me),
  chatListProvider.overrideWith(() => _StaticChatList(_chats())),
  chatListConnectionProvider.overrideWith(() => _StaticConnection(_connected)),
  friendsProvider.overrideWith((ref) async => _friends()),
  friendRequestsProvider.overrideWith((ref) async => _requests()),
];

// ── Screenshots ──────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFonts();
    // The chat input bar constructs an AudioRecorder (the voice-note mic),
    // whose constructor calls the record plugin's `create` method channel.
    // Answer it with a no-op so widget teardown doesn't report a
    // MissingPluginException.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          (call) async => null,
        );
  });

  testWidgets('01 chat list', (tester) async {
    await _pumpAndCapture(
      tester,
      _app(home: const HomeShell(), overrides: _homeShellOverrides()),
      '01_chat_list',
    );
  });

  testWidgets('02 chat room (group, light)', (tester) async {
    final room = ChatRoomState(
      isLoading: false,
      isConnected: true,
      hasMoreHistory: false,
      onlineUsers: const {
        'clerk_alice': _alice,
        'clerk_bob': _bob,
        'clerk_priya': _priya,
      },
      typingUserIds: const {'clerk_priya'},
      messages: [
        _msg(
          'm0',
          'fady created this room',
          at: _at(9, 12),
          contentType: 'system',
        ),
        _msg(
          'm1',
          'Morning everyone! The new onboarding flow is ready for review.',
          author: _alice,
          at: _at(9, 20),
        ),
        _msg(
          'm2',
          'The rounded bubbles look much cleaner now',
          mine: true,
          at: _at(9, 24),
          seenBy: const [
            SeenByUser(userId: 'clerk_alice', username: 'alice'),
            SeenByUser(userId: 'clerk_bob', username: 'bob'),
          ],
        ),
        _msg(
          'm3',
          'Agreed. I pushed a spacing tweak to the branch.',
          author: _bob,
          at: _at(9, 31),
          edited: true,
        ),
        _msg(
          'm4',
          'Nice, I will review it after lunch.',
          mine: true,
          at: _at(9, 33),
          seenBy: const [SeenByUser(userId: 'clerk_alice', username: 'alice')],
        ),
        _msg(
          'm5',
          '@fady can you check the empty state copy too?',
          author: _priya,
          at: _at(9, 41),
          mentions: const [
            MentionUser(userId: 'clerk_me', username: 'fady'),
          ],
        ),
      ],
    );

    await _pumpAndCapture(
      tester,
      _app(
        home: ChatRoomScreen(chat: _designRoom()),
        overrides: [
          currentUserProvider.overrideWithValue(_me),
          chatRoomProvider.overrideWith(() => _FakeRoomController(room)),
          dictionaryProvider.overrideWith(
            () => _FakeDictionaryController(_emptyDict),
          ),
          chatsRepositoryProvider.overrideWithValue(
            _chatsRepo(_groupInfoJson()),
          ),
        ],
      ),
      '02_chat_room',
    );
  });

  testWidgets('03 direct chat (dark)', (tester) async {
    final room = ChatRoomState(
      isLoading: false,
      isConnected: true,
      hasMoreHistory: false,
      onlineUsers: const {'clerk_maya': _maya},
      messages: [
        _msg(
          'm1',
          'Hey! I tried the invite link on my phone',
          author: _maya,
          at: _at(13, 21),
        ),
        _msg(
          'm2',
          'And? Did the join screen open?',
          mine: true,
          at: _at(13, 22),
          seenBy: const [SeenByUser(userId: 'clerk_maya', username: 'maya')],
        ),
        _msg(
          'm3',
          'Yes! It worked on the first try',
          author: _maya,
          at: _at(13, 23),
        ),
        _msg(
          'm4',
          'Awesome. Deep links are wired up now',
          mine: true,
          at: _at(13, 24),
          seenBy: const [SeenByUser(userId: 'clerk_maya', username: 'maya')],
        ),
        _msg(
          'm5',
          'Are we still on for tomorrow?',
          author: _maya,
          at: _at(13, 41),
        ),
      ],
    );

    await _pumpAndCapture(
      tester,
      _app(
        home: ChatRoomScreen(chat: _mayaDm()),
        mode: ThemeMode.dark,
        overrides: [
          currentUserProvider.overrideWithValue(_me),
          chatRoomProvider.overrideWith(() => _FakeRoomController(room)),
          dictionaryProvider.overrideWith(
            () => _FakeDictionaryController(_emptyDict),
          ),
          chatsRepositoryProvider.overrideWithValue(_chatsRepo(_dmInfoJson())),
        ],
      ),
      '03_direct_chat_dark',
    );
  });

  testWidgets('04 friends', (tester) async {
    await _pumpScreen(
      tester,
      _app(home: const HomeShell(), overrides: _homeShellOverrides()),
    );
    await tester.tap(find.byIcon(Icons.people_outline));
    await _writePng(tester, '04_friends');
  });

  testWidgets('05 requests', (tester) async {
    await _pumpScreen(
      tester,
      _app(home: const HomeShell(), overrides: _homeShellOverrides()),
    );
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await _writePng(tester, '05_requests');
  });

  testWidgets('06 room settings', (tester) async {
    final room = ChatRoomState(
      isLoading: false,
      isConnected: true,
      hasMoreHistory: false,
      onlineUsers: const {
        'clerk_me': _me,
        'clerk_alice': _alice,
        'clerk_bob': _bob,
      },
    );

    await _pumpAndCapture(
      tester,
      _app(
        home: RoomDetailsScreen(chat: _designRoom()),
        overrides: [
          currentUserProvider.overrideWithValue(_me),
          chatRoomProvider.overrideWith(() => _FakeRoomController(room)),
          chatsRepositoryProvider.overrideWithValue(
            _chatsRepo(_groupInfoJson()),
          ),
        ],
      ),
      '06_room_settings',
    );
  });

  testWidgets('07 room members', (tester) async {
    final room = ChatRoomState(
      isLoading: false,
      isConnected: true,
      hasMoreHistory: false,
      onlineUsers: const {
        'clerk_me': _me,
        'clerk_alice': _alice,
        'clerk_bob': _bob,
      },
    );

    await _pumpScreen(
      tester,
      _app(
        home: RoomDetailsScreen(chat: _designRoom()),
        overrides: [
          currentUserProvider.overrideWithValue(_me),
          chatRoomProvider.overrideWith(() => _FakeRoomController(room)),
          chatsRepositoryProvider.overrideWithValue(
            _chatsRepo(_groupInfoJson()),
          ),
        ],
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    await _writePng(tester, '07_room_members');
  });

  testWidgets('08 code words', (tester) async {
    await _pumpAndCapture(
      tester,
      _app(
        home: DictionaryScreen(chat: _designRoom()),
        overrides: [
          dictionaryProvider.overrideWith(
            () => _FakeDictionaryController(_dictState),
          ),
        ],
      ),
      '08_code_words',
    );
  });
}

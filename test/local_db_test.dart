import 'package:chat_app/db/local_db.dart';
import 'package:chat_app/models/chat.dart';
import 'package:chat_app/models/message.dart';
import 'package:chat_app/models/user.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

ChatSummary _summary(
  String id, {
  DateTime? updatedAt,
  DateTime? lastAt,
  bool muted = false,
}) => ChatSummary(
  id: id,
  name: 'Room $id',
  access: 'public',
  updatedAt: updatedAt,
  mutedByUser: muted,
  lastMessage: lastAt == null
      ? null
      : ChatLastMessage(content: 'last in $id', sentAt: lastAt),
);

ChatMessage _message(
  String? id,
  DateTime at, {
  String content = 'hello',
  String? pendingId,
  bool failed = false,
}) => ChatMessage(
  id: id,
  content: content,
  createdAt: at,
  author: const ChatUser(username: 'alice'),
  pendingId: pendingId,
  sendFailed: failed,
);

void main() {
  late LocalDb db;

  setUp(() => db = LocalDb(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('ChatListDao', () {
    test('orders by (lastMessageAt ?? updatedAt) descending', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.chatListDao.upsertChats([
        _summary('older', updatedAt: t0),
        _summary('bumped', updatedAt: t0, lastAt: t0.add(const Duration(minutes: 5))),
        _summary('newest', updatedAt: t0.add(const Duration(minutes: 1))),
      ]);
      final rows = await db.chatListDao.all();
      expect(rows.map((c) => c.id).toList(), ['bumped', 'newest', 'older']);
    });

    test('upsert replaces the stored payload for the same id', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.chatListDao.upsertChats([_summary('c1', updatedAt: t0)]);
      await db.chatListDao.upsertChats([_summary('c1', updatedAt: t0, muted: true)]);
      final rows = await db.chatListDao.all();
      expect(rows, hasLength(1));
      expect(rows.single.mutedByUser, isTrue);
    });

    test('replaceAllChats removes rows missing from the new list', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.chatListDao
          .upsertChats([_summary('a', updatedAt: t0), _summary('b', updatedAt: t0)]);
      await db.chatListDao
          .replaceAllChats([_summary('b', updatedAt: t0), _summary('c', updatedAt: t0)]);
      final ids = (await db.chatListDao.all()).map((c) => c.id).toSet();
      expect(ids, {'b', 'c'});
    });

    test('deleteChat removes one row', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.chatListDao
          .upsertChats([_summary('a', updatedAt: t0), _summary('b', updatedAt: t0)]);
      await db.chatListDao.deleteChat('a');
      expect((await db.chatListDao.all()).map((c) => c.id), ['b']);
    });
  });

  group('MessageDao', () {
    test('skips optimistic and failed rows and dedupes by id', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.messageDao.upsertMessages('c1', [
        _message('m1', t0, content: 'first'),
        _message(null, t0, content: 'pending', pendingId: 'p1'),
        _message('m2', t0, content: 'failed', failed: true),
      ]);
      expect(await db.messageDao.countForChat('c1'), 1);

      await db.messageDao.upsertMessages('c1', [_message('m1', t0, content: 'edited')]);
      final page = await db.messageDao.newestPage('c1', 10);
      expect(page.messages, hasLength(1));
      expect(page.messages.single.content, 'edited');
    });

    test('newestPage is chronological with more/nextCursor', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.messageDao.upsertMessages('c1', [
        for (var i = 1; i <= 5; i++)
          _message('m$i', t0.add(Duration(minutes: i)), content: 'msg $i'),
      ]);

      final page = await db.messageDao.newestPage('c1', 2);
      expect(page.messages.map((m) => m.id).toList(), ['m4', 'm5']);
      expect(page.more, isTrue);
      expect(page.nextCursor, 'm4');
    });

    test('olderPage walks backwards with the keyset cursor', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.messageDao.upsertMessages('c1', [
        for (var i = 1; i <= 5; i++)
          _message('m$i', t0.add(Duration(minutes: i)), content: 'msg $i'),
      ]);

      final page2 = await db.messageDao.olderPage('c1', 'm4', 2);
      expect(page2.messages.map((m) => m.id).toList(), ['m2', 'm3']);
      expect(page2.more, isTrue);
      expect(page2.nextCursor, 'm2');

      final page3 = await db.messageDao.olderPage('c1', 'm2', 2);
      expect(page3.messages.map((m) => m.id).toList(), ['m1']);
      expect(page3.more, isFalse);
      expect(page3.nextCursor, isNull);
    });

    test('olderPage breaks same-millisecond ties by id descending', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.messageDao.upsertMessages('c2', [
        _message('a', t0, content: 'a'),
        _message('b', t0, content: 'b'),
        _message('c', t0.add(const Duration(milliseconds: 1)), content: 'c'),
      ]);

      // Newest order is c, b, a: a page older than 'b' must contain only 'a'.
      final older = await db.messageDao.olderPage('c2', 'b', 5);
      expect(older.messages.map((m) => m.id).toList(), ['a']);
      expect(older.more, isFalse);
    });

    test('isolates chats and counts per chat', () async {
      final t0 = DateTime(2026, 1, 1, 12);
      await db.messageDao.upsertMessages('c1', [
        _message('m1', t0),
        _message('m2', t0.add(const Duration(minutes: 1))),
      ]);
      await db.messageDao.upsertMessages('c2', [_message('m3', t0)]);

      expect(await db.messageDao.countForChat('c1'), 2);
      expect(await db.messageDao.countForChat('c2'), 1);
      expect(await db.messageDao.countForChat('nope'), 0);
      final page = await db.messageDao.newestPage('c2', 10);
      expect(page.messages.map((m) => m.id).toList(), ['m3']);
    });
  });
}

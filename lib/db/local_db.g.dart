// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $ChatListRowsTable extends ChatListRows
    with TableInfo<$ChatListRowsTable, ChatListRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatListRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastMessageAtMsMeta = const VerificationMeta(
    'lastMessageAtMs',
  );
  @override
  late final GeneratedColumn<int> lastMessageAtMs = GeneratedColumn<int>(
    'last_message_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDmMeta = const VerificationMeta('isDm');
  @override
  late final GeneratedColumn<bool> isDm = GeneratedColumn<bool>(
    'is_dm',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dm" IN (0, 1))',
    ),
  );
  static const VerificationMeta _mutedByUserMeta = const VerificationMeta(
    'mutedByUser',
  );
  @override
  late final GeneratedColumn<bool> mutedByUser = GeneratedColumn<bool>(
    'muted_by_user',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted_by_user" IN (0, 1))',
    ),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAtMs,
    lastMessageAtMs,
    isDm,
    mutedByUser,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_list_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatListRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('last_message_at_ms')) {
      context.handle(
        _lastMessageAtMsMeta,
        lastMessageAtMs.isAcceptableOrUnknown(
          data['last_message_at_ms']!,
          _lastMessageAtMsMeta,
        ),
      );
    }
    if (data.containsKey('is_dm')) {
      context.handle(
        _isDmMeta,
        isDm.isAcceptableOrUnknown(data['is_dm']!, _isDmMeta),
      );
    } else if (isInserting) {
      context.missing(_isDmMeta);
    }
    if (data.containsKey('muted_by_user')) {
      context.handle(
        _mutedByUserMeta,
        mutedByUser.isAcceptableOrUnknown(
          data['muted_by_user']!,
          _mutedByUserMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mutedByUserMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatListRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatListRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      lastMessageAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_message_at_ms'],
      ),
      isDm: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dm'],
      )!,
      mutedByUser: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted_by_user'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ChatListRowsTable createAlias(String alias) {
    return $ChatListRowsTable(attachedDatabase, alias);
  }
}

class ChatListRow extends DataClass implements Insertable<ChatListRow> {
  /// Backend chat id (uuid or dmKey).
  final String id;

  /// `updatedAt` from the summary, as epoch-ms — the server's change marker
  /// for delta sync later (C1 contract: `GET /chats?since=`).
  final int updatedAtMs;

  /// `lastMessage.sentAt` epoch-ms if present, else null. The list is
  /// displayed by recency of (lastMessageAtMs ?? updatedAtMs), mirroring
  /// `reduceChatList`'s sort.
  final int? lastMessageAtMs;
  final bool isDm;

  /// Indexed mirror flags so future UI can filter without decoding payloads.
  final bool mutedByUser;

  /// Full [ChatSummary.toJson] JSON.
  final String payload;
  const ChatListRow({
    required this.id,
    required this.updatedAtMs,
    this.lastMessageAtMs,
    required this.isDm,
    required this.mutedByUser,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || lastMessageAtMs != null) {
      map['last_message_at_ms'] = Variable<int>(lastMessageAtMs);
    }
    map['is_dm'] = Variable<bool>(isDm);
    map['muted_by_user'] = Variable<bool>(mutedByUser);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ChatListRowsCompanion toCompanion(bool nullToAbsent) {
    return ChatListRowsCompanion(
      id: Value(id),
      updatedAtMs: Value(updatedAtMs),
      lastMessageAtMs: lastMessageAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageAtMs),
      isDm: Value(isDm),
      mutedByUser: Value(mutedByUser),
      payload: Value(payload),
    );
  }

  factory ChatListRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatListRow(
      id: serializer.fromJson<String>(json['id']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      lastMessageAtMs: serializer.fromJson<int?>(json['lastMessageAtMs']),
      isDm: serializer.fromJson<bool>(json['isDm']),
      mutedByUser: serializer.fromJson<bool>(json['mutedByUser']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'lastMessageAtMs': serializer.toJson<int?>(lastMessageAtMs),
      'isDm': serializer.toJson<bool>(isDm),
      'mutedByUser': serializer.toJson<bool>(mutedByUser),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ChatListRow copyWith({
    String? id,
    int? updatedAtMs,
    Value<int?> lastMessageAtMs = const Value.absent(),
    bool? isDm,
    bool? mutedByUser,
    String? payload,
  }) => ChatListRow(
    id: id ?? this.id,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    lastMessageAtMs: lastMessageAtMs.present
        ? lastMessageAtMs.value
        : this.lastMessageAtMs,
    isDm: isDm ?? this.isDm,
    mutedByUser: mutedByUser ?? this.mutedByUser,
    payload: payload ?? this.payload,
  );
  ChatListRow copyWithCompanion(ChatListRowsCompanion data) {
    return ChatListRow(
      id: data.id.present ? data.id.value : this.id,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      lastMessageAtMs: data.lastMessageAtMs.present
          ? data.lastMessageAtMs.value
          : this.lastMessageAtMs,
      isDm: data.isDm.present ? data.isDm.value : this.isDm,
      mutedByUser: data.mutedByUser.present
          ? data.mutedByUser.value
          : this.mutedByUser,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatListRow(')
          ..write('id: $id, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('lastMessageAtMs: $lastMessageAtMs, ')
          ..write('isDm: $isDm, ')
          ..write('mutedByUser: $mutedByUser, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, updatedAtMs, lastMessageAtMs, isDm, mutedByUser, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatListRow &&
          other.id == this.id &&
          other.updatedAtMs == this.updatedAtMs &&
          other.lastMessageAtMs == this.lastMessageAtMs &&
          other.isDm == this.isDm &&
          other.mutedByUser == this.mutedByUser &&
          other.payload == this.payload);
}

class ChatListRowsCompanion extends UpdateCompanion<ChatListRow> {
  final Value<String> id;
  final Value<int> updatedAtMs;
  final Value<int?> lastMessageAtMs;
  final Value<bool> isDm;
  final Value<bool> mutedByUser;
  final Value<String> payload;
  final Value<int> rowid;
  const ChatListRowsCompanion({
    this.id = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.lastMessageAtMs = const Value.absent(),
    this.isDm = const Value.absent(),
    this.mutedByUser = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatListRowsCompanion.insert({
    required String id,
    required int updatedAtMs,
    this.lastMessageAtMs = const Value.absent(),
    required bool isDm,
    required bool mutedByUser,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAtMs = Value(updatedAtMs),
       isDm = Value(isDm),
       mutedByUser = Value(mutedByUser),
       payload = Value(payload);
  static Insertable<ChatListRow> custom({
    Expression<String>? id,
    Expression<int>? updatedAtMs,
    Expression<int>? lastMessageAtMs,
    Expression<bool>? isDm,
    Expression<bool>? mutedByUser,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (lastMessageAtMs != null) 'last_message_at_ms': lastMessageAtMs,
      if (isDm != null) 'is_dm': isDm,
      if (mutedByUser != null) 'muted_by_user': mutedByUser,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatListRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAtMs,
    Value<int?>? lastMessageAtMs,
    Value<bool>? isDm,
    Value<bool>? mutedByUser,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ChatListRowsCompanion(
      id: id ?? this.id,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      lastMessageAtMs: lastMessageAtMs ?? this.lastMessageAtMs,
      isDm: isDm ?? this.isDm,
      mutedByUser: mutedByUser ?? this.mutedByUser,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (lastMessageAtMs.present) {
      map['last_message_at_ms'] = Variable<int>(lastMessageAtMs.value);
    }
    if (isDm.present) {
      map['is_dm'] = Variable<bool>(isDm.value);
    }
    if (mutedByUser.present) {
      map['muted_by_user'] = Variable<bool>(mutedByUser.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatListRowsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('lastMessageAtMs: $lastMessageAtMs, ')
          ..write('isDm: $isDm, ')
          ..write('mutedByUser: $mutedByUser, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageRowsTable extends MessageRows
    with TableInfo<$MessageRowsTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, chatId, createdAtMs, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $MessageRowsTable createAlias(String alias) {
    return $MessageRowsTable(attachedDatabase, alias);
  }
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  /// Server message id. Optimistic rows (`pending-…`) are skipped on write.
  final String id;
  final String chatId;

  /// Epoch-ms creation time — the keyset pagination field, matching the
  /// backend's `(createdAt, _id)` ordering (C1/smoke semantics).
  final int createdAtMs;

  /// Full [ChatMessage.toJson] JSON (decoded via `ChatMessage.fromWs`, the
  /// same path today's ChatCache room pages use).
  final String payload;
  const MessageRow({
    required this.id,
    required this.chatId,
    required this.createdAtMs,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  MessageRowsCompanion toCompanion(bool nullToAbsent) {
    return MessageRowsCompanion(
      id: Value(id),
      chatId: Value(chatId),
      createdAtMs: Value(createdAtMs),
      payload: Value(payload),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'payload': serializer.toJson<String>(payload),
    };
  }

  MessageRow copyWith({
    String? id,
    String? chatId,
    int? createdAtMs,
    String? payload,
  }) => MessageRow(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    payload: payload ?? this.payload,
  );
  MessageRow copyWithCompanion(MessageRowsCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chatId, createdAtMs, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.createdAtMs == this.createdAtMs &&
          other.payload == this.payload);
}

class MessageRowsCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<int> createdAtMs;
  final Value<String> payload;
  final Value<int> rowid;
  const MessageRowsCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageRowsCompanion.insert({
    required String id,
    required String chatId,
    required int createdAtMs,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       createdAtMs = Value(createdAtMs),
       payload = Value(payload);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<int>? createdAtMs,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<int>? createdAtMs,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return MessageRowsCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageRowsCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $ChatListRowsTable chatListRows = $ChatListRowsTable(this);
  late final $MessageRowsTable messageRows = $MessageRowsTable(this);
  late final Index msgChatTime = Index(
    'msg_chat_time',
    'CREATE INDEX msg_chat_time ON message_rows (chat_id, created_at_ms)',
  );
  late final ChatListDao chatListDao = ChatListDao(this as LocalDb);
  late final MessageDao messageDao = MessageDao(this as LocalDb);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    chatListRows,
    messageRows,
    msgChatTime,
  ];
}

typedef $$ChatListRowsTableCreateCompanionBuilder =
    ChatListRowsCompanion Function({
      required String id,
      required int updatedAtMs,
      Value<int?> lastMessageAtMs,
      required bool isDm,
      required bool mutedByUser,
      required String payload,
      Value<int> rowid,
    });
typedef $$ChatListRowsTableUpdateCompanionBuilder =
    ChatListRowsCompanion Function({
      Value<String> id,
      Value<int> updatedAtMs,
      Value<int?> lastMessageAtMs,
      Value<bool> isDm,
      Value<bool> mutedByUser,
      Value<String> payload,
      Value<int> rowid,
    });

class $$ChatListRowsTableFilterComposer
    extends Composer<_$LocalDb, $ChatListRowsTable> {
  $$ChatListRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastMessageAtMs => $composableBuilder(
    column: $table.lastMessageAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDm => $composableBuilder(
    column: $table.isDm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mutedByUser => $composableBuilder(
    column: $table.mutedByUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatListRowsTableOrderingComposer
    extends Composer<_$LocalDb, $ChatListRowsTable> {
  $$ChatListRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastMessageAtMs => $composableBuilder(
    column: $table.lastMessageAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDm => $composableBuilder(
    column: $table.isDm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mutedByUser => $composableBuilder(
    column: $table.mutedByUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatListRowsTableAnnotationComposer
    extends Composer<_$LocalDb, $ChatListRowsTable> {
  $$ChatListRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastMessageAtMs => $composableBuilder(
    column: $table.lastMessageAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDm =>
      $composableBuilder(column: $table.isDm, builder: (column) => column);

  GeneratedColumn<bool> get mutedByUser => $composableBuilder(
    column: $table.mutedByUser,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$ChatListRowsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $ChatListRowsTable,
          ChatListRow,
          $$ChatListRowsTableFilterComposer,
          $$ChatListRowsTableOrderingComposer,
          $$ChatListRowsTableAnnotationComposer,
          $$ChatListRowsTableCreateCompanionBuilder,
          $$ChatListRowsTableUpdateCompanionBuilder,
          (
            ChatListRow,
            BaseReferences<_$LocalDb, $ChatListRowsTable, ChatListRow>,
          ),
          ChatListRow,
          PrefetchHooks Function()
        > {
  $$ChatListRowsTableTableManager(_$LocalDb db, $ChatListRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatListRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatListRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatListRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int?> lastMessageAtMs = const Value.absent(),
                Value<bool> isDm = const Value.absent(),
                Value<bool> mutedByUser = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatListRowsCompanion(
                id: id,
                updatedAtMs: updatedAtMs,
                lastMessageAtMs: lastMessageAtMs,
                isDm: isDm,
                mutedByUser: mutedByUser,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAtMs,
                Value<int?> lastMessageAtMs = const Value.absent(),
                required bool isDm,
                required bool mutedByUser,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ChatListRowsCompanion.insert(
                id: id,
                updatedAtMs: updatedAtMs,
                lastMessageAtMs: lastMessageAtMs,
                isDm: isDm,
                mutedByUser: mutedByUser,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatListRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $ChatListRowsTable,
      ChatListRow,
      $$ChatListRowsTableFilterComposer,
      $$ChatListRowsTableOrderingComposer,
      $$ChatListRowsTableAnnotationComposer,
      $$ChatListRowsTableCreateCompanionBuilder,
      $$ChatListRowsTableUpdateCompanionBuilder,
      (ChatListRow, BaseReferences<_$LocalDb, $ChatListRowsTable, ChatListRow>),
      ChatListRow,
      PrefetchHooks Function()
    >;
typedef $$MessageRowsTableCreateCompanionBuilder =
    MessageRowsCompanion Function({
      required String id,
      required String chatId,
      required int createdAtMs,
      required String payload,
      Value<int> rowid,
    });
typedef $$MessageRowsTableUpdateCompanionBuilder =
    MessageRowsCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<int> createdAtMs,
      Value<String> payload,
      Value<int> rowid,
    });

class $$MessageRowsTableFilterComposer
    extends Composer<_$LocalDb, $MessageRowsTable> {
  $$MessageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessageRowsTableOrderingComposer
    extends Composer<_$LocalDb, $MessageRowsTable> {
  $$MessageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessageRowsTableAnnotationComposer
    extends Composer<_$LocalDb, $MessageRowsTable> {
  $$MessageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$MessageRowsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $MessageRowsTable,
          MessageRow,
          $$MessageRowsTableFilterComposer,
          $$MessageRowsTableOrderingComposer,
          $$MessageRowsTableAnnotationComposer,
          $$MessageRowsTableCreateCompanionBuilder,
          $$MessageRowsTableUpdateCompanionBuilder,
          (
            MessageRow,
            BaseReferences<_$LocalDb, $MessageRowsTable, MessageRow>,
          ),
          MessageRow,
          PrefetchHooks Function()
        > {
  $$MessageRowsTableTableManager(_$LocalDb db, $MessageRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageRowsCompanion(
                id: id,
                chatId: chatId,
                createdAtMs: createdAtMs,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required int createdAtMs,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => MessageRowsCompanion.insert(
                id: id,
                chatId: chatId,
                createdAtMs: createdAtMs,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $MessageRowsTable,
      MessageRow,
      $$MessageRowsTableFilterComposer,
      $$MessageRowsTableOrderingComposer,
      $$MessageRowsTableAnnotationComposer,
      $$MessageRowsTableCreateCompanionBuilder,
      $$MessageRowsTableUpdateCompanionBuilder,
      (MessageRow, BaseReferences<_$LocalDb, $MessageRowsTable, MessageRow>),
      MessageRow,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$ChatListRowsTableTableManager get chatListRows =>
      $$ChatListRowsTableTableManager(_db, _db.chatListRows);
  $$MessageRowsTableTableManager get messageRows =>
      $$MessageRowsTableTableManager(_db, _db.messageRows);
}

mixin _$ChatListDaoMixin on DatabaseAccessor<LocalDb> {
  $ChatListRowsTable get chatListRows => attachedDatabase.chatListRows;
  ChatListDaoManager get managers => ChatListDaoManager(this);
}

class ChatListDaoManager {
  final _$ChatListDaoMixin _db;
  ChatListDaoManager(this._db);
  $$ChatListRowsTableTableManager get chatListRows =>
      $$ChatListRowsTableTableManager(_db.attachedDatabase, _db.chatListRows);
}

mixin _$MessageDaoMixin on DatabaseAccessor<LocalDb> {
  $MessageRowsTable get messageRows => attachedDatabase.messageRows;
  MessageDaoManager get managers => MessageDaoManager(this);
}

class MessageDaoManager {
  final _$MessageDaoMixin _db;
  MessageDaoManager(this._db);
  $$MessageRowsTableTableManager get messageRows =>
      $$MessageRowsTableTableManager(_db.attachedDatabase, _db.messageRows);
}

import 'package:sqflite/sqflite.dart';

class DatabaseMigrations {
  static Future<void> createDatabase(
    Database db,
    int version,
  ) async {
    await _createConversationsTable(db);
    await _createChatMessagesTable(db);
    await _createToolExecutionsTable(db);

    await _createConnectionsTable(db);

    await _createInstallablesTable(db);

    await _createMemoriesTable(db);

    await _createSettingsTable(db);
  }

  static Future<void> upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (var version = oldVersion + 1;
        version <= newVersion;
        version++) {
      await _runMigration(
        db,
        version,
      );
    }
  }

  static Future<void> _runMigration(
    Database db,
    int version,
  ) async {
    switch (version) {
      case 2:
        // Future migration.
        break;

      default:
        break;
    }
  }

  // ============================================================
  // CHAT
  // ============================================================

  static Future<void> _createConversationsTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        last_message_at TEXT,
        metadata TEXT
      )
    ''');
  }

  static Future<void> _createChatMessagesTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        metadata TEXT,

        FOREIGN KEY (conversation_id)
          REFERENCES conversations(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_chat_messages_conversation_id
      ON chat_messages(conversation_id)
    ''');
  }

  static Future<void> _createToolExecutionsTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE tool_executions (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        message_id TEXT NOT NULL,
        tool_name TEXT NOT NULL,
        arguments TEXT NOT NULL,
        result TEXT,
        error TEXT,
        started_at TEXT NOT NULL,
        completed_at TEXT,

        FOREIGN KEY (conversation_id)
          REFERENCES conversations(id)
          ON DELETE CASCADE,

        FOREIGN KEY (message_id)
          REFERENCES chat_messages(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_tool_executions_conversation_id
      ON tool_executions(conversation_id)
    ''');
  }

  // ============================================================
  // CONNECTIONS
  // ============================================================

  static Future<void> _createConnectionsTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE connections (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        config TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        metadata TEXT
      )
    ''');
  }

  // ============================================================
  // INSTALLABLES
  // ============================================================

  static Future<void> _createInstallablesTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE installables (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        version TEXT NOT NULL,
        description TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        source TEXT NOT NULL,
        manifest TEXT NOT NULL,
        installed_at TEXT NOT NULL,
        updated_at TEXT,
        metadata TEXT
      )
    ''');
  }

  // ============================================================
  // MEMORY
  // ============================================================

  static Future<void> _createMemoriesTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE memories (
        id TEXT PRIMARY KEY,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        scope TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_memories_type
      ON memories(type)
    ''');

    await db.execute('''
      CREATE INDEX idx_memories_scope
      ON memories(scope)
    ''');
  }

  // ============================================================
  // SETTINGS
  // ============================================================

  static Future<void> _createSettingsTable(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY,
        theme_mode TEXT NOT NULL,
        llm_provider TEXT NOT NULL,
        llm_base_url TEXT,
        llm_model TEXT,
        enable_memory INTEGER NOT NULL DEFAULT 1,
        enable_notifications INTEGER NOT NULL DEFAULT 1,
        metadata TEXT
      )
    ''');
  }
}
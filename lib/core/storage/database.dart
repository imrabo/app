import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../logging/logger.dart';

class AppDatabase {
  static const String databaseName = 'imrabo.db';
  static const int databaseVersion = 6;

  Database? _database;
  Future<Database>? _opening;

  AppDatabase();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    // Prevent multiple simultaneous database openings.
    final opening = _opening;

    if (opening != null) {
      return opening;
    }

    final future = _openDatabase();
    _opening = future;

    try {
      final db = await future;
      _database = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, databaseName);

    logger.debug('Resolved database path', metadata: {'path': path});

    try {
      return await openDatabase(
        path,
        version: databaseVersion,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to open database',
        metadata: {
          'database': databaseName,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  Future<void> _onConfigure(Database db) async {
    logger.debug('Configuring database', metadata: {'foreignKeys': true});

    await db.execute('PRAGMA foreign_keys = ON');

    logger.debug('Database configured');
  }

  Future<void> _onCreate(Database db, int version) async {
    logger.info('Creating database schema', metadata: {'version': version});

    await _createCoreTables(db);
    await _createMcpTables(db);
    await _createLlmConfigTable(db);
    await _createSubAgentTable(db);
    await _createActivityTable(db);
    await _createIndexes(db);

    logger.info(
      'Database schema created successfully',
      metadata: {'version': version},
    );
  }

  Future<void> _createCoreTables(Database db) async {
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        last_message_at TEXT,
        metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        metadata TEXT,
        FOREIGN KEY (conversation_id)
          REFERENCES conversations (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE tool_executions (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        message_id TEXT,
        tool_name TEXT NOT NULL,
        arguments TEXT NOT NULL,
        result TEXT,
        error TEXT,
        started_at TEXT NOT NULL,
        completed_at TEXT,
        FOREIGN KEY (conversation_id)
          REFERENCES conversations (id)
          ON DELETE CASCADE,
        FOREIGN KEY (message_id)
          REFERENCES chat_messages (id)
          ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE memories (
        id TEXT PRIMARY KEY,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        scope TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id TEXT PRIMARY KEY,
        theme_mode TEXT NOT NULL,
        llm_provider TEXT NOT NULL,
        llm_base_url TEXT,
        llm_model TEXT,
        enable_memory INTEGER NOT NULL DEFAULT 1,
        enable_notifications INTEGER NOT NULL DEFAULT 1,
        metadata TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE connections (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        config TEXT NOT NULL,
        metadata TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    logger.info('Core database tables created');
  }

  Future<void> _createMcpTables(Database db) async {
    await db.execute('''
      CREATE TABLE mcp_servers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        url TEXT NOT NULL,
        transport TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        metadata TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mcp_tools (
        id TEXT PRIMARY KEY,
        server_id TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        input_schema TEXT,
        discovered_at TEXT NOT NULL,
        metadata TEXT,
        FOREIGN KEY (server_id)
          REFERENCES mcp_servers (id)
          ON DELETE CASCADE,
        UNIQUE (server_id, name)
      )
    ''');

    // Preserve historical connection events even after a server
    // configuration is deleted.
    await db.execute('''
      CREATE TABLE mcp_connection_logs (
        id TEXT PRIMARY KEY,
        server_id TEXT NOT NULL,
        server_name TEXT,
        event TEXT NOT NULL,
        error TEXT,
        created_at TEXT NOT NULL,
        metadata TEXT
      )
    ''');

    logger.info('MCP database tables created');
  }

  Future<void> _createLlmConfigTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS llm_configs (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        provider TEXT NOT NULL,
        base_url TEXT,
        model TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createSubAgentTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sub_agents (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        instructions TEXT NOT NULL,
        config_json TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        schema_version INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sub_agents_enabled ON sub_agents(enabled)',
    );
  }

  Future<void> _createActivityTable(Database db) async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS activity_events (id TEXT PRIMARY KEY, conversation_id TEXT NOT NULL, request_id TEXT NOT NULL, type TEXT NOT NULL, title TEXT NOT NULL, status TEXT NOT NULL, created_at TEXT NOT NULL, details TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_activity_events_created ON activity_events(created_at)',
    );
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX idx_chat_messages_conversation
      ON chat_messages(conversation_id, created_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_tool_executions_conversation
      ON tool_executions(conversation_id, started_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_mcp_tools_server
      ON mcp_tools(server_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_mcp_connection_logs_server
      ON mcp_connection_logs(server_id, created_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_mcp_servers_enabled
      ON mcp_servers(enabled)
    ''');

    logger.debug('Database indexes created');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    logger.info(
      'Upgrading database',
      metadata: {'oldVersion': oldVersion, 'newVersion': newVersion},
    );

    if (oldVersion < 2) {
      await db.execute('ALTER TABLE memories ADD COLUMN metadata TEXT');

      logger.info('Migrated memories metadata');
    }

    if (oldVersion < 3) {
      await _createMcpTables(db);

      logger.info('Migrated MCP database tables');
    }

    if (oldVersion < 4) {
      await _createLlmConfigTable(db);
      logger.info('Migrated local LLM configuration profiles');
    }

    if (oldVersion < 5) {
      await _createSubAgentTable(db);
      logger.info('Migrated local sub-agent definitions');
    }
    if (oldVersion < 6) await _createActivityTable(db);

    await _createIndexes(db);

    logger.info(
      'Database upgrade completed',
      metadata: {'oldVersion': oldVersion, 'newVersion': newVersion},
    );
  }

  /// Execute multiple database operations atomically.
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;

    logger.debug('Starting database transaction');

    try {
      final result = await db.transaction(action);

      logger.debug('Database transaction completed');

      return result;
    } catch (error, stackTrace) {
      logger.error(
        'Database transaction failed',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> close() async {
    final opening = _opening;

    if (opening != null) {
      try {
        await opening;
      } catch (_) {
        // Opening failure is already logged.
      }
    }

    final db = _database;

    if (db == null) {
      logger.debug(
        'Database close requested but database is not open',
        metadata: {'database': databaseName},
      );
      return;
    }

    try {
      logger.info('Closing database', metadata: {'database': databaseName});

      await db.close();

      _database = null;

      logger.info('Database closed successfully');
    } catch (error, stackTrace) {
      logger.error(
        'Failed to close database',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  /// Explicitly deletes the entire application database.
  ///
  /// Never call this during normal application initialization.
  Future<void> deleteDatabase() async {
    logger.warning(
      'Database deletion requested',
      metadata: {'database': databaseName},
    );

    await close();

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, databaseName);

    try {
      await databaseFactory.deleteDatabase(path);

      logger.info(
        'Database deleted successfully',
        metadata: {'database': databaseName},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to delete database',
        metadata: {
          'database': databaseName,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}

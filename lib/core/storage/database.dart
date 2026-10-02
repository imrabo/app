import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../logging/logger.dart';

class AppDatabase {
  static const String databaseName = 'imrabo.db';
  static const int databaseVersion = 2;

  Database? _database;

  AppDatabase();

  Future<Database> get database async {
    if (_database != null) {
      logger.debug(
        'Database already initialized',
        metadata: {'database': databaseName},
      );

      return _database!;
    }

    logger.info(
      'Opening database',
      metadata: {'database': databaseName, 'version': databaseVersion},
    );

    try {
      _database = await _openDatabase();

      logger.info(
        'Database opened successfully',
        metadata: {'database': databaseName, 'version': databaseVersion},
      );

      return _database!;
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

  Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, databaseName);

    logger.debug('Resolved database path', metadata: {'path': path});

    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    logger.debug('Configuring database', metadata: {'foreignKeys': true});

    await db.execute('PRAGMA foreign_keys = ON');

    logger.debug('Database configured');
  }

  Future<void> _onCreate(Database db, int version) async {
    logger.info('Creating database schema', metadata: {'version': version});

    /*
     * Conversations
     */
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

    logger.debug('Created conversations table');

    /*
     * Chat messages
     */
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

    logger.debug('Created chat_messages table');

    /*
     * Tool executions
     */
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

    logger.debug('Created tool_executions table');

    /*
     * Memories
     */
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

    logger.debug('Created memories table');

    /*
     * Settings
     */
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

    logger.debug('Created settings table');

    /*
     * Connections
     */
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

    logger.debug('Created connections table');

    logger.info(
      'Database schema created successfully',
      metadata: {'version': version},
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    logger.info(
      'Upgrading database',
      metadata: {'oldVersion': oldVersion, 'newVersion': newVersion},
    );

    if (oldVersion < 2) {
      await db.execute('ALTER TABLE memories ADD COLUMN metadata TEXT');
    }

    logger.info(
      'Database upgrade completed',
      metadata: {'oldVersion': oldVersion, 'newVersion': newVersion},
    );
  }

  Future<void> close() async {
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

      logger.info(
        'Database closed successfully',
        metadata: {'database': databaseName},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to close database',
        metadata: {
          'database': databaseName,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> deleteDatabase() async {
    logger.warning('Deleting database', metadata: {'database': databaseName});

    await close();

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, databaseName);

    try {
      await databaseFactory.deleteDatabase(path);

      logger.info(
        'Database deleted successfully',
        metadata: {'database': databaseName, 'path': path},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to delete database',
        metadata: {
          'database': databaseName,
          'path': path,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}

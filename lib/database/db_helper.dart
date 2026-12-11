import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/setoran_model.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();

  static Database? _database;
  static Future<Database>? _databaseFuture;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    // Hindari membuka database berkali-kali secara bersamaan
    if (_databaseFuture != null) {
      return _databaseFuture!;
    }

    _databaseFuture = _initDB('bank_sampah.db');

    try {
      _database = await _databaseFuture!;
      return _database!;
    } finally {
      _databaseFuture = null;
    }
  }

  Future<Database> _initDB(String fileName) async {
    final String path;

    if (kIsWeb) {
      // Chrome menggunakan nama database langsung
      path = fileName;
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, fileName);
    }

    return openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE setoran_sampah (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        nama_penyetor TEXT NOT NULL,
        jenis_sampah TEXT NOT NULL,
        berat_kg REAL NOT NULL,
        poin INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        is_deleted INTEGER DEFAULT 0,
        sync_status TEXT DEFAULT 'pending'
      )
    ''');
  }

  Future<void> insertSetoran(Setoran setoran) async {
    final db = await database;

    await db.insert(
      'setoran_sampah',
      setoran.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Setoran>> getSetoran(String userId) async {
    final db = await database;

    final result = await db.query(
      'setoran_sampah',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return result.map((e) => Setoran.fromMap(e)).toList();
  }

  Future<void> updateSetoran(Setoran setoran) async {
    final db = await database;

    await db.update(
      'setoran_sampah',
      setoran.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [setoran.id, setoran.userId],
    );
  }

  Future<void> deleteSetoran(String id, String userId) async {
    final db = await database;

    await db.update(
      'setoran_sampah',
      {
        'is_deleted': 1,
        'sync_status': 'pending',
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<void> restoreSetoran(String id, String userId) async {
    final db = await database;

    await db.update(
      'setoran_sampah',
      {
        'is_deleted': 0,
        'sync_status': 'pending',
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<List<Setoran>> getPendingSetoran(String userId) async {
    final db = await database;

    final result = await db.query(
      'setoran_sampah',
      where: "user_id = ? AND sync_status = 'pending'",
      whereArgs: [userId],
    );

    return result.map((e) => Setoran.fromMap(e)).toList();
  }

  Future<int> getTotalPending(String userId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM setoran_sampah
      WHERE user_id = ?
      AND sync_status = 'pending'
      AND is_deleted = 0
      ''',
      [userId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getTotalBerat(String userId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT SUM(berat_kg) AS total
      FROM setoran_sampah
      WHERE user_id = ? AND is_deleted = 0
      ''',
      [userId],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalTarget(String userId) {
    return getTotalBerat(userId);
  }

  Future<void> markSynced(String id) async {
    final db = await database;

    await db.update(
      'setoran_sampah',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDelete(String id) async {
    final db = await database;

    await db.delete(
      'setoran_sampah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

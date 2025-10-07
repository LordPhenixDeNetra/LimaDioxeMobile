import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/cotisation.dart';
import '../models/participant.dart';
import '../models/versement.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize sqflite_ffi for desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'lima_dioxe.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Table des cotisations
    await db.execute('''
      CREATE TABLE cotisations (
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        objectif REAL NOT NULL,
        dateLimite INTEGER,
        dateCreation INTEGER NOT NULL,
        description TEXT
      )
    ''');

    // Table des participants
    await db.execute('''
      CREATE TABLE participants (
        id TEXT PRIMARY KEY,
        cotisationId TEXT NOT NULL,
        nom TEXT NOT NULL,
        telephone TEXT,
        email TEXT,
        dateAjout INTEGER NOT NULL,
        FOREIGN KEY (cotisationId) REFERENCES cotisations (id) ON DELETE CASCADE
      )
    ''');

    // Table des versements
    await db.execute('''
      CREATE TABLE versements (
        id TEXT PRIMARY KEY,
        participantId TEXT NOT NULL,
        montant REAL NOT NULL,
        dateVersement INTEGER NOT NULL,
        moyenPaiement TEXT NOT NULL,
        commentaire TEXT,
        FOREIGN KEY (participantId) REFERENCES participants (id) ON DELETE CASCADE
      )
    ''');

    // Index pour améliorer les performances
    await db.execute('CREATE INDEX idx_participants_cotisation ON participants(cotisationId)');
    await db.execute('CREATE INDEX idx_versements_participant ON versements(participantId)');
    await db.execute('CREATE INDEX idx_versements_date ON versements(dateVersement)');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    // Gestion des migrations futures
    if (oldVersion < newVersion) {
      // Ajouter ici les migrations selon les versions
    }
  }

  // ==================== COTISATIONS ====================

  Future<String> insertCotisation(Cotisation cotisation) async {
    final db = await database;
    await db.insert('cotisations', cotisation.toMap());
    return cotisation.id;
  }

  Future<List<Cotisation>> getAllCotisations() async {
    final db = await database;
    final maps = await db.query(
      'cotisations',
      orderBy: 'dateCreation DESC',
    );
    return maps.map((map) => Cotisation.fromMap(map)).toList();
  }

  Future<Cotisation?> getCotisationById(String id) async {
    final db = await database;
    final maps = await db.query(
      'cotisations',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Cotisation.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateCotisation(Cotisation cotisation) async {
    final db = await database;
    return await db.update(
      'cotisations',
      cotisation.toMap(),
      where: 'id = ?',
      whereArgs: [cotisation.id],
    );
  }

  Future<int> deleteCotisation(String id) async {
    final db = await database;
    return await db.delete(
      'cotisations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== PARTICIPANTS ====================

  Future<String> insertParticipant(Participant participant) async {
    final db = await database;
    await db.insert('participants', participant.toMap());
    return participant.id;
  }

  Future<List<Participant>> getParticipantsByCotisation(String cotisationId) async {
    final db = await database;
    final maps = await db.query(
      'participants',
      where: 'cotisationId = ?',
      whereArgs: [cotisationId],
      orderBy: 'nom ASC',
    );
    return maps.map((map) => Participant.fromMap(map)).toList();
  }

  Future<Participant?> getParticipantById(String id) async {
    final db = await database;
    final maps = await db.query(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Participant.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateParticipant(Participant participant) async {
    final db = await database;
    return await db.update(
      'participants',
      participant.toMap(),
      where: 'id = ?',
      whereArgs: [participant.id],
    );
  }

  Future<int> deleteParticipant(String id) async {
    final db = await database;
    return await db.delete(
      'participants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== VERSEMENTS ====================

  Future<String> insertVersement(Versement versement) async {
    final db = await database;
    await db.insert('versements', versement.toMap());
    return versement.id;
  }

  Future<List<Versement>> getVersementsByParticipant(String participantId) async {
    final db = await database;
    final maps = await db.query(
      'versements',
      where: 'participantId = ?',
      whereArgs: [participantId],
      orderBy: 'dateVersement DESC',
    );
    return maps.map((map) => Versement.fromMap(map)).toList();
  }

  Future<List<Versement>> getVersementsByCotisation(String cotisationId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT v.* FROM versements v
      INNER JOIN participants p ON v.participantId = p.id
      WHERE p.cotisationId = ?
      ORDER BY v.dateVersement DESC
    ''', [cotisationId]);
    return maps.map((map) => Versement.fromMap(map)).toList();
  }

  Future<Versement?> getVersementById(String id) async {
    final db = await database;
    final maps = await db.query(
      'versements',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Versement.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateVersement(Versement versement) async {
    final db = await database;
    return await db.update(
      'versements',
      versement.toMap(),
      where: 'id = ?',
      whereArgs: [versement.id],
    );
  }

  Future<int> deleteVersement(String id) async {
    final db = await database;
    return await db.delete(
      'versements',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== STATISTIQUES ====================

  Future<double> getTotalVersementsByCotisation(String cotisationId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(v.montant) as total FROM versements v
      INNER JOIN participants p ON v.participantId = p.id
      WHERE p.cotisationId = ?
    ''', [cotisationId]);
    
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<double> getTotalVersementsByParticipant(String participantId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(montant) as total FROM versements
      WHERE participantId = ?
    ''', [participantId]);
    
    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<Map<String, double>> getVersementsParParticipant(String cotisationId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT p.id, p.nom, SUM(v.montant) as total
      FROM participants p
      LEFT JOIN versements v ON p.id = v.participantId
      WHERE p.cotisationId = ?
      GROUP BY p.id, p.nom
      ORDER BY total DESC
    ''', [cotisationId]);
    
    final Map<String, double> versements = {};
    for (final row in result) {
      versements[row['nom'] as String] = (row['total'] as double?) ?? 0.0;
    }
    return versements;
  }

  Future<int> getCountCotisations() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM cotisations');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getCountParticipants() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM participants');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getCountVersements() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM versements');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, dynamic>> getCotisationStats(String cotisationId) async {
    final db = await database;
    
    // Compter les participants
    final participantsResult = await db.rawQuery('''
      SELECT COUNT(*) as count FROM participants
      WHERE cotisationId = ?
    ''', [cotisationId]);
    final participantsCount = Sqflite.firstIntValue(participantsResult) ?? 0;
    
    // Calculer le total des versements
    final versementsResult = await db.rawQuery('''
      SELECT SUM(v.montant) as total FROM versements v
      INNER JOIN participants p ON v.participantId = p.id
      WHERE p.cotisationId = ?
    ''', [cotisationId]);
    final totalVersements = (versementsResult.first['total'] as double?) ?? 0.0;
    
    // Obtenir l'objectif de la cotisation
    final cotisationResult = await db.query(
      'cotisations',
      columns: ['objectif'],
      where: 'id = ?',
      whereArgs: [cotisationId],
    );
    final objectif = cotisationResult.isNotEmpty 
        ? (cotisationResult.first['objectif'] as double?) ?? 0.0 
        : 0.0;
    
    return {
      'participantsCount': participantsCount,
      'totalVersements': totalVersements,
      'objectif': objectif,
      'progression': objectif > 0 ? (totalVersements / objectif) * 100 : 0.0,
    };
  }

  Future<void> close() async {
    await closeDatabase();
  }

  // ==================== UTILITAIRES ====================

  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('versements');
      await txn.delete('participants');
      await txn.delete('cotisations');
    });
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'lima_dioxe.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
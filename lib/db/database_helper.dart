import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';
import '../data/plants_data.dart';
import '../data/conditions_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('florasana.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE plants ADD COLUMN precautions TEXT');
        }
        if (oldVersion < 3) {
          // Forzar re-sembrado de plantas al cambiar síntomas significativamente
          await db.execute('DELETE FROM plants');
          await _seedPlants(db);
          // También refrescar síntomas
          await db.execute('DELETE FROM symptoms');
          await _seedSymptoms(db);
        }
        if (oldVersion < 4) {
          // Refrescar condiciones crónicas
          await db.execute('DELETE FROM chronic_conditions');
          await _seedConditions(db);
        }
      },
    );
  }

  Future _createDB(Database db, int version) async {
    // Tabla plantas
    await db.execute('''
      CREATE TABLE plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        emoji TEXT,
        category TEXT,
        uses TEXT,
        preparation TEXT,
        symptoms TEXT,
        avoidWith TEXT,
        precautions TEXT,
        isLocal INTEGER DEFAULT 0,
        locality TEXT,
        scientificName TEXT,
        region TEXT,
        dosage TEXT
      )
    ''');

    // Tabla perfil de usuario
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        chronicConditions TEXT
      )
    ''');

    // Tabla enfermedades crónicas
    await db.execute('''
      CREATE TABLE chronic_conditions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT
      )
    ''');

    // Tabla síntomas
    await db.execute('''
      CREATE TABLE symptoms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT
      )
    ''');

    // Tabla historial de búsquedas
    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symptoms TEXT,
        results TEXT,
        date TEXT
      )
    ''');

    // Sembrar datos iniciales
    await _seedPlants(db);
    await _seedConditions(db);
    await _seedSymptoms(db);
  }

  Future _seedPlants(Database db) async {
    final batch = db.batch();
    for (final plant in kAllPlants) {
      batch.insert('plants', plant.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future _seedConditions(Database db) async {
    final batch = db.batch();
    for (final condition in kAllConditions) {
      batch.insert('chronic_conditions', condition.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future _seedSymptoms(Database db) async {
    final batch = db.batch();
    for (final entry in kSymptomsByCategory.entries) {
      for (final symptom in entry.value) {
        batch.insert('symptoms', {'name': symptom, 'category': entry.key});
      }
    }
    await batch.commit(noResult: true);
  }

  // ─── PLANTAS ───────────────────────────────────────────────────────────────

  Future<List<Plant>> getAllPlants() async {
    final db = await database;
    final maps = await db.query('plants', orderBy: 'name ASC');
    return maps.map((m) => Plant.fromMap(m)).toList();
  }

  Future<List<Plant>> searchPlants(String query) async {
    final db = await database;
    final maps = await db.query(
      'plants',
      where: 'name LIKE ? OR category LIKE ? OR uses LIKE ? OR symptoms LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return maps.map((m) => Plant.fromMap(m)).toList();
  }

  Future<List<Plant>> getLocalPlants() async {
    final db = await database;
    final maps = await db.query('plants', where: 'isLocal = 1', orderBy: 'name ASC');
    return maps.map((m) => Plant.fromMap(m)).toList();
  }

  Future<List<Plant>> getPlantsBySymptoms(List<String> symptoms) async {
    if (symptoms.isEmpty) return [];
    final allPlants = await getAllPlants();
    // Filtramos en Dart para mayor flexibilidad con CSV
    final result = allPlants.where((plant) {
      return plant.symptomList.any((s) => symptoms.contains(s));
    }).toList();
    // Ordenar por cantidad de coincidencias
    result.sort((a, b) {
      final aScore = a.symptomList.where((s) => symptoms.contains(s)).length;
      final bScore = b.symptomList.where((s) => symptoms.contains(s)).length;
      return bScore.compareTo(aScore);
    });
    return result;
  }

  Future<Plant?> getPlantById(int id) async {
    final db = await database;
    final maps = await db.query('plants', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Plant.fromMap(maps.first);
  }

  Future<Plant?> getPlantByName(String name) async {
    final db = await database;
    final maps = await db.query('plants', where: 'name = ?', whereArgs: [name], limit: 1);
    if (maps.isEmpty) return null;
    return Plant.fromMap(maps.first);
  }

  Future<int> insertPlant(Plant plant) async {
    final db = await database;
    return await db.insert('plants', plant.toMap());
  }

  Future<int> updatePlant(Plant plant) async {
    final db = await database;
    return await db.update('plants', plant.toMap(), where: 'id = ?', whereArgs: [plant.id]);
  }

  Future<int> deletePlant(int id) async {
    final db = await database;
    return await db.delete('plants', where: 'id = ?', whereArgs: [id]);
  }

  // ─── PERFIL USUARIO ────────────────────────────────────────────────────────

  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final maps = await db.query('user_profile', limit: 1);
    if (maps.isEmpty) return null;
    return UserProfile.fromMap(maps.first);
  }

  Future<int> saveUserProfile(UserProfile profile) async {
    final db = await database;
    final data = profile.toMap();
    // Eliminamos el ID del mapa para evitar conflictos al actualizar o insertar
    data.remove('id');
    
    final existing = await getUserProfile();
    if (existing == null) {
      return await db.insert('user_profile', data);
    } else {
      return await db.update(
        'user_profile',
        data,
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
  }

  // ─── CONDICIONES CRÓNICAS ──────────────────────────────────────────────────

  Future<List<ChronicCondition>> getAllConditions() async {
    final db = await database;
    final maps = await db.query('chronic_conditions', orderBy: 'name ASC');
    return maps.map((m) => ChronicCondition.fromMap(m)).toList();
  }

  // ─── SÍNTOMAS ──────────────────────────────────────────────────────────────

  Future<Map<String, List<String>>> getSymptomsGrouped() async {
    final db = await database;
    final maps = await db.query('symptoms', orderBy: 'category ASC, name ASC');
    final Map<String, List<String>> result = {};
    for (final m in maps) {
      final cat = m['category'] as String;
      result.putIfAbsent(cat, () => []).add(m['name'] as String);
    }
    return result;
  }

  // ─── HISTORIAL ─────────────────────────────────────────────────────────────

  Future<void> saveSearch(List<String> symptoms, List<String> results) async {
    final db = await database;
    await db.insert('search_history', {
      'symptoms': symptoms.join(','),
      'results': results.join(','),
      'date': DateTime.now().toIso8601String(),
    });
  }

  // ─── UTILIDADES ────────────────────────────────────────────────────────────

  Future<void> close() async {
    final db = await database;
    db.close();
  }

  Future<int> getPlantsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM plants');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}

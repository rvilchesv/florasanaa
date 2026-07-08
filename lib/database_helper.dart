import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
// Instancia única (Singleton) para todo el proyecto, NO CREAR otra instancia porfa, para que sea el único por donde pasen los datos
static final DatabaseHelper instance = DatabaseHelper._init();
static Database? _database;

DatabaseHelper._init();

Future<Database> get database async {
if (_database != null) return _database!;
_database = await _initDB('mis_datos.db');
return _database!;
}

Future<Database> _initDB(String filePath) async {
final dbPath = await getDatabasesPath();
final path = join(dbPath, filePath);

return await openDatabase(
path,
version: 1,
onCreate: _createDB, // Instala la bdd la primera vez que inicia
);
}

Future _createDB(Database db, int version) async {
await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        edad INTEGER NOT NULL
      )
    ''');
}
}
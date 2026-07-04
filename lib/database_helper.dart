import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
// Instancia única (Singleton) para todo el proyecto
static final DatabaseHelper instance = DatabaseHelper._init();
static Database? _database;

DatabaseHelper._init();

// Obtiene la base de datos existente o la inicializa si es la primera vez
Future<Database> get database async {
if (_database != null) return _database!;
_database = await _initDB('mis_datos.db');
return _database!;
}

// Define la ruta en el dispositivo y abre la conexión
Future<Database> _initDB(String filePath) async {
final dbPath = await getDatabasesPath();
final path = join(dbPath, filePath);

return await openDatabase(
path,
version: 1,
onCreate: _createDB, // Se ejecuta solo la primera vez que se abre la app
);
}

// Define las tablas de tu base de datos aquí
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
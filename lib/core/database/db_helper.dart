import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// طبقة الوصول لقاعدة البيانات المحلية (SQLite) الخاصة بالنظام.
/// كل البيانات بتتخزن في ملف واحد على جهاز المستخدم، مفيش أي اتصال بالإنترنت مطلوب.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final supportDir = await getApplicationSupportDirectory();
    final dbPath = p.join(supportDir.path, 'xlance.db');

    return databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE clients (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              phone TEXT NOT NULL UNIQUE,
              created_at TEXT NOT NULL
            );
          ''');

          await db.execute('''
            CREATE TABLE rentals (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              client_id INTEGER NOT NULL,
              has_jacket INTEGER NOT NULL DEFAULT 0,
              jacket_size TEXT,
              has_shirt INTEGER NOT NULL DEFAULT 0,
              shirt_size TEXT,
              has_pants INTEGER NOT NULL DEFAULT 0,
              pants_size TEXT,
              order_date TEXT NOT NULL,
              due_date TEXT NOT NULL,
              total_price REAL NOT NULL DEFAULT 0,
              paid_amount REAL NOT NULL DEFAULT 0,
              returned INTEGER NOT NULL DEFAULT 0,
              returned_at TEXT,
              notes TEXT,
              created_at TEXT NOT NULL,
              FOREIGN KEY (client_id) REFERENCES clients(id)
            );
          ''');

          await db.execute('''
            CREATE TABLE app_settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            );
          ''');

          await db.execute('CREATE INDEX idx_rentals_client ON rentals(client_id);');
          await db.execute('CREATE INDEX idx_rentals_due ON rentals(due_date);');
        },
      ),
    );
  }

  /// مسار ملف قاعدة البيانات الحالي، مفيد لعرضه للمستخدم أو لعمل نسخة احتياطية يدوية.
  Future<String> databasePath() async {
    final supportDir = await getApplicationSupportDirectory();
    return p.join(supportDir.path, 'xlance.db');
  }
}

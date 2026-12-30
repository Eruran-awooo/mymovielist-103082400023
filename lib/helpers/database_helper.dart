import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/film.dart';
import '../models/lokasi_nonton.dart';

class DatabaseHelper {
  Database? _database;

  // Membuka atau membuat database.
  Future<Database> db() async {
    final aktif = _database;

    if (aktif != null && aktif.isOpen) {
      return aktif;
    }

    final lokasi = p.join(
      await getDatabasesPath(),
      'mymovielist.db',
    );

    final hasil = await openDatabase(
      lokasi,
      version: 2,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, versi) async {
        await createTable(database, versi);
        await createTableLokasi(database);
      },
      onUpgrade: (database, versiLama, versiBaru) async {
        if (versiLama < 2) {
          await createTableLokasi(database);
        }
      },
    );

    _database = hasil;
    return hasil;
  }

  // Membuat tabel film.
  Future<void> createTable(Database database, int versi) async {
    await database.execute('''
      CREATE TABLE film (
        id TEXT NOT NULL PRIMARY KEY,
        judul TEXT NOT NULL,
        genre TEXT NOT NULL,
        rating REAL NOT NULL CHECK (rating BETWEEN 0 AND 10),
        tglTonton TEXT NOT NULL,
        catatan TEXT NOT NULL,
        posterPath TEXT
      )
    ''');
  }

  // Menambahkan film.
  Future<void> addItem(Film film) async {
    final database = await db();

    await database.insert(
      'film',
      film.toMap(),
    );
  }

  // Mengambil seluruh data film.
  Future<List<Film>> readItem() async {
    final database = await db();

    final data = await database.query(
      'film',
      orderBy: 'rowid ASC',
    );

    return data.map(Film.fromMap).toList();
  }

  // Memperbarui film berdasarkan ID.
  Future<void> updateItem(Film film) async {
    final database = await db();

    final jumlah = await database.update(
      'film',
      film.toMap(),
      where: 'id = ?',
      whereArgs: [film.id],
    );

    if (jumlah != 1) {
      throw StateError('Film tidak ditemukan.');
    }
  }

  // Menghapus film berdasarkan ID.
  Future<void> deleteItem(String id) async {
    final database = await db();

    final jumlah = await database.delete(
      'film',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (jumlah != 1) {
      throw StateError('Film tidak ditemukan.');
    }
  }

  // Membuat tabel lokasi menonton.
  Future<void> createTableLokasi(Database database) async {
    await database.execute('''
    CREATE TABLE lokasi_nonton (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      filmId TEXT NOT NULL,
      address TEXT NOT NULL,
      latitude REAL NOT NULL CHECK (latitude BETWEEN -90 AND 90),
      longitude REAL NOT NULL CHECK (longitude BETWEEN -180 AND 180),
      FOREIGN KEY (filmId) REFERENCES film(id) ON DELETE CASCADE
    )
  ''');
  }

// Menambahkan lokasi menonton.
  Future<void> tambahLokasi(LokasiNonton lokasi) async {
    final database = await db();

    await database.insert(
      'lokasi_nonton',
      lokasi.toMap(),
    );
  }

// Mengambil seluruh lokasi menonton.
  Future<List<LokasiNonton>> bacaLokasi() async {
    final database = await db();

    final data = await database.query(
      'lokasi_nonton',
      orderBy: 'id DESC',
    );

    return data.map(LokasiNonton.fromMap).toList();
  }
}

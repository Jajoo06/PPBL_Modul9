import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/item_laporan.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'sahabat_warga.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE laporan (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            status TEXT NOT NULL,
            jumlah_dukungan INTEGER NOT NULL
          )
        ''');

        final dataAwal = [
          const ItemLaporan(
            id: 'LAP-001',
            judul: 'Lampu Penerangan Jalan Padam',
            lokasi: 'Jl. Merdeka No. 12',
            status: 'Diproses',
            jumlahDukungan: 5,
          ),
          const ItemLaporan(
            id: 'LAP-002',
            judul: 'Saluran Air Tersumbat Sampah',
            lokasi: 'Gang Mawar RT 03',
            status: 'Menunggu',
            jumlahDukungan: 12,
          ),
          const ItemLaporan(
            id: 'LAP-003',
            judul: 'Jalan Berlubang Dekat Gapura',
            lokasi: 'Jl. Pemuda RW 05',
            status: 'Menunggu',
            jumlahDukungan: 8,
          ),
        ];

        for (final item in dataAwal) {
          await db.insert('laporan', item.toMap());
        }
      },
    );
  }

  Future<List<ItemLaporan>> ambilSemuaLaporan() async {
    final db = await database;
    final hasil = await db.query('laporan', orderBy: 'id DESC');
    return hasil.map((e) => ItemLaporan.fromMap(e)).toList();
  }

  // CREATE
  Future<int> tambahLaporan(ItemLaporan laporan) async {
    final db = await database;
    return db.insert('laporan', laporan.toMap());
  }

  // UPDATE (wajib where & whereArgs)
  Future<int> ubahLaporan(ItemLaporan laporan) async {
    final db = await database;
    return db.update(
      'laporan',
      laporan.toMap(),
      where: 'id = ?',
      whereArgs: [laporan.id],
    );
  }

  Future<int> hapusLaporan(String id) async {
    final db = await database;
    return db.delete(
      'laporan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
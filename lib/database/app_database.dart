
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'teman_bicara.db');

    return await openDatabase(
      path,
      version: 4,

// Aktifkan foreign key SQLite.
  onConfigure: (db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  },

      // Membuat database baru.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            icon TEXT NOT NULL,
            color INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            emoji TEXT NOT NULL DEFAULT '📦',
            image_path TEXT,
            audio_path TEXT,
            phrase_audio_path TEXT,
            is_deleted INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (category_id)
              REFERENCES categories (id)
              ON DELETE CASCADE
          )
        ''');
      },

      // Memperbarui database lama tanpa menghapus data.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
  final columns = await db.rawQuery('PRAGMA table_info(items)');

  final hasIsDeleted = columns.any(
    (column) => column['name'] == 'is_deleted',
  );

  if (!hasIsDeleted) {
    await db.execute('''
      ALTER TABLE items
      ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0
    ''');
  }
}
      },
    );
  }

  // Mengambil semua kategori.
  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;

    return await db.query(
      'categories',
      orderBy: 'id ASC',
    );
  }

  // Menambahkan kategori.
  static Future<int> insertCategory({
    required String name,
    required String icon,
    required int color,
  }) async {
    final db = await database;

    return await db.insert('categories', {
      'name': name,
      'icon': icon,
      'color': color,
    });
  }

  // Mengedit kategori.
  static Future<int> updateCategory({
    required int id,
    required String name,
    required String icon,
    required int color,
  }) async {
    final db = await database;

    return await db.update(
      'categories',
      {
        'name': name,
        'icon': icon,
        'color': color,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus kategori.
  static Future<int> deleteCategory(int id) async {
    final db = await database;

    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menambahkan kategori bawaan jika belum ada.
  static Future<void> seedInitialCategories(
    List<Map<String, dynamic>> categories,
  ) async {
    final db = await database;
    final batch = db.batch();

    for (final category in categories) {
      final name = category['name'] as String;

      final existing = await db.query(
        'categories',
        columns: ['id'],
        where: 'name = ?',
        whereArgs: [name],
        limit: 1,
      );

      if (existing.isNotEmpty) continue;

      final icon = category['icon'] as IconData;
      final color = category['color'] as Color;

      batch.insert('categories', {
        'name': name,
        'icon': _getIconName(icon),
        'color': color.toARGB32(),
      });
    }

    await batch.commit(noResult: true);
  }


  // Menambahkan item bawaan tanpa menghapus item yang sudah ada.
  static Future<void> seedInitialItems() async {
    final db = await database;

    final defaultItems = <String, List<Map<String, String>>>{
      'Makan': [
        {'emoji': '🍚', 'name': 'Nasi'},
        {'emoji': '🍞', 'name': 'Roti'},
        {'emoji': '🥣', 'name': 'Bubur'},
        {'emoji': '🍌', 'name': 'Pisang'},
      ],
      'Minum': [
        {'emoji': '💧', 'name': 'Air putih'},
        {'emoji': '🥛', 'name': 'Susu'},
        {'emoji': '🧃', 'name': 'Jus'},
        {'emoji': '🫖', 'name': 'Teh'},
      ],
      'Mandi': [
        {'emoji': '🧼', 'name': 'Sabun'},
        {'emoji': '🧴', 'name': 'Sampo'},
        {'emoji': '🪥', 'name': 'Sikat gigi'},
        {'emoji': '🛁', 'name': 'Mandi'},
      ],
      'Toilet': [
        {'emoji': '🚽', 'name': 'Buang air'},
        {'emoji': '🧻', 'name': 'Tisu'},
        {'emoji': '🧼', 'name': 'Cuci tangan'},
        {'emoji': '🚿', 'name': 'Bilas'},
      ],
      'Bermain': [
        {'emoji': '⚽', 'name': 'Bola'},
        {'emoji': '🧸', 'name': 'Boneka'},
        {'emoji': '🧩', 'name': 'Puzzle'},
        {'emoji': '🧱', 'name': 'Balok'},
      ],
      'Belanja': [
        {'emoji': '🍪', 'name': 'Biskuit'},
        {'emoji': '🧃', 'name': 'Minuman'},
        {'emoji': '🍬', 'name': 'Permen'},
        {'emoji': '🛍️', 'name': 'Belanja'},
      ],
      'Sakit': [
        {'emoji': '🤕', 'name': 'Kepala sakit'},
        {'emoji': '🤒', 'name': 'Demam'},
        {'emoji': '🤢', 'name': 'Mual'},
        {'emoji': '🩹', 'name': 'Luka'},
      ],
      'Belajar': [
        {'emoji': '📚', 'name': 'Buku'},
        {'emoji': '✏️', 'name': 'Pensil'},
        {'emoji': '📒', 'name': 'Buku tulis'},
        {'emoji': '🎨', 'name': 'Menggambar'},
      ],
    };

    await db.transaction((txn) async {
      for (final entry in defaultItems.entries) {
        final categories = await txn.query(
          'categories',
          columns: ['id'],
          where: 'name = ?',
          whereArgs: [entry.key],
          limit: 1,
        );

        if (categories.isEmpty) continue;

        final categoryId = categories.first['id'] as int;

        for (final item in entry.value) {
          final existing = await txn.query(
  'items',
  columns: ['id'],
  where: 'category_id = ? AND name = ?',
  whereArgs: [categoryId, item['name']],
  limit: 1,
);

if (existing.isNotEmpty) continue;

await txn.insert('items', {
  'category_id': categoryId,
  'name': item['name'],
  'emoji': item['emoji'],
});
        }
      }
    });
  }

  // Mengambil item aktif berdasarkan kategori.
static Future<List<Map<String, dynamic>>> getItemsByCategory(
  int categoryId,
) async {
  final db = await database;

  return await db.query(
    'items',
    where: 'category_id = ? AND is_deleted = 0',
    whereArgs: [categoryId],
    orderBy: 'id ASC',
  );
}

// Mengecek apakah nama item sudah dipakai dalam kategori yang sama.
static Future<bool> isItemNameTaken({
  required int categoryId,
  required String name,
  int? excludeId,
}) async {
  final db = await database;

  final result = await db.query(
    'items',
    columns: ['id'],
    where: '''
      category_id = ?
      AND LOWER(TRIM(name)) = LOWER(TRIM(?))
      AND is_deleted = 0
      ${excludeId != null ? 'AND id != ?' : ''}
    ''',
    whereArgs: [
      categoryId,
      name,
      if (excludeId != null) excludeId,
    ],
    limit: 1,
  );

  return result.isNotEmpty;
}

  // Menambahkan item komunikasi.
  static Future<int> insertItem({
    required int categoryId,
    required String name,
    required String emoji,
    String? imagePath,
    String? audioPath,
    String? phraseAudioPath,
  }) async {
    final db = await database;

    return await db.insert('items', {
      'category_id': categoryId,
      'name': name,
      'emoji': emoji,
      'image_path': imagePath,
      'audio_path': audioPath,
      'phrase_audio_path': phraseAudioPath,
    });
  }

  // Mengedit item komunikasi.
  // Mengedit item tanpa membuat ID baru saat kategori berubah.
static Future<int> updateItem({
  required int id,
  required String name,
  required String emoji,
  int? categoryId,
  String? imagePath,
  String? audioPath,
  String? phraseAudioPath,
}) async {
  final db = await database;

  final values = <String, dynamic>{
    'name': name.trim(),
    'emoji': emoji.trim(),
  };

  if (categoryId != null) {
    values['category_id'] = categoryId;
  }
  // null berarti pertahankan gambar; string kosong berarti hapus gambar.
  if (imagePath != null) {
    values['image_path'] = imagePath.isEmpty ? null : imagePath;
  }
  // null berarti pertahankan audio; string kosong berarti hapus audio.
  if (audioPath != null) {
    values['audio_path'] = audioPath.isEmpty ? null : audioPath;
  }
  if (phraseAudioPath != null) {
    values['phrase_audio_path'] =
        phraseAudioPath.isEmpty ? null : phraseAudioPath;
  }

  return await db.update(
    'items',
    values,
    where: 'id = ? AND is_deleted = 0',
    whereArgs: [id],
  );
}
  // Menyembunyikan item tanpa menghapus datanya dari database.
static Future<int> deleteItem(int id) async {
  final db = await database;

  return await db.update(
    'items',
    {'is_deleted': 1},
    where: 'id = ?',
    whereArgs: [id],
  );
}

  // Mengubah ikon Flutter menjadi nama yang disimpan di database.
  static String _getIconName(IconData icon) {
    if (icon == Icons.restaurant_rounded) return 'restaurant';
    if (icon == Icons.local_drink_rounded) return 'local_drink';
    if (icon == Icons.shower_rounded) return 'shower';
    if (icon == Icons.wc_rounded) return 'wc';
    if (icon == Icons.toys_rounded) return 'toys';
    if (icon == Icons.shopping_cart_rounded) return 'shopping_cart';

    if (icon == Icons.medical_services_rounded) {
      return 'medical_services';
    }

    if (icon == Icons.menu_book_rounded) return 'menu_book';
    if (icon == Icons.favorite_rounded) return 'favorite';
    if (icon == Icons.home_rounded) return 'home';

    return 'category';
  }
}

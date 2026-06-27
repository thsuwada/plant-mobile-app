import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static const String dbName = 'plant_mobile_app.db';
  static Database? _database;

  static Future<Database> getDatabase() async {
    _database ??= await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), dbName);
    return openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        is_admin INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Plants table
    await db.execute('''
      CREATE TABLE plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        species TEXT,
        description TEXT,
        watering_frequency INTEGER,
        latitude REAL,
        longitude REAL,
        image_url TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Plant Requests table
    await db.execute('''
      CREATE TABLE plant_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plant_name TEXT NOT NULL,
        description TEXT,
        status TEXT DEFAULT 'pending',
        user_id INTEGER,
        request_date TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plant_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        rating INTEGER CHECK (rating >= 1 AND rating <= 5),
        comment TEXT,
        review_date TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (plant_id) REFERENCES plants(id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Insert sample users
    await db.insert('users', {
      'email': 'user@example.com',
      'password': 'password123',
      'name': 'John Doe',
      'is_admin': 0,
    });

    await db.insert('users', {
      'email': 'admin@example.com',
      'password': 'admin123',
      'name': 'Admin User',
      'is_admin': 1,
    });

    // Insert sample plants
    await db.insert('plants', {
      'name': 'Rose',
      'species': 'Rosa spp.',
      'description': 'Beautiful flowering plant. Water every 2 days.',
      'watering_frequency': 2,
      'latitude': 37.7749,
      'longitude': -122.4194,
    });

    await db.insert('plants', {
      'name': 'Tulip',
      'species': 'Tulipa spp.',
      'description': 'Spring-blooming flower. Water every 3 days.',
      'watering_frequency': 3,
      'latitude': 37.7749,
      'longitude': -122.4294,
    });

    await db.insert('plants', {
      'name': 'Sunflower',
      'species': 'Helianthus annuus',
      'description': 'Large yellow flower. Needs lots of sun and water.',
      'watering_frequency': 5,
      'latitude': 37.7849,
      'longitude': -122.4194,
    });

    await db.insert('plants', {
      'name': 'Cactus',
      'species': 'Cactaceae',
      'description': 'Desert plant. Water sparingly.',
      'watering_frequency': 14,
      'latitude': 37.7949,
      'longitude': -122.4094,
    });

    await db.insert('plants', {
      'name': 'Fern',
      'species': 'Polystichum',
      'description': 'Shade-loving plant. Keep soil moist.',
      'watering_frequency': 3,
      'latitude': 37.7649,
      'longitude': -122.4294,
    });

    // Insert sample requests
    await db.insert('plant_requests', {
      'plant_name': 'Orchid',
      'description': 'Need help with my orchid care',
      'status': 'pending',
      'user_id': 1,
    });

    // Insert sample reviews
    await db.insert('reviews', {
      'plant_id': 1,
      'user_id': 1,
      'rating': 5,
      'comment': 'Beautiful and easy to grow!',
    });
  }

  // User operations
  static Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await getDatabase();
    return await db.insert('users', user);
  }

  static Future<Map<String, dynamic>?> getUser(String email) async {
    final db = await getDatabase();
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await getDatabase();
    return await db.query('users');
  }

  // Plant operations
  static Future<int> insertPlant(Map<String, dynamic> plant) async {
    final db = await getDatabase();
    return await db.insert('plants', plant);
  }

  static Future<List<Map<String, dynamic>>> getAllPlants() async {
    final db = await getDatabase();
    return await db.query('plants');
  }

  static Future<Map<String, dynamic>?> getPlant(int id) async {
    final db = await getDatabase();
    final result = await db.query(
      'plants',
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<int> updatePlant(int id, Map<String, dynamic> plant) async {
    final db = await getDatabase();
    return await db.update('plants', plant, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deletePlant(int id) async {
    final db = await getDatabase();
    return await db.delete('plants', where: 'id = ?', whereArgs: [id]);
  }

  // Request operations
  static Future<int> insertRequest(Map<String, dynamic> request) async {
    final db = await getDatabase();
    return await db.insert('plant_requests', request);
  }

  static Future<List<Map<String, dynamic>>> getAllRequests() async {
    final db = await getDatabase();
    return await db.query('plant_requests');
  }

  static Future<int> updateRequest(int id, Map<String, dynamic> request) async {
    final db = await getDatabase();
    return await db.update('plant_requests', request, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteRequest(int id) async {
    final db = await getDatabase();
    return await db.delete('plant_requests', where: 'id = ?', whereArgs: [id]);
  }

  // Review operations
  static Future<int> insertReview(Map<String, dynamic> review) async {
    final db = await getDatabase();
    return await db.insert('reviews', review);
  }

  static Future<List<Map<String, dynamic>>> getReviewsForPlant(int plantId) async {
    final db = await getDatabase();
    return await db.query(
      'reviews',
      where: 'plant_id = ?',
      whereArgs: [plantId],
    );
  }

  static Future<List<Map<String, dynamic>>> getAllReviews() async {
    final db = await getDatabase();
    return await db.query('reviews');
  }

  static Future<int> deleteReview(int id) async {
    final db = await getDatabase();
    return await db.delete('reviews', where: 'id = ?', whereArgs: [id]);
  }

  // Close database
  static Future<void> closeDatabase() async {
    final db = await getDatabase();
    await db.close();
  }
}

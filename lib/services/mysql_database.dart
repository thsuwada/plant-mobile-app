import 'package:mysql1/mysql1.dart';

class MySQLDatabase {
  static final MySQLDatabase _instance = MySQLDatabase._internal();
  static MySQLPool? _pool;

  factory MySQLDatabase() {
    return _instance;
  }

  MySQLDatabase._internal();

  static Future<MySQLPool> getPool() async {
    _pool ??= await MySQLPool.create(
      host: 'localhost',
      port: 3306,
      user: 'root',
      password: '',
      db: 'plant_mobile_app',
      max: 5,
    );
    return _pool!;
  }

  // User operations
  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final pool = await getPool();
      final results = await pool.query(
        'SELECT * FROM users WHERE email = ?',
        [email],
      );
      if (results.isEmpty) return null;
      return results.first.fields;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  static Future<bool> createUser(String email, String password, String name) async {
    try {
      final pool = await getPool();
      await pool.query(
        'INSERT INTO users (email, password, name, is_admin) VALUES (?, ?, ?, ?)',
        [email, password, name, 0],
      );
      return true;
    } catch (e) {
      print('Error creating user: $e');
      return false;
    }
  }

  // Plant operations
  static Future<List<Map<String, dynamic>>> getAllPlants() async {
    try {
      final pool = await getPool();
      final results = await pool.query('SELECT * FROM plants');
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error getting plants: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getPlantById(int id) async {
    try {
      final pool = await getPool();
      final results = await pool.query(
        'SELECT * FROM plants WHERE id = ?',
        [id],
      );
      if (results.isEmpty) return null;
      return results.first.fields;
    } catch (e) {
      print('Error getting plant: $e');
      return null;
    }
  }

  // Request operations
  static Future<List<Map<String, dynamic>>> getAllRequests() async {
    try {
      final pool = await getPool();
      final results = await pool.query('SELECT * FROM plant_requests');
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error getting requests: $e');
      return [];
    }
  }

  static Future<bool> createRequest(String plantName, String description, int userId) async {
    try {
      final pool = await getPool();
      await pool.query(
        'INSERT INTO plant_requests (plant_name, description, status, user_id) VALUES (?, ?, ?, ?)',
        [plantName, description, 'pending', userId],
      );
      return true;
    } catch (e) {
      print('Error creating request: $e');
      return false;
    }
  }

  // Review operations
  static Future<List<Map<String, dynamic>>> getReviewsForPlant(int plantId) async {
    try {
      final pool = await getPool();
      final results = await pool.query(
        'SELECT r.*, u.name FROM reviews r JOIN users u ON r.user_id = u.id WHERE r.plant_id = ?',
        [plantId],
      );
      return results.map((row) => row.fields).toList();
    } catch (e) {
      print('Error getting reviews: $e');
      return [];
    }
  }

  static Future<bool> createReview(int plantId, int userId, int rating, String comment) async {
    try {
      final pool = await getPool();
      await pool.query(
        'INSERT INTO reviews (plant_id, user_id, rating, comment) VALUES (?, ?, ?, ?)',
        [plantId, userId, rating, comment],
      );
      return true;
    } catch (e) {
      print('Error creating review: $e');
      return false;
    }
  }

  static Future<void> close() async {
    _pool?.close();
  }
}

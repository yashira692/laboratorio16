import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  Future<AppUser?> register(String name, String email, String password) async {
    final db = await DatabaseService.instance.database;

    try {
      final id = await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
      });

      return AppUser(id: id, name: name, email: email);
    } catch (e) {
      return null;
    }
  }

  Future<AppUser?> login(String email, String password) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return AppUser.fromMap(result.first);
    }

    return null;
  }
}
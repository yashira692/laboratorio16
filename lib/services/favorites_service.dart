import 'package:sqflite/sqflite.dart';
import '../models/game.dart';
import 'database_service.dart';

class FavoritesService {
  Future<void> addFavorite(Game game, int userId) async {
    final db = await DatabaseService.instance.database;

    await db.insert(
      'favorites',
      game.toFavoriteMap(userId),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, dynamic>>> getFavorites(int userId) async {
    final db = await DatabaseService.instance.database;

    return await db.query(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  Future<void> updateFavorite(int favoriteId, int rating, String note) async {
    final db = await DatabaseService.instance.database;

    await db.update(
      'favorites',
      {
        'rating': rating,
        'note': note,
      },
      where: 'id = ?',
      whereArgs: [favoriteId],
    );
  }

  Future<void> deleteFavorite(int favoriteId) async {
    final db = await DatabaseService.instance.database;

    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [favoriteId],
    );
  }

  Future<bool> isFavorite(int userId, int gameId) async {
    final db = await DatabaseService.instance.database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ? AND game_id = ?',
      whereArgs: [userId, gameId],
    );

    return result.isNotEmpty;
  }
}
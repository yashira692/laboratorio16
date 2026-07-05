import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class ApiService {
  static const String apiUrl = 'https://www.freetogame.com/api/games';

  Future<List<Game>> getGames() async {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => Game.fromJson(item)).toList();
    } else {
      throw Exception('No se pudieron cargar los juegos');
    }
  }
}
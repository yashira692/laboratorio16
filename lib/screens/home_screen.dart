import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/game_card.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppUser user;

  const HomeScreen({
    super.key,
    required this.user,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final apiService = ApiService();
  late Future<List<Game>> gamesFuture;

  @override
  void initState() {
    super.initState();
    gamesFuture = apiService.getGames();
  }

  void refreshGames() {
    setState(() {
      gamesFuture = apiService.getGames();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de juegos'),
        actions: [
          IconButton(
            tooltip: 'Favoritos',
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(user: widget.user),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Salir',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Game>>(
        future: gamesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 60),
                    const SizedBox(height: 12),
                    const Text('No se pudo cargar la API'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: refreshGames,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final games = snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: () async => refreshGames(),
            child: ListView.builder(
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];

                return GameCard(
                  game: game,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(
                          game: game,
                          user: widget.user,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
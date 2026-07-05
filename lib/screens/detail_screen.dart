import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/user.dart';
import '../services/favorites_service.dart';

class DetailScreen extends StatefulWidget {
  final Game game;
  final AppUser user;

  const DetailScreen({
    super.key,
    required this.game,
    required this.user,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final favoritesService = FavoritesService();
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    checkFavorite();
  }

  Future<void> checkFavorite() async {
    final result = await favoritesService.isFavorite(
      widget.user.id,
      widget.game.id,
    );

    if (!mounted) return;

    setState(() {
      isFavorite = result;
    });
  }

  Future<void> addFavorite() async {
    await favoritesService.addFavorite(widget.game, widget.user.id);

    if (!mounted) return;

    setState(() {
      isFavorite = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Juego agregado a favoritos')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;

    return Scaffold(
      appBar: AppBar(
        title: Text(game.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            CachedNetworkImage(
              imageUrl: game.thumbnail,
              width: double.infinity,
              height: 210,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(
                height: 210,
                color: Colors.grey.shade300,
                child: const Icon(Icons.videogame_asset, size: 80),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Chip(label: Text(game.genre)),
                  const SizedBox(height: 10),
                  Text(game.shortDescription),
                  const SizedBox(height: 18),
                  infoRow('Plataforma', game.platform),
                  infoRow('Publisher', game.publisher),
                  infoRow('Developer', game.developer),
                  infoRow('Lanzamiento', game.releaseDate),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isFavorite ? null : addFavorite,
                      icon: Icon(
                        isFavorite ? Icons.check : Icons.favorite,
                      ),
                      label: Text(
                        isFavorite ? 'Ya está en favoritos' : 'Agregar a favoritos',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '$title: $value',
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}
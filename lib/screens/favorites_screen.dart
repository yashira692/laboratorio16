import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/favorites_service.dart';

class FavoritesScreen extends StatefulWidget {
  final AppUser user;

  const FavoritesScreen({
    super.key,
    required this.user,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final favoritesService = FavoritesService();
  late Future<List<Map<String, dynamic>>> favoritesFuture;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  void loadFavorites() {
    favoritesFuture = favoritesService.getFavorites(widget.user.id);
  }

  Future<void> deleteFavorite(int id) async {
    await favoritesService.deleteFavorite(id);

    if (!mounted) return;

    setState(loadFavorites);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Favorito eliminado')),
    );
  }

  Future<void> showEditDialog(Map<String, dynamic> favorite) async {
    final noteController = TextEditingController(text: favorite['note'] ?? '');
    int rating = favorite['rating'] ?? 5;

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Editar favorito'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: rating,
                    decoration: const InputDecoration(
                      labelText: 'Rating',
                      border: OutlineInputBorder(),
                    ),
                    items: [1, 2, 3, 4, 5]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value estrellas'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        rating = value ?? 5;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Nota',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await favoritesService.updateFavorite(
                      favorite['id'],
                      rating,
                      noteController.text,
                    );

                    if (!mounted) return;

                    Navigator.pop(context);
                    setState(loadFavorites);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Favorito actualizado')),
                    );
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> confirmDelete(int id) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar favorito'),
        content: const Text('¿Seguro que deseas eliminar este juego?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (result == true) {
      await deleteFavorite(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis favoritos'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return const Center(
              child: Text('Aún no tienes juegos favoritos'),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final favorite = favorites[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(
                    favorite['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Rating: ${favorite['rating']} estrellas\n${favorite['note'] ?? ''}',
                  ),
                  isThreeLine: true,
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        showEditDialog(favorite);
                      }

                      if (value == 'delete') {
                        confirmDelete(favorite['id']);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Editar'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'local_storage.dart';
import 'package:flutter/services.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<FavoriteWord>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _favoritesFuture = Future.value(LocalStorageService.getFavorites());
  }

  void _loadFavorites() {
    _favoritesFuture = Future.value(LocalStorageService.getFavorites());
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<FavoriteWord>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No favorites yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }
          final favorites = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final item = favorites[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(item.english,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(item.kalenjin),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy, color: Colors.deepPurple),
                        onPressed: () => _copyToClipboard(item.kalenjin),
                        tooltip: 'Copy Kalenjin',
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () async {
                          await LocalStorageService.removeFavorite(item.english);
                          _loadFavorites();
                          setState(() {});
                        },
                        tooltip: 'Remove from favorites',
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
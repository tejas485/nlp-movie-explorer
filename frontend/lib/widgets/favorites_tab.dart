import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_details_sheet.dart';

class FavoritesTab extends StatelessWidget {
  final List<Movie> favoriteMovies;
  final Color themeColor;
  final Function(Movie) onToggleFavorite;

  const FavoritesTab({
    super.key,
    required this.favoriteMovies,
    required this.themeColor,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    if (favoriteMovies.isEmpty) {
      return const Center(child: Text('No entries stored in Favorites Vault yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favoriteMovies.length,
      itemBuilder: (context, idx) {
        final movie = favoriteMovies[idx];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(movie.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(movie.genres.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => onToggleFavorite(movie),
            ),
            onTap: () => MovieDetailsSheet.show(context, movie, themeColor, () => onToggleFavorite(movie)),
          ),
        );
      },
    );
  }
}

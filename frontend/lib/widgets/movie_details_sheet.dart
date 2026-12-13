import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieDetailsSheet extends StatelessWidget {
  final Movie movie;
  final Color themeColor;
  final VoidCallback onToggleFavorite;

  const MovieDetailsSheet({
    super.key,
    required this.movie,
    required this.themeColor,
    required this.onToggleFavorite,
  });

  static void show(BuildContext context, Movie movie, Color themeColor, VoidCallback onToggleFavorite) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return MovieDetailsSheet(
              movie: movie,
              themeColor: themeColor,
              onToggleFavorite: () {
                onToggleFavorite();
                setModalState(() {}); // Local modal sync hook
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75, // Moved inside BoxConstraints
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(movie.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold))),
                IconButton(
                  icon: Icon(movie.isFavorite ? Icons.favorite : Icons.favorite_border, color: movie.isFavorite ? Colors.red : null),
                  onPressed: onToggleFavorite,
                )
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 16, color: themeColor),
                const SizedBox(width: 4),
                Text('${movie.runtime} Minutes Runtime Engine', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const Divider(height: 24),
            Text('Storyline Narrative Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: themeColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(movie.overview, style: const TextStyle(fontSize: 15, height: 1.4)),
            const SizedBox(height: 18),
            Text('Production Director Matrix', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: themeColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(movie.director, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 18),
            Text('Selected Ensemble Cast Configuration', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: themeColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(movie.cast, style: const TextStyle(fontSize: 15, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

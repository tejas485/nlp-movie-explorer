import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_details_sheet.dart';

class MovieSlidingPanel extends StatelessWidget {
  final Movie movie;
  final Color themeColor;
  final VoidCallback onToggleFavorite;

  const MovieSlidingPanel({
    super.key,
    required this.movie,
    required this.themeColor,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => MovieDetailsSheet.show(context, movie, themeColor, onToggleFavorite),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      movie.title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(movie.isFavorite ? Icons.favorite : Icons.favorite_border),
                    color: movie.isFavorite ? Colors.red : null,
                    onPressed: onToggleFavorite,
                  )
                ],
              ),
              const SizedBox(height: 12),
              Text('GENRES:', style: TextStyle(fontWeight: FontWeight.bold, color: themeColor, letterSpacing: 1.2)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: movie.genres.map((g) => Chip(
                  label: Text(g, style: const TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                )).toList(),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => MovieDetailsSheet.show(context, movie, themeColor, onToggleFavorite),
                  icon: const Icon(Icons.unfold_more),
                  label: const Text('View Extended Specs'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

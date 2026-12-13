import '../models/movie.dart';

class NLPEngine {
  /// Matches a search query against a master dataset using tokenization,
  /// case-insensitivity, and structural priority weighting.
  static List<Movie> matchMovies({
    required String query,
    required List<Movie> dataset,
    required double accuracyThreshold,
  }) {
    if (query.trim().isEmpty) return [];

    // Tokenize query into normalized lowercase chunks
    List<String> queryTokens = query
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'));

    List<MapEntry<Movie, double>> scoredMovies = [];

    for (var movie in dataset) {
      double score = 0.0;

      // Aggregate data targets for search matching
      String searchBlob = '${movie.title} ${movie.overview} ${movie.genres.join(' ')} ${movie.cast} ${movie.director}'.toLowerCase();

      for (var token in queryTokens) {
        if (token.length < 3) continue; // Skip weak filler words

        if (searchBlob.contains(token)) {
          score += 1.0;
          // Apply directional weights based on field importance
          if (movie.title.toLowerCase().contains(token)) score += 1.5;
          if (movie.director.toLowerCase().contains(token)) score += 1.2;
        }
      }

      // Convert score metrics into structural matching percentage values
      double matchPercentage = queryTokens.isEmpty ? 0.0 : (score / queryTokens.length) * 100;

      // Map slider parameters (0-100%) directly to data filter configurations
      if (matchPercentage >= (100 - accuracyThreshold)) {
        scoredMovies.add(MapEntry(movie, matchPercentage));
      }
    }

    // Order results from highest confidence ranking down to lowest
    scoredMovies.sort((a, b) => b.value.compareTo(a.value));
    return scoredMovies.map((e) => e.key).toList();
  }
}

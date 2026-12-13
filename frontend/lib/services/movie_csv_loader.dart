import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import '../models/movie.dart';

/// Loads the TMDB 5000 movie and credits CSVs shipped in assets/data.
/// Keep the original CSVs as source data; this loader joins them by movie id.
class MovieCsvLoader {
  static Future<List<Movie>> load() async {
    final movieText = await rootBundle.loadString('assets/data/tmdb_5000_movies.csv');
    final creditsText = await rootBundle.loadString('assets/data/tmdb_5000_credits.csv');
    const parser = CsvToListConverter(eol: '\n', shouldParseNumbers: false);
    final moviesRows = parser.convert(movieText);
    final creditsRows = parser.convert(creditsText);
    if (moviesRows.length < 2 || creditsRows.length < 2) {
      throw StateError('TMDB CSV files appear empty or invalid.');
    }

    final movieHeaders = moviesRows.first.map((e) => e.toString().trim()).toList();
    final creditHeaders = creditsRows.first.map((e) => e.toString().trim()).toList();
    final movieIndex = _index(movieHeaders);
    final creditIndex = _index(creditHeaders);
    final creditsById = <String, Map<String, dynamic>>{};
    for (final row in creditsRows.skip(1)) {
      if (row.isEmpty) continue;
      final id = _cell(row, creditIndex['movie_id']);
      if (id.isNotEmpty) {
        creditsById[id] = {
          'cast': _json(_cell(row, creditIndex['cast'])),
          'crew': _json(_cell(row, creditIndex['crew'])),
        };
      }
    }

    final result = <Movie>[];
    for (final row in moviesRows.skip(1)) {
      if (row.isEmpty) continue;
      final id = _cell(row, movieIndex['id']);
      final credits = creditsById[id] ?? {};
      final cast = (credits['cast'] as List?) ?? [];
      final crew = (credits['crew'] as List?) ?? [];
      final actors = cast.take(8).map((e) => (e as Map)['name']?.toString() ?? '').where((s) => s.isNotEmpty).join(', ');
      final director = crew.where((e) => (e as Map)['job'] == 'Director').map((e) => (e as Map)['name']?.toString() ?? '').firstWhere((s) => s.isNotEmpty, orElse: () => '');
      final genres = (_json(_cell(row, movieIndex['genres'])) as List?)?.map((e) => (e as Map)['name'].toString()).toList() ?? <String>[];
      result.add(Movie(
        title: _cell(row, movieIndex['title']).isEmpty ? _cell(row, movieIndex['original_title']) : _cell(row, movieIndex['title']),
        overview: _cell(row, movieIndex['overview']),
        genres: genres,
        cast: actors,
        director: director,
        runtime: int.tryParse(_cell(row, movieIndex['runtime'])) ?? 0,
      ));
    }
    return result;
  }

  static Map<String, int> _index(List<String> headers) => {for (var i = 0; i < headers.length; i++) headers[i]: i};
  static String _cell(List row, int? index) => index == null || index >= row.length ? '' : row[index].toString().trim();
  static dynamic _json(String value) { try { return jsonDecode(value); } catch (_) { return []; } }
}

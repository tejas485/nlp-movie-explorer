import 'package:flutter/material.dart';
import '../data/mock_movie_dataset.dart';
import '../services/movie_csv_loader.dart';
import '../services/local_qwen_service.dart';
import '../models/movie.dart';
import '../models/search_history_item.dart';
import '../services/nlp_engine.dart';
import '../services/storage_service.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/discover_tab.dart';
import '../widgets/favorites_tab.dart';

class MainMovieScreen extends StatefulWidget {
  final bool isDarkMode;
  final Color currentThemeColor;
  final List<Color> themeColors;
  final ValueChanged<bool> onThemeModeChanged;
  final ValueChanged<Color> onColorChanged;

  const MainMovieScreen({
    super.key,
    required this.isDarkMode,
    required this.currentThemeColor,
    required this.themeColors,
    required this.onThemeModeChanged,
    required this.onColorChanged,
  });

  @override
  State<MainMovieScreen> createState() => _MainMovieScreenState();
}

class _MainMovieScreenState extends State<MainMovieScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _chatController = TextEditingController();
  final PageController _pageController = PageController(viewportFraction: 0.85);
  late TabController _tabController;

  double accuracySetting = 80.0;
  String autoDeletePeriod = 'Never';
  final List<String> deleteOptions = ['7 Days', '1 Month', '3 Months', '6 Months', '1 Year', 'Never'];

  List<Movie> _movieDataset = masterDataset;
  bool _datasetLoading = true;
  bool _searching = false;
  String _modelStatus = 'Keyword fallback';
  final LocalQwenService _qwen = LocalQwenService();
  List<SearchHistoryItem> searchHistory = [];
  List<Movie> favoriteMovies = [];
  List<Movie> searchResults = [];
  List<Map<String, dynamic>> chatMessages = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    chatMessages.add({
      'isUser': false,
      'text': 'Hello! Describe the kind of movie you want to watch. Try typing keywords like "James Bond", "Christopher Nolan", or "Fantasy adventure".'
    });
    _loadMovieDataset();
    _loadEngineAndHistorySettings();
  }

  Future<void> _loadMovieDataset() async {
    try {
      final loaded = await MovieCsvLoader.load();
      if (!mounted) return;
      setState(() { _movieDataset = loaded; _datasetLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _datasetLoading = false; });
      chatMessages.add({'isUser': false, 'text': 'Could not load TMDB CSV assets: $e. Using the built-in sample catalog instead.'});
    }
  }

  Future<void> _loadQwenModel() async {
    final controller = TextEditingController(text: '');
    final path = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Load local Qwen GGUF'),
      content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Absolute path to .gguf model file'),),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Load'))],
    ));
    if (path == null || path.isEmpty) return;
    setState(() { _searching = true; _modelStatus = 'Loading model…'; });
    try {
      await _qwen.loadModel(path);
      if (mounted) setState(() { _searching = false; _modelStatus = 'Qwen loaded'; });
    } catch (e) {
      if (mounted) setState(() { _searching = false; _modelStatus = 'Keyword fallback'; });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Model load failed: $e')));
    }
  }

  Future<void> _loadEngineAndHistorySettings() async {
    final engineSettings = await StorageService.loadEngineSettings();
    final loadedHistory = await StorageService.loadHistory();

    setState(() {
      accuracySetting = engineSettings['accuracy'] as double;
      autoDeletePeriod = engineSettings['period'] as String;
      searchHistory = loadedHistory;
      _pruneSearchHistory();
    });
  }

  Future<void> executeSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() { _searching = true; });
    var searchableQuery = query;
    if (_qwen.isLoaded) {
      try { searchableQuery = '$query ${await _qwen.expandMovieQuery(query)}'; }
      catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Qwen query expansion failed; using original query. $e'))); }
    }
    if (!mounted) return;
    setState(() {
      _searching = false;
      searchHistory.insert(0, SearchHistoryItem(query, DateTime.now()));
      _pruneSearchHistory();

      StorageService.saveHistory(searchHistory);
      chatMessages.add({'isUser': true, 'text': query});

      searchResults = NLPEngine.matchMovies(
        query: searchableQuery,
        dataset: _movieDataset,
        accuracyThreshold: accuracySetting,
      );

      if (searchResults.isNotEmpty) {
        chatMessages.add({
          'isUser': false,
          'text': 'I found ${searchResults.length} movies matching your request!'
        });
        _tabController.animateTo(0);
      } else {
        chatMessages.add({
          'isUser': false,
          'text': 'No matches found hitting your accuracy threshold (${accuracySetting.toInt()}%).'
        });
      }
    });
    _chatController.clear();
  }

  void _pruneSearchHistory() {
    if (autoDeletePeriod == 'Never') return;
    DateTime now = DateTime.now();
    Duration limit;
    switch (autoDeletePeriod) {
      case '7 Days': limit = const Duration(days: 7); break;
      case '1 Month': limit = const Duration(days: 30); break;
      case '3 Months': limit = const Duration(days: 90); break;
      case '6 Months': limit = const Duration(days: 180); break;
      case '1 Year': limit = const Duration(days: 365); break;
      default: return;
    }
    searchHistory.removeWhere((item) => now.difference(item.timestamp) > limit);
    StorageService.saveHistory(searchHistory);
  }

  void _updateEngineSettings({double? accuracy, String? period}) {
    setState(() {
      if (accuracy != null) accuracySetting = accuracy;
      if (period != null) {
        autoDeletePeriod = period;
        _pruneSearchHistory();
      }
    });
    StorageService.saveEngineSettings(accuracy: accuracySetting, period: autoDeletePeriod);
  }

  void toggleFavorite(Movie movie) {
    setState(() {
      movie.isFavorite = !movie.isFavorite;
      if (movie.isFavorite) {
        if (!favoriteMovies.contains(movie)) favoriteMovies.add(movie);
      } else {
        favoriteMovies.remove(movie);
      }
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    _pageController.dispose();
    _tabController.dispose();
    _qwen.unload();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NLP Movie Explorer'),
        elevation: 2,
        actions: [IconButton(tooltip: 'Load local Qwen model', icon: const Icon(Icons.memory), onPressed: _loadQwenModel)],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.movie_filter), text: 'Discover Engine'),
            Tab(icon: Icon(Icons.favorite), text: 'Favorites Vault'),
          ],
        ),
      ),
      drawer: CustomDrawer(
        isDarkMode: widget.isDarkMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        currentThemeColor: widget.currentThemeColor,
        themeColors: widget.themeColors,
        onColorChanged: widget.onColorChanged,
        accuracySetting: accuracySetting,
        onAccuracyChanged: (val) => _updateEngineSettings(accuracy: val),
        autoDeletePeriod: autoDeletePeriod,
        deleteOptions: deleteOptions,
        onAutoDeleteChanged: (val) {
          if (val != null) _updateEngineSettings(period: val);
        },
        searchHistory: searchHistory,
        onHistoryItemTap: (query) {
          _chatController.text = query;
          Navigator.pop(context);
        },
      ),
      body: _datasetLoading || _searching
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(_datasetLoading ? 'Loading TMDB catalog…' : 'Qwen is understanding your query…'), Text(_modelStatus, style: Theme.of(context).textTheme.bodySmall)]))
          : TabBarView(
        controller: _tabController,
        children: [
          DiscoverTab(
            searchResults: searchResults,
            pageController: _pageController,
            themeColor: widget.currentThemeColor,
            onToggleFavorite: toggleFavorite,
            chatMessages: chatMessages,
            chatController: _chatController,
            onQuerySubmitted: executeSearch,
          ),
          FavoritesTab(
            favoriteMovies: favoriteMovies,
            themeColor: widget.currentThemeColor,
            onToggleFavorite: toggleFavorite,
          ),
        ],
      ),
    );
  }
}

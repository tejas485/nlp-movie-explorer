import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_sliding_panel.dart';

class DiscoverTab extends StatelessWidget {
  final List<Movie> searchResults;
  final PageController pageController;
  final Color themeColor;
  final Function(Movie) onToggleFavorite;
  final List<Map<String, dynamic>> chatMessages;
  final TextEditingController chatController;
  final Function(String) onQuerySubmitted;

  const DiscoverTab({
    super.key,
    required this.searchResults,
    required this.pageController,
    required this.themeColor,
    required this.onToggleFavorite,
    required this.chatMessages,
    required this.chatController,
    required this.onQuerySubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: searchResults.isEmpty
              ? Center(child: Text('No active search matches display models yet.', style: Theme.of(context).textTheme.bodyLarge))
              : Stack(
            alignment: Alignment.center,
            children: [
              PageView.builder(
                controller: pageController,
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  return MovieSlidingPanel(
                    movie: searchResults[index],
                    themeColor: themeColor,
                    onToggleFavorite: () => onToggleFavorite(searchResults[index]),
                  );
                },
              ),
              Positioned(
                left: 4,
                child: IconButton.filledTonal(
                  icon: const Icon(Icons.arrow_left),
                  onPressed: () => pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                ),
              ),
              Positioned(
                right: 4,
                child: IconButton.filledTonal(
                  icon: const Icon(Icons.arrow_right),
                  onPressed: () => pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          flex: 5,
          child: Container(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black26 : Colors.grey[200],
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: chatMessages.length,
                    itemBuilder: (context, idx) {
                      final msg = chatMessages[idx];
                      final isUser = msg['isUser'] as bool;
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isUser ? themeColor : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16).copyWith(
                              bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
                              topLeft: !isUser ? const Radius.circular(0) : const Radius.circular(16),
                            ),
                          ),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          child: Text(msg['text'], style: TextStyle(color: isUser ? Colors.white : null)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          decoration: InputDecoration(
                            hintText: 'Enter search request context parsing patterns...',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onSubmitted: onQuerySubmitted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FloatingActionButton.small(
                        backgroundColor: themeColor,
                        onPressed: () => onQuerySubmitted(chatController.text),
                        child: const Icon(Icons.send, color: Colors.white),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        )
      ],
    );
  }
}

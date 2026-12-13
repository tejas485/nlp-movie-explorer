import 'package:flutter/material.dart';
import '../models/search_history_item.dart';

class CustomDrawer extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeModeChanged;
  final Color currentThemeColor;
  final List<Color> themeColors;
  final ValueChanged<Color> onColorChanged;
  final double accuracySetting;
  final ValueChanged<double> onAccuracyChanged;
  final String autoDeletePeriod;
  final List<String> deleteOptions;
  final ValueChanged<String?> onAutoDeleteChanged;
  final List<SearchHistoryItem> searchHistory;
  final ValueChanged<String> onHistoryItemTap;

  const CustomDrawer({
    super.key,
    required this.isDarkMode,
    required this.onThemeModeChanged,
    required this.currentThemeColor,
    required this.themeColors,
    required this.onColorChanged,
    required this.accuracySetting,
    required this.onAccuracyChanged,
    required this.autoDeletePeriod,
    required this.deleteOptions,
    required this.onAutoDeleteChanged,
    required this.searchHistory,
    required this.onHistoryItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          children: [
            Text('System Parameters', style: Theme.of(context).textTheme.headlineMedium),
            const Divider(),
            ListTile(
              title: const Text('Night Mode Interface'),
              trailing: Switch(value: isDarkMode, onChanged: onThemeModeChanged),
            ),
            const SizedBox(height: 12),
            Text('Theme Palette Accent', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6, mainAxisSpacing: 6, crossAxisSpacing: 6),
              itemCount: themeColors.length,
              itemBuilder: (context, index) {
                final color = themeColors[index];
                return GestureDetector(
                  onTap: () => onColorChanged(color),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: currentThemeColor == color ? Border.all(color: Colors.white, width: 3) : null,
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 32),
            Text('NLP Match Precision Constraint: ${accuracySetting.toInt()}%', style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: accuracySetting,
              min: 0, max: 100,
              divisions: 100,
              label: '${accuracySetting.toInt()}%',
              onChanged: onAccuracyChanged,
            ),
            const Divider(),
            Text('Archive Auto-Clean Strategy', style: Theme.of(context).textTheme.titleMedium),
            DropdownButton<String>(
              value: autoDeletePeriod,
              isExpanded: true,
              items: deleteOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: onAutoDeleteChanged,
            ),
            const Divider(height: 32),
            Text('Search Query History Logs', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            searchHistory.isEmpty
                ? const Text('Logs empty.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: searchHistory.length,
              itemBuilder: (context, idx) => ListTile(
                dense: true,
                leading: const Icon(Icons.history, size: 16),
                title: Text(searchHistory[idx].query, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => onHistoryItemTap(searchHistory[idx].query),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

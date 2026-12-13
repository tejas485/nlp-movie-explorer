import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/search_history_item.dart';

class StorageService {
  static const String _keyDarkMode = 'isDarkMode';
  static const String _keyThemeColor = 'themeColorValue';
  static const String _keyAccuracy = 'accuracySetting';
  static const String _keyAutoDelete = 'autoDeletePeriod';
  static const String _keyHistory = 'searchHistoryList';

  // Save basic theme configuration primitives
  static Future<void> saveThemeSettings({required bool isDarkMode, required Color color}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDarkMode);
    await prefs.setInt(_keyThemeColor, color.toARGB32());
  }

  // Load saved theme states or provide defaults
  static Future<Map<String, dynamic>> loadThemeSettings(Color defaultColor) async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_keyDarkMode) ?? true;
    final colorValue = prefs.getInt(_keyThemeColor);
    final color = colorValue != null ? Color(colorValue) : defaultColor;
    return {'isDarkMode': isDark, 'themeColor': color};
  }

  // Save filter metrics and dropdown cleanup options
  static Future<void> saveEngineSettings({required double accuracy, required String period}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyAccuracy, accuracy);
    await prefs.setString(_keyAutoDelete, period);
  }

  // Load system execution restrictions
  static Future<Map<String, dynamic>> loadEngineSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'accuracy': prefs.getDouble(_keyAccuracy) ?? 80.0,
      'period': prefs.getString(_keyAutoDelete) ?? 'Never',
    };
  }

  // Save the complete search history log collection
  static Future<void> saveHistory(List<SearchHistoryItem> history) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encodedList = history.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_keyHistory, encodedList);
  }

  // Read search logs back into application memory models
  static Future<List<SearchHistoryItem>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? encodedList = prefs.getStringList(_keyHistory);
    if (encodedList == null) return [];

    return encodedList.map((item) {
      return SearchHistoryItem.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }
}

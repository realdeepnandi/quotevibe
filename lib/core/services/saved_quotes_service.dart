import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'quotes_service.dart';

class SavedQuotesService {
  static const String _savedQuotesKey = 'saved_quotes';

  static Future<List<Quote>> getSavedQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    final savedQuotesJson = prefs.getStringList(_savedQuotesKey) ?? [];

    return savedQuotesJson
        .map((quoteJson) => Quote.fromJson(json.decode(quoteJson)))
        .toList();
  }

  static Future<bool> isQuoteSaved(Quote quote) async {
    final savedQuotes = await getSavedQuotes();
    return savedQuotes.any((savedQuote) =>
        savedQuote.text == quote.text && savedQuote.author == quote.author);
  }

  static Future<void> saveQuote(Quote quote) async {
    final prefs = await SharedPreferences.getInstance();
    final savedQuotes = await getSavedQuotes();

    // Check if quote is already saved
    final isAlreadySaved = savedQuotes.any((savedQuote) =>
        savedQuote.text == quote.text && savedQuote.author == quote.author);

    if (!isAlreadySaved) {
      savedQuotes.insert(0, quote); // Add to beginning of list

      final savedQuotesJson = savedQuotes
          .map((q) => json.encode({
                'quote': q.text,
                'author': q.author,
              }))
          .toList();

      await prefs.setStringList(_savedQuotesKey, savedQuotesJson);
    }
  }

  static Future<void> unsaveQuote(Quote quote) async {
    final prefs = await SharedPreferences.getInstance();
    final savedQuotes = await getSavedQuotes();

    savedQuotes.removeWhere((savedQuote) =>
        savedQuote.text == quote.text && savedQuote.author == quote.author);

    final savedQuotesJson = savedQuotes
        .map((q) => json.encode({
              'quote': q.text,
              'author': q.author,
            }))
        .toList();

    await prefs.setStringList(_savedQuotesKey, savedQuotesJson);
  }

  static Future<void> toggleSaveQuote(Quote quote) async {
    final isCurrentlySaved = await isQuoteSaved(quote);

    if (isCurrentlySaved) {
      await unsaveQuote(quote);
    } else {
      await saveQuote(quote);
    }
  }

  static Future<int> getSavedQuotesCount() async {
    final savedQuotes = await getSavedQuotes();
    return savedQuotes.length;
  }

  static Future<void> clearAllSavedQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_savedQuotesKey);
  }
}
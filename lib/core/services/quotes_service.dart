import 'package:dio/dio.dart';
import 'dart:math';

class Quote {
  final String text;
  final String author;

  Quote({required this.text, required this.author});

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      text: json['quote']?.toString().trim() ?? '',
      author: json['author']?.toString().trim() ?? 'Unknown',
    );
  }
}

class QuotesService {
  static const String _baseUrl = 'https://dummyjson.com/quotes';
  static const int _totalQuotes = 1500; // DummyJSON has quotes with IDs 1-1500+

  final Dio _dio = Dio();
  final Random _random = Random();

  QuotesService() {
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<Quote> getRandomQuote() async {
    try {
      // Generate random quote ID
      final randomId = _random.nextInt(_totalQuotes) + 1;

      final response = await _dio.get('$_baseUrl/$randomId');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final quote = Quote.fromJson(data);

          // Validate quote has content
          if (quote.text.isEmpty) {
            throw Exception('Empty quote received');
          }

          return quote;
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load quote');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Request timeout. Please try again.');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to load quote: $e');
    }
  }

  Future<Quote> getQuoteById(int id) async {
    try {
      final response = await _dio.get('$_baseUrl/$id');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return Quote.fromJson(data);
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load quote');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to load quote: $e');
    }
  }

  Future<List<Quote>> getQuotes({int limit = 10, int skip = 0}) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic> && data.containsKey('quotes')) {
          final quotesData = data['quotes'] as List;
          return quotesData
              .map((json) => Quote.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('Unexpected response format');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load quotes');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to load quotes: $e');
    }
  }

  Future<List<Quote>> getRandomQuotes({int count = 5}) async {
    final List<Quote> quotes = [];
    final Set<int> usedIds = {};

    for (int i = 0; i < count; i++) {
      try {
        int randomId;
        do {
          randomId = _random.nextInt(_totalQuotes) + 1;
        } while (usedIds.contains(randomId) && usedIds.length < _totalQuotes);

        usedIds.add(randomId);
        final quote = await getQuoteById(randomId);
        quotes.add(quote);

        // Small delay between requests to be respectful to the API
        if (i < count - 1) {
          await Future.delayed(const Duration(milliseconds: 200));
        }
      } catch (e) {
        // Continue trying if one request fails
        continue;
      }
    }

    if (quotes.isEmpty) {
      throw Exception('Failed to load any quotes');
    }

    return quotes;
  }
}
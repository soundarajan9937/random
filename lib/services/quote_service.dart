import 'dart:math';
import '../data/quotes_data.dart';
import '../models/quote.dart';

class QuoteCategoryInfo {
  final String name;
  final String description;
  final int iconCodePoint;

  const QuoteCategoryInfo({
    required this.name,
    required this.description,
    required this.iconCodePoint,
  });
}

class QuoteService {
  static final QuoteService _instance = QuoteService._internal();
  factory QuoteService() => _instance;
  QuoteService._internal();

  final List<Quote> _quotes = List.unmodifiable(initialQuotes);
  final Random _random = Random();

  List<Quote> getAllQuotes() => _quotes;

  List<String> get categories => const [
        'Motivation',
        'Success',
        'Education',
        'Life',
        'Dreams',
        'Happiness',
        'Confidence',
        'Hard Work',
        'Friendship',
        'Positive Thinking',
      ];

  List<Quote> getQuotesByCategory(String category) {
    return _quotes
        .where((q) => q.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  Quote? getQuoteById(int id) {
    try {
      return _quotes.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Selects a random quote, guaranteeing it does not match [currentQuote] if possible.
  Quote getRandomQuote({Quote? currentQuote}) {
    if (_quotes.isEmpty) {
      throw StateError('Quotes list cannot be empty.');
    }
    if (_quotes.length == 1) {
      return _quotes.first;
    }

    Quote nextQuote;
    int attempts = 0;
    do {
      final index = _random.nextInt(_quotes.length);
      nextQuote = _quotes[index];
      attempts++;
    } while (currentQuote != null &&
        nextQuote.id == currentQuote.id &&
        attempts < 20);

    return nextQuote;
  }

  /// Selects a random quote within a specific category, avoiding immediate consecutive repeat.
  Quote getRandomQuoteByCategory(String category, {Quote? currentQuote}) {
    final categoryQuotes = getQuotesByCategory(category);
    if (categoryQuotes.isEmpty) {
      return getRandomQuote(currentQuote: currentQuote);
    }
    if (categoryQuotes.length == 1) {
      return categoryQuotes.first;
    }

    Quote nextQuote;
    int attempts = 0;
    do {
      final index = _random.nextInt(categoryQuotes.length);
      nextQuote = categoryQuotes[index];
      attempts++;
    } while (currentQuote != null &&
        nextQuote.id == currentQuote.id &&
        attempts < 20);

    return nextQuote;
  }

  /// Generates a deterministic Quote of the Day based on the current calendar date.
  /// Same quote stays for all 24 hours of that calendar day and changes next day.
  Quote getQuoteOfTheDay([DateTime? date]) {
    final targetDate = date ?? DateTime.now();
    // Deterministic date integer: YYYYMMDD
    final dateCode = targetDate.year * 10000 + targetDate.month * 100 + targetDate.day;
    // Linear congruential generator step for good uniform scattering across quote indices
    final pseudoHash = (dateCode * 1103515245 + 12345) & 0x7FFFFFFF;
    final index = pseudoHash % _quotes.length;
    return _quotes[index];
  }
}

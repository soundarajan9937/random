import 'package:flutter_test/flutter_test.dart';
import 'package:random_quote_generator/models/quote.dart';
import 'package:random_quote_generator/services/quote_service.dart';

void main() {
  group('Quote Model and Collection Tests', () {
    final quoteService = QuoteService();

    test('Collection has between 100 and 200 quotes', () {
      final quotes = quoteService.getAllQuotes();
      expect(quotes.length, greaterThanOrEqualTo(100));
      expect(quotes.length, lessThanOrEqualTo(200));
    });

    test('All 10 required categories are present with quotes', () {
      const requiredCategories = [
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

      expect(quoteService.categories.length, equals(10));

      for (final category in requiredCategories) {
        final categoryQuotes = quoteService.getQuotesByCategory(category);
        expect(categoryQuotes.isNotEmpty, isTrue,
            reason: 'Category $category should have quotes');
      }
    });

    test('Random quote generator avoids immediate consecutive repeat', () {
      final quote1 = quoteService.getRandomQuote();
      // Generate 20 consecutive quotes ensuring none matches the current quote immediately
      var current = quote1;
      for (int i = 0; i < 20; i++) {
        final nextQuote = quoteService.getRandomQuote(currentQuote: current);
        expect(nextQuote.id, isNot(equals(current.id)));
        current = nextQuote;
      }
    });

    test('Quote of the Day is consistent for the same calendar date', () {
      final dateA = DateTime(2026, 11, 23, 8, 30);
      final dateB = DateTime(2026, 11, 23, 21, 45);
      final nextDay = DateTime(2026, 11, 24, 8, 30);

      final quoteA = quoteService.getQuoteOfTheDay(dateA);
      final quoteB = quoteService.getQuoteOfTheDay(dateB);
      final quoteNext = quoteService.getQuoteOfTheDay(nextDay);

      expect(quoteA.id, equals(quoteB.id));
      // Next day should have a different quote
      expect(quoteA.id, isNot(equals(quoteNext.id)));
    });

    test('Quote model JSON serialization and copyWith work as expected', () {
      const original = Quote(
        id: 999,
        text: 'Test Quote',
        author: 'Test Author',
        category: 'Motivation',
      );

      final json = original.toJson();
      final restored = Quote.fromJson(json);

      expect(restored.id, equals(original.id));
      expect(restored.text, equals(original.text));
      expect(restored.author, equals(original.author));
      expect(restored.category, equals(original.category));
      expect(restored, equals(original));

      final modified = original.copyWith(author: 'Updated Author');
      expect(modified.author, equals('Updated Author'));
      expect(modified.text, equals(original.text));
    });
  });
}

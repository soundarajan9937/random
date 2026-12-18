import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';
import '../theme/app_theme.dart';
import '../widgets/new_quote_button.dart';
import '../widgets/quote_card.dart';
import '../widgets/quote_of_the_day.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenSettings;

  const HomeScreen({
    super.key,
    this.onOpenSettings,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final QuoteService _quoteService = QuoteService();

  late Quote _dailyQuote;
  late Quote _currentRandomQuote;
  int _quoteCounter = 0;

  @override
  void initState() {
    super.initState();
    _dailyQuote = _quoteService.getQuoteOfTheDay();
    _currentRandomQuote = _quoteService.getRandomQuote();
  }

  void _loadNewRandomQuote() {
    setState(() {
      _currentRandomQuote = _quoteService.getRandomQuote(
        currentQuote: _currentRandomQuote,
      );
      _quoteCounter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RANDOM QUOTE GENERATOR',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: isDark ? AppColors.textLight : AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Words that inspire your day',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onOpenSettings != null)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onOpenSettings,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : AppColors.secondary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.settings_outlined,
                            size: 22,
                            color: isDark ? AppColors.primaryLight : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Quote of the Day Section
              QuoteOfTheDaySection(
                quote: _dailyQuote,
                onFavoriteChanged: () => setState(() {}),
              ),
              const SizedBox(height: 28),

              // Main Random Quote Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primaryLight.withValues(alpha: 0.18)
                              : AppColors.secondary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.casino_outlined,
                          color: isDark ? AppColors.primaryLight : AppColors.primary,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'RANDOM INSPIRATION',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: isDark ? AppColors.primaryLight : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.secondaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '#${_currentRandomQuote.id}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Animated Main Random Quote Card
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slideAnimation = Tween<Offset>(
                    begin: const Offset(0.04, 0.0),
                    end: Offset.zero,
                  ).animate(animation);

                  return SlideTransition(
                    position: slideAnimation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<int>(_quoteCounter),
                  child: QuoteCard(
                    quote: _currentRandomQuote,
                    showCategory: true,
                    onFavoriteChanged: () => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Large New Quote Button
              NewQuoteButton(
                onPressed: _loadNewRandomQuote,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

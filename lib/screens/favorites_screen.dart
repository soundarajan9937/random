import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/favorites_service.dart';
import '../services/quote_service.dart';
import '../theme/app_theme.dart';
import '../widgets/quote_card.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback? onExploreTap;

  const FavoritesScreen({
    super.key,
    this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesService = FavoritesService();
    final quoteService = QuoteService();

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: favoritesService,
          builder: (context, _) {
            final allQuotes = quoteService.getAllQuotes();
            final favoriteQuotes = favoritesService.getFavoriteQuotes(allQuotes);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top App Bar / Title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Favorite Quotes',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: isDark ? AppColors.textLight : AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your personal sanctuary of wisdom',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
                              ),
                            ),
                          ],
                        ),
                        if (favoriteQuotes.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.favoriteHeart.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  size: 16,
                                  color: AppColors.favoriteHeart,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${favoriteQuotes.length}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.favoriteHeart,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Content: Empty State vs List of Favorite Quotes
                if (favoriteQuotes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _FavoritesEmptyState(
                      isDark: isDark,
                      onExploreTap: onExploreTap,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final quote = favoriteQuotes[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: QuoteCard(
                              quote: quote,
                              showCategory: true,
                            ),
                          );
                        },
                        childCount: favoriteQuotes.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FavoritesEmptyState extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onExploreTap;

  const _FavoritesEmptyState({
    required this.isDark,
    this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark
                    : AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.favorite_border_rounded,
                  size: 48,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Favorites Yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textLight : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tap the heart icon on any quote to save it here for quick inspiration anytime.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                height: 1.5,
                color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
              ),
            ),
            if (onExploreTap != null) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: onExploreTap,
                icon: const Icon(Icons.explore_rounded, size: 20),
                label: const Text('Discover Quotes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

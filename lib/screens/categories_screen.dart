import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';
import '../theme/app_theme.dart';
import '../widgets/quote_card.dart';

class CategoryItemData {
  final String name;
  final String subtitle;
  final IconData icon;
  final List<Color> lightGradient;
  final List<Color> darkGradient;

  const CategoryItemData({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.lightGradient,
    required this.darkGradient,
  });
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const List<CategoryItemData> categoryData = [
    CategoryItemData(
      name: 'Motivation',
      subtitle: 'Ignite your inner drive',
      icon: Icons.local_fire_department_rounded,
      lightGradient: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
      darkGradient: [Color(0xFF312E52), Color(0xFF282545)],
    ),
    CategoryItemData(
      name: 'Success',
      subtitle: 'Pathways to triumph',
      icon: Icons.emoji_events_rounded,
      lightGradient: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
      darkGradient: [Color(0xFF453A22), Color(0xFF2C2618)],
    ),
    CategoryItemData(
      name: 'Education',
      subtitle: 'Wisdom and lifelong learning',
      icon: Icons.menu_book_rounded,
      lightGradient: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
      darkGradient: [Color(0xFF223E2A), Color(0xFF192B1E)],
    ),
    CategoryItemData(
      name: 'Life',
      subtitle: 'Reflections on the human journey',
      icon: Icons.spa_rounded,
      lightGradient: [Color(0xFFE1F5FE), Color(0xFFB3E5FC)],
      darkGradient: [Color(0xFF1F3B4D), Color(0xFF172935)],
    ),
    CategoryItemData(
      name: 'Dreams',
      subtitle: 'Daring to reach the stars',
      icon: Icons.nights_stay_rounded,
      lightGradient: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
      darkGradient: [Color(0xFF3C234E), Color(0xFF291836)],
    ),
    CategoryItemData(
      name: 'Happiness',
      subtitle: 'Cultivating joy and peace',
      icon: Icons.sentiment_very_satisfied_rounded,
      lightGradient: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
      darkGradient: [Color(0xFF48341E), Color(0xFF2E2214)],
    ),
    CategoryItemData(
      name: 'Confidence',
      subtitle: 'Unshakable self-belief',
      icon: Icons.shield_rounded,
      lightGradient: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
      darkGradient: [Color(0xFF322754), Color(0xFF211A37)],
    ),
    CategoryItemData(
      name: 'Hard Work',
      subtitle: 'Grit, persistence, and sweat',
      icon: Icons.fitness_center_rounded,
      lightGradient: [Color(0xFFFBE9E7), Color(0xFFFFCCBC)],
      darkGradient: [Color(0xFF442721), Color(0xFF2D1B17)],
    ),
    CategoryItemData(
      name: 'Friendship',
      subtitle: 'Bonds of love and trust',
      icon: Icons.favorite_rounded,
      lightGradient: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
      darkGradient: [Color(0xFF462132), Color(0xFF2E1722)],
    ),
    CategoryItemData(
      name: 'Positive Thinking',
      subtitle: 'Radiance and optimism',
      icon: Icons.wb_sunny_rounded,
      lightGradient: [Color(0xFFFFF9C4), Color(0xFFFFF59D)],
      darkGradient: [Color(0xFF453F1D), Color(0xFF2D2A14)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final quoteService = QuoteService();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top App Bar / Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quote Categories',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: isDark ? AppColors.textLight : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Browse curated themes to match your mood',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Grid of 10 Category Cards
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.95,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final cat = categoryData[index];
                    final quotesCount = quoteService.getQuotesByCategory(cat.name).length;

                    return _CategoryCard(
                      category: cat,
                      quotesCount: quotesCount,
                      isDark: isDark,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => CategoryDetailScreen(
                              categoryName: cat.name,
                              categoryItem: cat,
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: categoryData.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryItemData category;
  final int quotesCount;
  final bool isDark;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.quotesCount,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.25)
                    : AppColors.primary.withValues(alpha: 0.05),
                offset: const Offset(0, 6),
                blurRadius: 14,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Icon Badge
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark ? category.darkGradient : category.lightGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(
                      category.icon,
                      color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                      size: 24,
                    ),
                  ),
                ),

                // Name & Subtitle
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textLight : AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Quotes count chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : AppColors.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$quotesCount Quotes',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final CategoryItemData categoryItem;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.categoryItem,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final QuoteService _quoteService = QuoteService();
  late List<Quote> _quotes;
  Quote? _spotlightQuote;

  @override
  void initState() {
    super.initState();
    _quotes = _quoteService.getQuotesByCategory(widget.categoryName);
    if (_quotes.isNotEmpty) {
      _spotlightQuote = _quoteService.getRandomQuoteByCategory(widget.categoryName);
    }
  }

  void _generateNewCategoryQuote() {
    if (_quotes.isEmpty) return;
    setState(() {
      _spotlightQuote = _quoteService.getRandomQuoteByCategory(
        widget.categoryName,
        currentQuote: _spotlightQuote,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        actions: [
          IconButton(
            tooltip: 'New Random Quote in ${widget.categoryName}',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: _generateNewCategoryQuote,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // Spotlight / Random in Category Card
            if (_spotlightQuote != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FEATURED IN ${widget.categoryName.toUpperCase()}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _generateNewCategoryQuote,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Shuffle'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              QuoteCard(
                quote: _spotlightQuote!,
                isFeatured: true,
                showCategory: false,
                onFavoriteChanged: () => setState(() {}),
              ),
              const SizedBox(height: 28),
            ],

            // All Quotes in Category Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ALL ${widget.categoryName.toUpperCase()} QUOTES',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
                  ),
                ),
                Text(
                  '${_quotes.length} total',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // List of Quotes
            ..._quotes.map((quote) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: QuoteCard(
                  quote: quote,
                  showCategory: false,
                  onFavoriteChanged: () => setState(() {}),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

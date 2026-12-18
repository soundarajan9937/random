import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/quote.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';

class QuoteCard extends StatefulWidget {
  final Quote quote;
  final bool showCategory;
  final bool isFeatured;
  final VoidCallback? onFavoriteChanged;

  const QuoteCard({
    super.key,
    required this.quote,
    this.showCategory = true,
    this.isFeatured = false,
    this.onFavoriteChanged,
  });

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> with SingleTickerProviderStateMixin {
  late final AnimationController _heartAnimController;
  late final Animation<double> _heartScale;
  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _heartAnimController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _heartAnimController.dispose();
    super.dispose();
  }

  Future<void> _handleFavoriteToggle() async {
    _heartAnimController.forward(from: 0.0);
    final isFav = await _favoritesService.toggleFavorite(widget.quote);
    widget.onFavoriteChanged?.call();

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.favoriteHeart : Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              isFav ? 'Added to favorites!' : 'Removed from favorites',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _copyQuote() async {
    final textToCopy = '"${widget.quote.text}"\n— ${widget.quote.author}';
    await Clipboard.setData(ClipboardData(text: textToCopy));

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
            SizedBox(width: 12),
            Text(
              'Quote copied successfully!',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareQuote() async {
    final textToShare = '"${widget.quote.text}"\n\n— ${widget.quote.author}\n\nShared from Random Quote Generator';
    await SharePlus.instance.share(
      ShareParams(
        text: textToShare,
        subject: 'Inspirational Quote by ${widget.quote.author}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _favoritesService,
      builder: (context, _) {
        final isFav = _favoritesService.isFavorite(widget.quote.id);

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: widget.isFeatured
                  ? (isDark ? AppColors.primaryLight.withValues(alpha: 0.4) : AppColors.primary.withValues(alpha: 0.25))
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
              width: widget.isFeatured ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.35)
                    : AppColors.primary.withValues(alpha: 0.08),
                offset: const Offset(0, 10),
                blurRadius: 24,
                spreadRadius: 0,
              ),
            ],
            gradient: widget.isFeatured
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            AppColors.cardDark,
                            const Color(0xFF2C2A52),
                          ]
                        : [
                            AppColors.cardLight,
                            AppColors.secondaryLight,
                          ],
                  )
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Decorative Quotation Mark & Category Chip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryLight.withValues(alpha: 0.15)
                          : AppColors.secondary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.format_quote_rounded,
                        color: isDark ? AppColors.primaryLight : AppColors.primary,
                        size: 26,
                      ),
                    ),
                  ),
                  if (widget.showCategory)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : AppColors.secondaryLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 13,
                            color: isDark ? AppColors.primaryLight : AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.quote.category,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),

              // Quote Text
              Text(
                '“${widget.quote.text}”',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: isDark ? AppColors.textLight : AppColors.textDark,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 18),

              // Author Name
              Row(
                children: [
                  Container(
                    width: 20,
                    height: 2,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.quote.author,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Divider
              Divider(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                height: 1,
              ),
              const SizedBox(height: 16),

              // Bottom Action Icons Row: Favorite, Copy, Share
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Copy Button
                  _ActionButton(
                    icon: Icons.copy_rounded,
                    tooltip: 'Copy Quote',
                    onTap: _copyQuote,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),

                  // Share Button
                  _ActionButton(
                    icon: Icons.share_rounded,
                    tooltip: 'Share Quote',
                    onTap: _shareQuote,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),

                  // Favorite Button
                  ScaleTransition(
                    scale: _heartScale,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _handleFavoriteToggle,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isFav
                                ? AppColors.favoriteHeart.withValues(alpha: 0.12)
                                : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: isFav
                                ? AppColors.favoriteHeart
                                : (isDark ? AppColors.textMediumDark : AppColors.textMediumLight),
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: isDark ? AppColors.textMediumDark : AppColors.textMediumLight,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

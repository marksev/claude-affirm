import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category_model.dart';
import '../models/favorites_service.dart';
import '../widgets/animated_background.dart';

class AffirmationScreen extends StatefulWidget {
  final AffirmationCategory category;

  const AffirmationScreen({super.key, required this.category});

  @override
  State<AffirmationScreen> createState() => _AffirmationScreenState();
}

class _AffirmationScreenState extends State<AffirmationScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  late FavoritesService _favoritesService;
  bool _serviceReady = false;
  final Map<int, bool> _favoritesCache = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initFavorites();
  }

  Future<void> _initFavorites() async {
    _favoritesService = await FavoritesService.getInstance();
    for (int i = 0; i < widget.category.affirmations.length; i++) {
      _favoritesCache[i] =
          _favoritesService.isFavorite(widget.category.id, i);
    }
    if (mounted) setState(() => _serviceReady = true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(int index) async {
    HapticFeedback.lightImpact();
    await _favoritesService.toggleFavorite(widget.category.id, index);
    if (mounted) {
      setState(() {
        _favoritesCache[index] =
            _favoritesService.isFavorite(widget.category.id, index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedGradientBackground(
        colors: widget.category.gradientColors,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (page) {
                HapticFeedback.selectionClick();
                setState(() => _currentPage = page);
              },
              itemCount: widget.category.affirmations.length,
              itemBuilder: (context, index) {
                return _AffirmationPage(
                  affirmation: widget.category.affirmations[index],
                  isFavorite: _favoritesCache[index] ?? false,
                  onFavoriteToggle: _serviceReady
                      ? () => _toggleFavorite(index)
                      : null,
                  isCurrentPage: index == _currentPage,
                  index: index,
                  total: widget.category.affirmations.length,
                );
              },
            ),
            // Back button
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
            // Category name
            Positioned(
              top: MediaQuery.of(context).padding.top + 22,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  widget.category.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            // Progress indicator
            Positioned(
              right: 16,
              top: MediaQuery.of(context).padding.top + 80,
              bottom: 80,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.category.affirmations.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    width: 4,
                    height: i == _currentPage ? 20 : 4,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AffirmationPage extends StatefulWidget {
  final String affirmation;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final bool isCurrentPage;
  final int index;
  final int total;

  const _AffirmationPage({
    required this.affirmation,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.isCurrentPage,
    required this.index,
    required this.total,
  });

  @override
  State<_AffirmationPage> createState() => _AffirmationPageState();
}

class _AffirmationPageState extends State<_AffirmationPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Quote mark
            Text(
              '"',
              style: GoogleFonts.playfairDisplay(
                fontSize: 80,
                color: Colors.white.withOpacity(0.2),
                height: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.affirmation,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.4,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 40),
            // Favorite button
            GestureDetector(
              onTap: widget.onFavoriteToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: widget.isFavorite
                      ? Colors.white.withOpacity(0.25)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        widget.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: widget.isFavorite
                            ? const Color(0xFFFF6B9D)
                            : Colors.white,
                        size: 20,
                        key: ValueKey(widget.isFavorite),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.isFavorite ? 'Saved' : 'Save',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80),
            // Swipe hint
            if (widget.index < widget.total - 1)
              Column(
                children: [
                  Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: Colors.white.withOpacity(0.4),
                    size: 28,
                  ),
                  Text(
                    'Swipe up',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

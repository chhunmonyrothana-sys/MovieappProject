import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/favorites_provider.dart';
import '../widgets/movie_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().favorites;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFF0A0E1A),
            surfaceTintColor: Colors.transparent,
            floating: true,
            snap: true,
            elevation: 0,
            title: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'MY ',
                    style: TextStyle(
                      color: Color(0xFFF5C842),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                  TextSpan(
                    text: 'FAVORITES',
                    style: TextStyle(
                      color: Color(0xFFF0EDE8),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (favorites.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5C842).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFF5C842).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${favorites.length}',
                    style: const TextStyle(
                      color: Color(0xFFF5C842),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          if (favorites.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(),
            )
          else ...[
            // Filter pills row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(label: 'All', isSelected: true),
                      const SizedBox(width: 8),
                      _FilterPill(label: 'Movies', isSelected: false),
                      const SizedBox(width: 8),
                      _FilterPill(label: 'Series', isSelected: false),
                    ],
                  ),
                ),
              ),
            ),

            // Count row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
                child: Row(
                  children: [
                    Text(
                      '${favorites.length} SAVED',
                      style: TextStyle(
                        color: const Color(0xFF8B92A5).withOpacity(0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2-column grid
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => MovieCard(movie: favorites[index]),
                  childCount: favorites.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,        // ← changed from 3 to 2
                  childAspectRatio: 0.62,   // ← adjusted for 2-col comfort
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 18,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Outer glow ring
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF5C842).withOpacity(0.05),
              border: Border.all(
                color: const Color(0xFFF5C842).withOpacity(0.15),
                width: 1.5,
              ),
            ),
            child: Center(
              // Inner circle
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF5C842).withOpacity(0.1),
                  border: Border.all(
                    color: const Color(0xFFF5C842).withOpacity(0.25),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: Color(0xFFF5C842),
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'NO FAVORITES YET',
            style: TextStyle(
              color: Color(0xFFF0EDE8),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap the heart icon on any movie\nto save it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF8B92A5).withOpacity(0.7),
              fontSize: 13,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 28),
          // CTA button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFF5C842).withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFF5C842).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Text(
              'BROWSE MOVIES',
              style: TextStyle(
                color: Color(0xFFF5C842),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _FilterPill({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFF5C842).withOpacity(0.12)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? const Color(0xFFF5C842).withOpacity(0.4)
              : Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? const Color(0xFFF5C842)
              : const Color(0xFF8B92A5),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
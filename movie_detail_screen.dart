import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../services/favorites_provider.dart';
import '../widgets/movie_section.dart';
import 'person_detail_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final TMDBService _service = TMDBService();
  MovieDetail? _movie;
  List<Movie> _recommendations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await _service.getMovieDetail(widget.movieId);
      final recs = await _service.getRecommendations(widget.movieId);
      setState(() {
        _movie = detail;
        _recommendations = recs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0E1A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFF5C842)),
        ),
      );
    }

    if (_error != null || _movie == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0E1A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF5C842).withOpacity(0.08),
                  border: Border.all(
                    color: const Color(0xFFF5C842).withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: const Icon(Icons.error_outline_rounded,
                    color: Color(0xFFF5C842), size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final movie = _movie!;
    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(movie.id);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        slivers: [
          // ── App Bar with backdrop ──
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E1A),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFFF0EDE8),
                  size: 16,
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => favorites.toggleFavorite(movie),
                child: Container(
                  margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isFav
                        ? const Color(0xFFF5C842).withOpacity(0.15)
                        : Colors.black.withOpacity(0.45),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isFav
                          ? const Color(0xFFF5C842).withOpacity(0.4)
                          : Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? const Color(0xFFF5C842) : const Color(0xFFB0ADAA),
                    size: 18,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: movie.backdropUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        Container(color: const Color(0xFF131929)),
                  ),
                  // Bottom fade into bg
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF0A0E1A).withOpacity(0.5),
                          const Color(0xFF0A0E1A),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                  // Side vignette
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          const Color(0xFF0A0E1A).withOpacity(0.25),
                          Colors.transparent,
                          const Color(0xFF0A0E1A).withOpacity(0.25),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Title ──
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Color(0xFFF0EDE8),
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                      height: 1.15,
                    ),
                  ),

                  // ── Tagline ──
                  if (movie.tagline.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      movie.tagline,
                      style: TextStyle(
                        color: const Color(0xFF8B92A5).withOpacity(0.8),
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // ── Stats row ──
                  Row(
                    children: [
                      _StatBadge(
                        icon: Icons.star_rounded,
                        iconColor: const Color(0xFFF5C842),
                        label:
                            '${movie.voteAverage.toStringAsFixed(1)}  ·  ${movie.voteCount}',
                      ),
                      const SizedBox(width: 8),
                      _StatBadge(
                        icon: Icons.access_time_rounded,
                        iconColor: const Color(0xFFB0ADAA),
                        label: '${movie.runtime} min',
                      ),
                      const SizedBox(width: 8),
                      _StatBadge(
                        icon: Icons.calendar_today_rounded,
                        iconColor: const Color(0xFFB0ADAA),
                        label: movie.year,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Genre pills ──
                  if (movie.genres.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: movie.genres.map((g) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5C842).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF5C842).withOpacity(0.25),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            g.name,
                            style: const TextStyle(
                              color: Color(0xFFF5C842),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 22),

                  // ── Overview ──
                  _SectionLabel(label: 'OVERVIEW'),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview.isNotEmpty
                        ? movie.overview
                        : 'No overview available.',
                    style: TextStyle(
                      color: const Color(0xFFB0ADAA).withOpacity(0.9),
                      fontSize: 14,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Cast ──
                  if (movie.cast.isNotEmpty) ...[
                    _SectionLabel(label: 'CAST'),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: movie.cast.length,
                        itemBuilder: (context, index) {
                          final actor = movie.cast[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PersonDetailScreen(personId: actor.id),
                                ),
                              );
                            },
                            child: Container(
                              width: 82,
                              margin: const EdgeInsets.only(right: 14),
                              child: Column(
                                children: [
                                  // Avatar with gold ring when tapped
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.1),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: actor.profileUrl,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Container(
                                          color: const Color(0xFF1A2235),
                                          child: const Icon(
                                            Icons.person_rounded,
                                            color: Color(0xFF4A5568),
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    actor.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFF0EDE8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    actor.character,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xFF8B92A5)
                                          .withOpacity(0.7),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),

          // ── Recommendations ──
          if (_recommendations.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                    child: _SectionLabel(label: 'YOU MIGHT ALSO LIKE'),
                  ),
                  MovieSection(
                    title: '',
                    movies: _recommendations,
                    hideTitle: true,   // add this param to MovieSection if not present
                  ),
                ],
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ── Reusable widgets ─────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF0EDE8),
            fontSize: 11,
            fontWeight: FontWeight.w700,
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
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _StatBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFB0ADAA),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
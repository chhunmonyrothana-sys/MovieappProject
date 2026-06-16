import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/movie_section.dart';
import 'search_screen.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TMDBService _service = TMDBService();

  List<Movie> _trending = [];
  List<Movie> _popular = [];
  List<Movie> _topRated = [];
  List<Movie> _nowPlaying = [];
  List<Movie> _upcoming = [];

  bool _loading = true;
  String? _error;

  final List<String> _genres = ['All', 'Action', 'Drama', 'Sci-Fi', 'Comedy', 'Horror', 'Thriller'];
  int _selectedGenre = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getTrending(),
        _service.getPopular(),
        _service.getTopRated(),
        _service.getNowPlaying(),
        _service.getUpcoming(),
      ]);
      setState(() {
        _trending = results[0];
        _popular = results[1];
        _topRated = results[2];
        _nowPlaying = results[3];
        _upcoming = results[4];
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
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF5C842)),
            )
          : _error != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  color: const Color(0xFFF5C842),
                  backgroundColor: const Color(0xFF131929),
                  child: CustomScrollView(
                    slivers: [
                      _buildSliverAppBar(),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFeatured(),
                            _buildGenrePills(),
                            const SizedBox(height: 8),
                            MovieSection(title: 'Trending This Week', movies: _trending),
                            MovieSection(title: 'Now Playing', movies: _nowPlaying),
                            MovieSection(title: 'Popular', movies: _popular),
                            MovieSection(title: 'Top Rated', movies: _topRated),
                            MovieSection(title: 'Upcoming', movies: _upcoming),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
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
              child: const Icon(Icons.wifi_off_rounded,
                  color: Color(0xFFF5C842), size: 32),
            ),
            const SizedBox(height: 20),
            const Text(
              'SOMETHING WENT WRONG',
              style: TextStyle(
                color: Color(0xFFF0EDE8),
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 12,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _loadData,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C842),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    color: Color(0xFF0A0E1A),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: const Color(0xFF0A0E1A),
      surfaceTintColor: Colors.transparent,
      floating: true,
      snap: true,
      elevation: 0,
      title: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'CINE',
              style: TextStyle(
                color: Color(0xFFF5C842),
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
              ),
            ),
            TextSpan(
              text: 'HUB',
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
        // Notification bell
        GestureDetector(
          onTap: () {},
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFFB0ADAA),
                  size: 18,
                ),
                // Dot indicator
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5C842),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Search button
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF5C842).withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF5C842).withOpacity(0.35),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: Color(0xFFF5C842),
              size: 18,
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
    );
  }

  Widget _buildGenrePills() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _genres.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = _selectedGenre == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedGenre = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFF5C842)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? const Color(0xFFF5C842)
                      : Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Text(
                _genres[index],
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF0A0E1A)
                      : const Color(0xFF8B92A5),
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatured() {
    if (_trending.isEmpty) return const SizedBox.shrink();
    final featured = _trending.first;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailScreen(movieId: featured.id),
          ),
        );
      },
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: Stack(
          children: [
            // Backdrop image
            Positioned.fill(
              child: Image.network(
                featured.backdropUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF131929),
                ),
              ),
            ),

            // Dark overlay gradient
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      const Color(0xFF0A0E1A).withOpacity(0.5),
                      const Color(0xFF0A0E1A),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // Side vignette
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF0A0E1A).withOpacity(0.3),
                      Colors.transparent,
                      const Color(0xFF0A0E1A).withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),

            // Rating badge — top right
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C842),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Color(0xFF0A0E1A), size: 15),
                    const SizedBox(width: 4),
                    Text(
                      featured.voteAverage.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Color(0xFF0A0E1A),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // "TRENDING #1" badge — top left
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department_rounded,
                        color: Color(0xFFF5C842), size: 13),
                    SizedBox(width: 4),
                    Text(
                      'TRENDING #1',
                      style: TextStyle(
                        color: Color(0xFFF0EDE8),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom info
            Positioned(
              bottom: 18,
              left: 18,
              right: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    featured.title,
                    style: const TextStyle(
                      color: Color(0xFFF0EDE8),
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Buttons row
                  Row(
                    children: [
                      _WatchNowButton(),
                      const SizedBox(width: 8),
                      _MetaPill(
                        label: featured.releaseDate.length >= 4
                            ? featured.releaseDate.substring(0, 4)
                            : featured.releaseDate,
                      ),
                      const SizedBox(width: 8),
                      // Bookmark button
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.bookmark_border_rounded,
                          color: Color(0xFFB0ADAA),
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchNowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5C842),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.play_arrow_rounded, color: Color(0xFF0A0E1A), size: 16),
          SizedBox(width: 4),
          Text(
            'Watch Now',
            style: TextStyle(
              color: Color(0xFF0A0E1A),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  const _MetaPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFB0ADAA),
          fontSize: 11,
        ),
      ),
    );
  }
}
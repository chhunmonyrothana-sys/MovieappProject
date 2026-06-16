import 'dart:async';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/movie_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TMDBService _service = TMDBService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  List<Movie> _results = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search(query);
    });
    setState(() {}); // rebuild to show/hide clear button
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await _service.searchMovies(query);
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _results = [];
      _error = null;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Column(
          children: [

            // ── Search bar row ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 16, 8),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFFF0EDE8),
                        size: 15,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Search field
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFF5C842).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: true,
                        onChanged: _onChanged,
                        style: const TextStyle(
                          color: Color(0xFFF0EDE8),
                          fontSize: 13,
                        ),
                        cursorColor: const Color(0xFFF5C842),
                        decoration: InputDecoration(
                          hintText: 'Search movies...',
                          hintStyle: TextStyle(
                            color: const Color(0xFF8B92A5).withOpacity(0.6),
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFFF5C842),
                            size: 18,
                          ),
                          suffixIcon: _controller.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: _clear,
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFF8B92A5),
                                    size: 16,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Divider ──
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.06),
            ),

            // ── Results count label ──
            if (!_loading && _error == null && _results.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Row(
                  children: [
                    Text(
                      '${_results.length} RESULTS',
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

            // ── Body ──
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF5C842),
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      const Color(0xFFF5C842).withOpacity(0.08),
                                  border: Border.all(
                                    color: const Color(0xFFF5C842)
                                        .withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.wifi_off_rounded,
                                  color: Color(0xFFF5C842),
                                  size: 30,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'SOMETHING WENT WRONG',
                                style: TextStyle(
                                  color: Color(0xFFF0EDE8),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () => _search(_controller.text),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 11),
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
                        )
                      : _results.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _controller.text.isEmpty
                                          ? const Color(0xFFF5C842)
                                              .withOpacity(0.06)
                                          : Colors.white.withOpacity(0.04),
                                      border: Border.all(
                                        color: _controller.text.isEmpty
                                            ? const Color(0xFFF5C842)
                                                .withOpacity(0.2)
                                            : Colors.white.withOpacity(0.08),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      _controller.text.isEmpty
                                          ? Icons.movie_filter_rounded
                                          : Icons.search_off_rounded,
                                      color: _controller.text.isEmpty
                                          ? const Color(0xFFF5C842)
                                          : const Color(0xFF8B92A5),
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    _controller.text.isEmpty
                                        ? 'FIND YOUR MOVIE'
                                        : 'NO RESULTS FOUND',
                                    style: TextStyle(
                                      color: _controller.text.isEmpty
                                          ? const Color(0xFFF0EDE8)
                                          : const Color(0xFF8B92A5),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _controller.text.isEmpty
                                        ? 'Type above to start searching'
                                        : 'Try a different keyword',
                                    style: TextStyle(
                                      color: const Color(0xFF8B92A5)
                                          .withOpacity(0.6),
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 0.55,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: _results.length,
                              itemBuilder: (context, index) {
                                return MovieCard(movie: _results[index]);
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../widgets/movie_card.dart';

class PersonDetailScreen extends StatefulWidget {
  final int personId;

  const PersonDetailScreen({super.key, required this.personId});

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  final TMDBService _service = TMDBService();
  PersonDetail? _person;
  bool _loading = true;
  String? _error;
  bool _bioExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await _service.getPersonDetail(widget.personId);
      setState(() {
        _person = detail;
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

    if (_error != null || _person == null) {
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

    final person = _person!;
    final age = _calculateAge(person.birthday, person.deathday);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──
          SliverAppBar(
            backgroundColor: const Color(0xFF0A0E1A),
            surfaceTintColor: Colors.transparent,
            pinned: true,
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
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
            title: Text(
              person.name.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFF0EDE8),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Profile + Info ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Photo
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: CachedNetworkImage(
                            imageUrl: person.profileUrl,
                            width: 110,
                            height: 165,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              width: 110,
                              height: 165,
                              color: const Color(0xFF131929),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: Color(0xFFF5C842),
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              width: 110,
                              height: 165,
                              color: const Color(0xFF131929),
                              child: const Icon(
                                Icons.person_rounded,
                                color: Color(0xFF4A5568),
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 18),

                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              person.name,
                              style: const TextStyle(
                                color: Color(0xFFF0EDE8),
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (person.knownForDepartment.isNotEmpty)
                              _InfoRow(
                                label: 'Known For',
                                value: person.knownForDepartment,
                              ),
                            if (person.birthday.isNotEmpty)
                              _InfoRow(
                                label: 'Birthday',
                                value: age != null
                                    ? '${person.birthday} ($age yrs)'
                                    : person.birthday,
                              ),
                            if (person.deathday != null)
                              _InfoRow(
                                label: 'Died',
                                value: person.deathday!,
                              ),
                            if (person.placeOfBirth.isNotEmpty)
                              _InfoRow(
                                label: 'Birthplace',
                                value: person.placeOfBirth,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Biography ──
                  if (person.biography.isNotEmpty) ...[
                    _SectionLabel(label: 'BIOGRAPHY'),
                    const SizedBox(height: 12),
                    Text(
                      person.biography,
                      maxLines: _bioExpanded ? null : 5,
                      overflow: _bioExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFFB0ADAA).withOpacity(0.9),
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                    if (person.biography.length > 300) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _bioExpanded = !_bioExpanded),
                        child: Row(
                          children: [
                            Text(
                              _bioExpanded ? 'Show less' : 'Read more',
                              style: const TextStyle(
                                color: Color(0xFFF5C842),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _bioExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFFF5C842),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                  ],

                  // ── Known For ──
                  if (person.credits.isNotEmpty) ...[
                    _SectionLabel(label: 'KNOWN FOR'),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),

          // ── Credits grid ──
          if (person.credits.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      MovieCard(movie: person.credits[index]),
                  childCount: person.credits.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.55,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  int? _calculateAge(String birthday, String? deathday) {
    if (birthday.isEmpty) return null;
    try {
      final birth = DateTime.parse(birthday);
      final end =
          deathday != null ? DateTime.parse(deathday) : DateTime.now();
      int age = end.year - birth.year;
      if (end.month < birth.month ||
          (end.month == birth.month && end.day < birth.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return null;
    }
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────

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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: const Color(0xFF8B92A5).withOpacity(0.7),
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFF0EDE8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
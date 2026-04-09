import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _api = ApiService();
  List<dynamic> _leaderboard = [];
  Map<String, dynamic> _myStats = {};
  int? _myUserId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _myUserId = await _api.getUserId();
    final lb = await _api.getLeaderboard();
    if (_myUserId != null) {
      _myStats = await _api.getStats(_myUserId!);
    }
    if (mounted)
      setState(() {
        _leaderboard = lb;
        _loading = false;
      });
  }

  String _myRang() {
    for (final u in _leaderboard) {
      if (u['user_id'] == _myUserId) return '${u['rang']}';
    }
    return '—';
  }

  Widget _buildRangIcon(int rang) {
    switch (rang) {
      case 1:
        return const Icon(
          Icons.emoji_events,
          color: Color(0xFFD4A953),
          size: 20,
        );
      case 2:
        return const Icon(
          Icons.emoji_events,
          color: Color(0xFF94A3B8),
          size: 18,
        );
      case 3:
        return const Icon(
          Icons.emoji_events,
          color: Color(0xFFB87333),
          size: 16,
        );
      default:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '$rang',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
    }
  }

  Widget _buildLeaderboardItem(dynamic u) {
    final rang = u['rang'] as int;
    final isMe = u['user_id'] == _myUserId;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isMe
            ? const Color(0xFFD4A953).withOpacity(0.08)
            : const Color(0xFF0F1923),
        border: Border.all(
          color: isMe
              ? const Color(0xFFD4A953).withOpacity(0.4)
              : rang == 1
              ? const Color(0xFFD4A953).withOpacity(0.2)
              : const Color(0xFF1E293B),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _buildRangIcon(rang),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              u['nom'],
              style: TextStyle(
                color: isMe ? const Color(0xFFD4A953) : Colors.white,
                fontSize: 13,
                fontWeight: isMe ? FontWeight.w700 : FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.speed_outlined,
                color: Color(0xFF34D399),
                size: 13,
              ),
              const SizedBox(width: 4),
              Text(
                '${u['score_moyen']}%',
                style: const TextStyle(
                  color: Color(0xFF34D399),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showFullLeaderboard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1923),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Classement complet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _leaderboard.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) =>
                  _buildLeaderboardItem(_leaderboard[i]),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top5 = _leaderboard.take(5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('/home'),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF64748B),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Classement',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.leaderboard_outlined,
                    color: Color(0xFFD4A953),
                    size: 20,
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 28),

              if (_loading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFD4A953)),
                  ),
                )
              else
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Stats perso ──
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MES STATS',
                              style: TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 11,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 12),

                            _buildMyStatCard(
                                  icon: Icons.fact_check_outlined,
                                  color: const Color(0xFF6366F1),
                                  value: '${_myStats['tests'] ?? 0}',
                                  label: 'Tests',
                                )
                                .animate()
                                .fadeIn(delay: 150.ms, duration: 400.ms)
                                .slideY(begin: 0.2, end: 0),

                            const SizedBox(height: 10),

                            _buildMyStatCard(
                                  icon: Icons.bar_chart_outlined,
                                  color: const Color(0xFFD4A953),
                                  value: '${_myStats['score_moyen'] ?? 0}%',
                                  label: 'Score moyen',
                                )
                                .animate()
                                .fadeIn(delay: 250.ms, duration: 400.ms)
                                .slideY(begin: 0.2, end: 0),

                            const SizedBox(height: 10),

                            _buildMyStatCard(
                                  icon: Icons.military_tech_outlined,
                                  color: const Color(0xFF34D399),
                                  value: _myRang(),
                                  label: 'Mon rang',
                                )
                                .animate()
                                .fadeIn(delay: 350.ms, duration: 400.ms)
                                .slideY(begin: 0.2, end: 0),
                          ],
                        ),
                      ),

                      const SizedBox(width: 16),

                      // ── Classement Top 5 ──
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CLASSEMENT',
                              style: TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 11,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Top 5
                            ...top5.asMap().entries.map(
                              (e) =>
                                  Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: _buildLeaderboardItem(e.value),
                                      )
                                      .animate()
                                      .fadeIn(
                                        delay: (e.key * 60).ms,
                                        duration: 300.ms,
                                      )
                                      .slideX(begin: 0.2, end: 0),
                            ),

                            // Bouton voir plus
                            if (_leaderboard.length > 5)
                              GestureDetector(
                                onTap: () => _showFullLeaderboard(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F1923),
                                    border: Border.all(
                                      color: const Color(0xFF1E293B),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.expand_more,
                                        color: Color(0xFF64748B),
                                        size: 16,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Voir plus',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ).animate().fadeIn(
                                delay: 400.ms,
                                duration: 300.ms,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 18),
          ),

          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

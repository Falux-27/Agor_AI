import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';

// import 'package:posthog_flutter/posthog_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  String _role = 'student';
  Map<String, dynamic> _stats = {'tests': 0, 'score_moyen': 0, 'domaines': []};
  String _greeting = '';

  @override
  void initState() {
    super.initState();
    //Posthog().capture(eventName: 'test_event', properties: {'test': 'ok'});
    _loadRole();
    _loadStats();
    _buildGreeting();
  }

  Future<void> _loadStats() async {
    final userId = await _api.getUserId();
    if (userId == null) return;
    final stats = await _api.getStats(userId);
    if (mounted) setState(() => _stats = stats);
  }

  Future<void> _loadRole() async {
    final role = await _api.getRole();
    if (role != null && mounted) setState(() => _role = role);
  }

  Future<void> _buildGreeting() async {
    try {
      final user = await _api.getMe();
      // Posthog().identify(
      //   userId: user['id'].toString(),
      //   userProperties: {
      //     'name': user['name'],
      //     'email': user['email'],
      //     'role': user['role'],
      //   },
      // );
      final name = user['name'] ?? 'vous';
      final isFirst = await _api.isFirstLogin();
      final hour = DateTime.now().hour;

      String salut;
      if (isFirst) {
        salut = 'Bienvenu(e)';
        await _api.clearFirstLogin();
      } else if (await _api.isReturningLogin()) {
        salut = 'Heureux de vous revoir';
        await _api.clearReturningLogin();
      } else if (hour >= 4 && hour < 14) {
        salut = 'Bonjour';
      } else {
        salut = 'Bonsoir';
      }

      if (mounted) setState(() => _greeting = '$salut, $name !');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Navbar ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'A',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'MathIQ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => context.go('/profile'),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF94A3B8),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 36),

              // ── Salutation ──
              if (_greeting.isNotEmpty)
                Text(
                      _greeting,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideX(begin: -0.2, end: 0),

              const SizedBox(height: 4),

              const Text(
                    'Testez vos connaissances et progressez',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  )
                  .animate()
                  .fadeIn(delay: 150.ms, duration: 400.ms)
                  .slideX(begin: -0.2, end: 0),

              const SizedBox(height: 32),

              // ── Stats ──
              const Text(
                'VOS STATISTIQUES',
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

              const SizedBox(height: 12),

              Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          '${_stats['tests']}',
                          'Tests passés',
                          const Color(0xFF6366F1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          _stats['tests'] > 0
                              ? '${_stats['score_moyen']}%'
                              : '—',
                          'Score moyen',
                          const Color(0xFFD4A953),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          '${(_stats['domaines'] as List).length}',
                          'Domaines',
                          const Color(0xFF34D399),
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 36),

              // ── Domaines ──
              const Text(
                'MODULES DISPONIBLES',
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

              const SizedBox(height: 16),

              _buildDomainCard(
                    context,
                    icon: '∑',
                    label: 'Mathématiques',
                    desc: 'Algèbre, arithmétique, géométrie',
                    color: const Color(0xFFD4A953),
                    questionCount: 30,
                    onTap: () => context.go(
                      '/domain',
                      extra: {
                        'domaine': 'mathematiques',
                        'label': 'Mathématiques',
                        'color': const Color(0xFFD4A953),
                      },
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 450.ms, duration: 400.ms)
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 14),

              _buildDomainCard(
                    context,
                    icon: '⚖',
                    label: 'Statistiques - Probabilités',
                    desc: 'Stats inferentielles, descriptives, Probabilités',
                    color: const Color(0xFF34D399),
                    questionCount: 100,
                    onTap: () => context.go(
                      '/domain',
                      extra: {
                        'domaine': 'statistiques',
                        'label': 'Statistiques - Probabilités',
                        'color': const Color(0xFF34D399),
                      },
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 550.ms, duration: 400.ms)
                  .slideY(begin: 0.3, end: 0),

              const SizedBox(height: 36),

              // ── Classement ──
              GestureDetector(
                    onTap: () => context.go('/leaderboard'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1923),
                        border: Border.all(color: const Color(0xFF1E293B)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.leaderboard,
                            color: const Color(0xFFD4A953),
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Classement',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Voir votre position',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Spacer(),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Color(0xFF475569),
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 650.ms, duration: 400.ms)
                  .slideY(begin: 0.3, end: 0),

              // ── Espace Professeur ──
              if (_role == 'teacher') ...[
                const SizedBox(height: 14),
                GestureDetector(
                      onTap: () => context.go('/teacher'),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1923),
                          border: Border.all(color: Color(0xFF475569)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            const Icon(
                              Icons.school_outlined,
                              color: Color(0xFF6366F1),
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Espace Professeur',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Gérer les QCM',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Color(0xFF475569),
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildDomainCard(
    BuildContext context, {
    required String icon,
    required String label,
    required String desc,
    required Color color,
    required int questionCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1923),
          border: Border.all(color: color.withOpacity(0.25)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                border: Border.all(color: color.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(icon, style: TextStyle(color: color, fontSize: 22)),
              ),
            ),

            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$questionCount questions',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withOpacity(0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

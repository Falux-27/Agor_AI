import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class QuizScreen extends StatefulWidget {
  final String domaine;
  final String? sousdomaine;

  const QuizScreen({
    super.key,
    this.domaine = 'mathematiques',
    this.sousdomaine,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _questions = [];
  bool _loading = true;
  List<Map<String, dynamic>> _erreurs = [];

  int _currentIndex = 0;
  String? _selected;
  bool _confirmed = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final data = await _api.getQuestions(
        widget.domaine,
        sousdomaine: widget.sousdomaine,
      );
      setState(() {
        _questions = data
            .map<Map<String, dynamic>>(
              (q) => {
                'sous_domaine': q['sous_domaine'],
                'question': q['question'],
                'options': q['options'],
                'reponse_correcte': q['reponse_correcte'],
                'explication': q['explication'],
              },
            )
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Map<String, dynamic> get _currentQuestion => _questions[_currentIndex];

  void _confirm() {
    if (_selected == null) return;
    setState(() {
      _confirmed = true;
      if (_selected == _currentQuestion['reponse_correcte']) {
        _score++;
      } else {
        _erreurs.add({
          'question': _currentQuestion['question'],
          'sous_domaine': _currentQuestion['sous_domaine'],
          'reponse_etudiant': _selected,
          'bonne_reponse': _currentQuestion['reponse_correcte'],
          'explication': _currentQuestion['explication'],
        });
      }
    });
  }

  void _next() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selected = null;
        _confirmed = false;
      });
    } else {
      // Sauvegarder le résultat en base
      await _api.saveResult(widget.domaine, _score, _questions.length);
      await _api.logQuizCompleted(widget.domaine, _score, _questions.length);

      if (mounted) {
        context.go(
          '/results',
          extra: {
            'score': _score,
            'total': _questions.length,
            'domaine': widget.domaine,
            'erreurs': _erreurs,
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0F14),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFD4A953)),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D0F14),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Aucune question disponible.',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text(
                  '← Retour',
                  style: TextStyle(color: Color(0xFFD4A953)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final q = _currentQuestion;
    final options = List<String>.from(q['options']);
    final pct = _currentIndex / _questions.length;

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
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: const Color(0xFF1E293B),
                        valueColor: const AlwaysStoppedAnimation(
                          Color(0xFFD4A953),
                        ),
                        minHeight: 4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_currentIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Badge sous-domaine ──
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A953).withOpacity(0.1),
                  border: Border.all(
                    color: const Color(0xFFD4A953).withOpacity(0.3),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  q['sous_domaine'].toString().toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFD4A953),
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2, end: 0),

              const SizedBox(height: 20),

              // ── Question ──
              Text(
                    q['question'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 32),

              // ── Options ──
              Expanded(
                child: ListView.separated(
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final opt = options[i];
                    final isCorrect = opt == q['reponse_correcte'];
                    final isSelected = opt == _selected;

                    Color borderColor = const Color(0xFF1E293B);
                    Color bgColor = const Color(0xFF0F1923);
                    Color textColor = const Color(0xFFC4BFD8);

                    if (!_confirmed && isSelected) {
                      borderColor = const Color(0xFFD4A953);
                      bgColor = const Color(0xFFD4A953).withOpacity(0.1);
                      textColor = Colors.white;
                    }
                    if (_confirmed) {
                      if (isCorrect) {
                        borderColor = const Color(0xFF34D399);
                        bgColor = const Color(0xFF34D399).withOpacity(0.08);
                        textColor = const Color(0xFF6EE7B7);
                      } else if (isSelected) {
                        borderColor = const Color(0xFFEF4444);
                        bgColor = const Color(0xFFEF4444).withOpacity(0.08);
                        textColor = const Color(0xFFFCA5A5);
                      }
                    }

                    return GestureDetector(
                          onTap: () {
                            if (!_confirmed) {
                              setState(() => _selected = opt);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: bgColor,
                              border: Border.all(color: borderColor),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _confirmed && isCorrect
                                          ? '✓'
                                          : _confirmed && isSelected
                                          ? '✗'
                                          : String.fromCharCode(65 + i),
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    opt,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .animate(key: ValueKey('$_currentIndex-$i'))
                        .fadeIn(delay: (100 * i).ms, duration: 300.ms)
                        .slideX(begin: 0.3, end: 0);
                  },
                ),
              ),

              // ── Explication ──
              if (_confirmed)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _selected == q['reponse_correcte']
                        ? const Color(0xFF34D399).withOpacity(0.06)
                        : const Color(0xFFEF4444).withOpacity(0.06),
                    border: Border.all(
                      color: _selected == q['reponse_correcte']
                          ? const Color(0xFF34D399).withOpacity(0.25)
                          : const Color(0xFFEF4444).withOpacity(0.25),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _selected == q['reponse_correcte']
                            ? Icons.gps_fixed
                            : Icons.lightbulb_outline,
                        color: _selected == q['reponse_correcte']
                            ? const Color(0xFF34D399)
                            : const Color(0xFFD4A953),
                        size: 20,
                      ),

                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selected == q['reponse_correcte']
                                  ? 'BONNE RÉPONSE !'
                                  : 'PAS TOUT À FAIT...',
                              style: TextStyle(
                                color: _selected == q['reponse_correcte']
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFFF87171),
                                fontSize: 11,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              q['explication'],
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 14,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Bouton ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _confirmed ? _next : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selected != null
                        ? const Color(0xFFD4A953)
                        : const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _confirmed
                        ? (_currentIndex + 1 < _questions.length
                              ? 'QUESTION SUIVANTE →'
                              : 'VOIR LES RÉSULTATS →')
                        : 'VALIDER MA RÉPONSE',
                    style: TextStyle(
                      color: _selected != null
                          ? const Color(0xFF0D0F14)
                          : const Color(0xFF475569),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

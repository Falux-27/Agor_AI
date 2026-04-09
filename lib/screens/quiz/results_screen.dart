import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/api_service.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:confetti/confetti.dart';
import '../../app/widgets.dart';

class ResultsScreen extends StatefulWidget {
  final int score;
  final int total;
  final String domaine;
  final List<Map<String, dynamic>> erreurs;

  const ResultsScreen({
    super.key,
    required this.score,
    required this.total,
    required this.domaine,
    required this.erreurs,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final _api = ApiService();
  String _analyseText = '';
  bool _isTyping = false;
  bool _hasError = false;
  late ConfettiController _confettiLeft;
  late ConfettiController _confettiRight;

  @override
  void initState() {
    super.initState();
    if (widget.erreurs.isNotEmpty) {
      _api.logAIAnalysis(widget.domaine);
      _fetchAndType();
    }
    _confettiLeft = ConfettiController(duration: const Duration(seconds: 2));
    _confettiRight = ConfettiController(duration: const Duration(seconds: 1));
    if (widget.score == widget.total) {
      _confettiLeft.play();
      _confettiRight.play();
    }
  }

  @override
  void dispose() {
    _confettiLeft.dispose();
    _confettiRight.dispose();
    super.dispose();
  }

  Future<void> _fetchAndType() async {
    try {
      final fullText = await _api.analyzeResults(
        domaine: widget.domaine,
        erreurs: widget.erreurs,
      );
      await _startTypingEffect(fullText);
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  Future<void> _startTypingEffect(String fullText) async {
    if (mounted) setState(() => _isTyping = true);
    for (int i = 0; i < fullText.length; i++) {
      if (!mounted) break;
      await Future.delayed(const Duration(milliseconds: 12));
      setState(() => _analyseText += fullText[i]);
    }
    if (mounted) setState(() => _isTyping = false);
  }

  @override
  Widget build(BuildContext context) {
    final pct = (widget.score / widget.total * 100).round();
    final isGood = pct >= 70;
    final scoreColor = pct >= 80
        ? const Color(0xFF34D399)
        : pct >= 50
        ? const Color(0xFFD4A953)
        : const Color(0xFFEF4444);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFF0D0F14),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // ── Score cercle ──
                  Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                              value: widget.score / widget.total,
                              strokeWidth: 10,
                              backgroundColor: const Color(0xFF1E293B),
                              valueColor: AlwaysStoppedAnimation(scoreColor),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${widget.score}',
                                style: TextStyle(
                                  color: scoreColor,
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '/ ${widget.total}',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                      .animate()
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 400.ms),

                  const SizedBox(height: 32),

                  // ── Message ──
                  Text(
                        isGood
                            ? 'Excellent travail !'
                            : 'Continuez à pratiquer !',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 12),

                  Text(
                    isGood
                        ? 'Vous maîtrisez bien ces concepts.'
                        : 'Revoyez les explications pour progresser.',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  // ── Badge pourcentage ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scoreColor.withOpacity(0.1),
                      border: Border.all(color: scoreColor.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$pct% DE RÉUSSITE',
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 13,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ).animate().fadeIn(delay: 450.ms, duration: 300.ms),

                  const SizedBox(height: 32),

                  // ── Analyse IA ──
                  if (widget.erreurs.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.06),
                        border: Border.all(
                          color: const Color(0xFF6366F1).withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header avec curseur clignotant pendant la frappe
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                color: Color(0xFF6366F1),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'ANALYSE IA',
                                style: TextStyle(
                                  color: Color(0xFF6366F1),
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              if (_isTyping)
                                const SizedBox(
                                  width: 8,
                                  height: 8,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF6366F1),
                                    strokeWidth: 1.5,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // États : chargement / erreur / texte
                          if (_hasError)
                            const Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: Color(0xFFEF4444),
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Analyse indisponible.',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            )
                          else if (_analyseText.isEmpty)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF6366F1),
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Analyse en cours...',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            )
                          else
                            MarkdownBody(
                              data: _isTyping
                                  ? '$_analyseText▌' // curseur clignotant
                                  : _analyseText,
                              styleSheet: MarkdownStyleSheet(
                                p: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 14,
                                  height: 1.6,
                                ),
                                strong: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                                h1: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                                h2: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 500.ms, duration: 400.ms),

                  const SizedBox(height: 32),

                  // ── Boutons ──
                  Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.go('/home'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFF1E293B),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                '← ACCUEIL',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 13,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () => context.go('/home'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                backgroundColor: const Color(0xFFD4A953),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'RECOMMENCER',
                                    style: TextStyle(
                                      color: Color(0xFF0D0F14),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.replay,
                                    color: Color(0xFF0D0F14),
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 400.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 24),
                  const PoweredByAgorai(),
                ],
              ),
            ),
          ),
        ),

        // ── Confettis ──
        Align(
          alignment: Alignment.topLeft,
          child: ConfettiWidget(
            confettiController: _confettiLeft,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 10,
            gravity: 0.3,
            minimumSize: const Size(3, 3),
            maximumSize: const Size(10, 10),
            colors: const [
              Color.fromARGB(255, 82, 83, 108),
              Color(0xFFD4A953),
              Color(0xFF34D399),
              Colors.white,
            ],
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: ConfettiWidget(
            confettiController: _confettiRight,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 1.0,
            numberOfParticles: 30,
            gravity: 0.3,
            minimumSize: const Size(3, 3),
            maximumSize: const Size(10, 10),
            colors: const [
              Color(0xFF6366F1),
              Color(0xFFD4A953),
              Color(0xFF34D399),
              Colors.white,
            ],
          ),
        ),
      ],
    );
  }
}

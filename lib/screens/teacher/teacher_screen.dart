import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';
import '../../app/widgets.dart';

class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key});
  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  final _api = ApiService();
  final _questionCtrl = TextEditingController();
  final _optionACtrl = TextEditingController();
  final _optionBCtrl = TextEditingController();
  final _optionCCtrl = TextEditingController();
  final _optionDCtrl = TextEditingController();
  final _explicationCtrl = TextEditingController();

  String _domaine = 'mathematiques';
  String _sousdomaine = 'Algèbre';
  String _reponse = 'A';
  bool _isLoading = false;
  bool _showForm = false;
  bool _showMesQCM = false;
  int? _editingId;
  String? _successMsg;
  List<dynamic> _mesQuestions = [];

  final Map<String, List<String>> _sousdomaines = {
    'mathematiques': ['Algèbre', 'Arithmétique', 'Géométrie', 'Fonctions'],
    'statistiques': ['Statistiques inferentielles', 'Probabilités'],
  };
  int _domainesActifs = 0;

  @override
  void initState() {
    super.initState();
    _loadMesQuestions();
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _optionACtrl.dispose();
    _optionBCtrl.dispose();
    _optionCCtrl.dispose();
    _optionDCtrl.dispose();
    _explicationCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMesQuestions() async {
    try {
      final data = await _api.getTeacherQuestions();
      final count = await _api.getTeacherDomainesCount();
      if (mounted)
        setState(() {
          _mesQuestions = data;
          _domainesActifs = count;
        });
    } catch (_) {}
  }

  void _prefillForm(Map<String, dynamic> q) {
    _questionCtrl.text = q['question'];
    _optionACtrl.text = q['options'][0];
    _optionBCtrl.text = q['options'][1];
    _optionCCtrl.text = q['options'][2];
    _optionDCtrl.text = q['options'][3];
    _explicationCtrl.text = q['explication'];
    _editingId = q['id'];
    final opts = List<String>.from(q['options']);
    final idx = opts.indexOf(q['reponse_correcte']);
    _reponse = ['A', 'B', 'C', 'D'][idx.clamp(0, 3)];
    setState(() {
      _showMesQCM = false;
      _showForm = true;
    });
  }

  Future<void> _deleteQuestion(int id) async {
    await _api.deleteQuestion(id);
    await _loadMesQuestions();
    setState(() => _successMsg = 'Question supprimée.');
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _successMsg = null);
    });
  }

  String get _reponseCorrecte {
    switch (_reponse) {
      case 'A':
        return _optionACtrl.text;
      case 'B':
        return _optionBCtrl.text;
      case 'C':
        return _optionCCtrl.text;
      case 'D':
        return _optionDCtrl.text;
      default:
        return _optionACtrl.text;
    }
  }

  void _submit() async {
    if (_questionCtrl.text.isEmpty ||
        _optionACtrl.text.isEmpty ||
        _optionBCtrl.text.isEmpty ||
        _optionCCtrl.text.isEmpty ||
        _optionDCtrl.text.isEmpty ||
        _explicationCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remplis tous les champs'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      if (_editingId != null) {
        await _api.updateQuestion(
          id: _editingId!,
          question: _questionCtrl.text,
          optionA: _optionACtrl.text,
          optionB: _optionBCtrl.text,
          optionC: _optionCCtrl.text,
          optionD: _optionDCtrl.text,
          reponseCorrecte: _reponseCorrecte,
          explication: _explicationCtrl.text,
        );
      } else {
        await _api.addQuestion(
          domaine: _domaine,
          sousdomaine: _sousdomaine,
          question: _questionCtrl.text,
          optionA: _optionACtrl.text,
          optionB: _optionBCtrl.text,
          optionC: _optionCCtrl.text,
          optionD: _optionDCtrl.text,
          reponseCorrecte: _reponseCorrecte,
          explication: _explicationCtrl.text,
        );
      }
      _questionCtrl.clear();
      _optionACtrl.clear();
      _optionBCtrl.clear();
      _optionCCtrl.clear();
      _optionDCtrl.clear();
      _explicationCtrl.clear();
      final msg = _editingId != null
          ? 'Question modifiée.'
          : 'Question ajoutée dans $_sousdomaine.';
      await _loadMesQuestions();
      setState(() {
        _isLoading = false;
        _showForm = false;
        _editingId = null;
        _successMsg = msg;
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _successMsg = null);
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l\'opération'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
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
              // Header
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
                    'Espace Professeur',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.12),
                      border: Border.all(
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PROF',
                      style: TextStyle(
                        color: Color(0xFF6366F1),
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 32),

              // Message succès
              if (_successMsg != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34D399).withOpacity(0.1),
                    border: Border.all(
                      color: const Color(0xFF34D399).withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Color(0xFF34D399),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _successMsg!,
                        style: const TextStyle(
                          color: Color(0xFF34D399),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),

              // Stats
              Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _showMesQCM = !_showMesQCM),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withOpacity(0.08),
                              border: Border.all(
                                color: const Color(
                                  0xFF6366F1,
                                ).withOpacity(_showMesQCM ? 0.6 : 0.2),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_mesQuestions.length}',
                                  style: const TextStyle(
                                    color: Color(0xFF6366F1),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Text(
                                      'Mes QCM',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 11,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      _showMesQCM
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: const Color(0xFF6366F1),
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          '$_domainesActifs',
                          'Domaines\nactifs',
                          const Color(0xFFD4A953),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          '${_mesQuestions.length}',
                          'Questions\nen base',
                          const Color(0xFF34D399),
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 16),

              // Liste déroulante Mes QCM
              if (_showMesQCM)
                Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1923),
                        border: Border.all(
                          color: const Color(0xFF6366F1).withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _mesQuestions.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Color(0xFF64748B),
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Aucune question créée.',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _mesQuestions.length,
                              separatorBuilder: (_, __) => const Divider(
                                color: Color(0xFF1E293B),
                                height: 1,
                              ),
                              itemBuilder: (context, i) {
                                final q = _mesQuestions[i];
                                return ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  leading: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF6366F1,
                                      ).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.quiz_outlined,
                                      color: Color(0xFF6366F1),
                                      size: 16,
                                    ),
                                  ),
                                  title: Text(
                                    q['question'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    q['sous_domaine'],
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 11,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () => _prefillForm(
                                          Map<String, dynamic>.from(q),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFFD4A953,
                                            ).withOpacity(0.1),
                                            border: Border.all(
                                              color: const Color(
                                                0xFFD4A953,
                                              ).withOpacity(0.3),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            color: Color(0xFFD4A953),
                                            size: 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: const Color(
                                              0xFF0F1923,
                                            ),
                                            title: const Text(
                                              'Supprimer ?',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            content: Text(
                                              q['question'],
                                              style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 13,
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text(
                                                  'Annuler',
                                                  style: TextStyle(
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  _deleteQuestion(q['id']);
                                                },
                                                child: const Text(
                                                  'Supprimer',
                                                  style: TextStyle(
                                                    color: Color(0xFFEF4444),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFFEF4444,
                                            ).withOpacity(0.1),
                                            border: Border.all(
                                              color: const Color(
                                                0xFFEF4444,
                                              ).withOpacity(0.3),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: Color(0xFFEF4444),
                                            size: 15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: -0.1, end: 0),

              // Bouton ajouter
              if (!_showForm)
                SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() {
                          _showForm = true;
                          _editingId = null;
                        }),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: const Text(
                          'AJOUTER UNE QUESTION',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),

              // Formulaire
              if (_showForm) ...[
                const SizedBox(height: 8),
                Text(
                  _editingId != null
                      ? 'MODIFIER LA QUESTION'
                      : 'NOUVELLE QUESTION',
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 11,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),

                _buildLabel('DOMAINE'),
                const SizedBox(height: 8),
                _buildDropdown(
                  value: _domaine,
                  items: const {
                    'mathematiques': 'Mathématiques',
                    'statistiques': 'Statistiques & Probabilités',
                  },
                  onChanged: (v) => setState(() {
                    _domaine = v!;
                    _sousdomaine = _sousdomaines[v]!.first;
                  }),
                ),
                const SizedBox(height: 16),

                _buildLabel('SOUS-DOMAINE'),
                const SizedBox(height: 8),
                _buildDropdown(
                  value: _sousdomaine,
                  items: {for (var s in _sousdomaines[_domaine]!) s: s},
                  onChanged: (v) => setState(() => _sousdomaine = v!),
                ),
                const SizedBox(height: 16),

                _buildLabel('ÉNONCÉ DE LA QUESTION'),
                const SizedBox(height: 8),
                _buildTextField(
                  _questionCtrl,
                  'Ex : Quelle est la solution de 2x + 4 = 10 ?',
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                _buildLabel('OPTIONS DE RÉPONSE'),
                const SizedBox(height: 8),
                _buildOptionRow('A', _optionACtrl),
                const SizedBox(height: 10),
                _buildOptionRow('B', _optionBCtrl),
                const SizedBox(height: 10),
                _buildOptionRow('C', _optionCCtrl),
                const SizedBox(height: 10),
                _buildOptionRow('D', _optionDCtrl),
                const SizedBox(height: 16),

                _buildLabel('BONNE RÉPONSE'),
                const SizedBox(height: 8),
                Row(
                  children: ['A', 'B', 'C', 'D'].map((r) {
                    final selected = _reponse == r;
                    return GestureDetector(
                      onTap: () => setState(() => _reponse = r),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 10),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF34D399).withOpacity(0.15)
                              : const Color(0xFF0F1923),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF34D399)
                                : const Color(0xFF1E293B),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            r,
                            style: TextStyle(
                              color: selected
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF64748B),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                _buildLabel('EXPLICATION PÉDAGOGIQUE'),
                const SizedBox(height: 8),
                _buildTextField(
                  _explicationCtrl,
                  'Ex : On soustrait 4 des deux côtés puis on divise par 2.',
                  maxLines: 2,
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _showForm = false;
                          _editingId = null;
                        }),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFF1E293B)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF64748B),
                          size: 16,
                        ),
                        label: const Text(
                          'ANNULER',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 13,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _editingId != null
                                    ? Icons.save_outlined
                                    : Icons.publish_outlined,
                                color: Colors.white,
                                size: 16,
                              ),
                        label: Text(
                          _editingId != null ? 'MODIFIER' : 'PUBLIER',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              const PoweredByAgorai(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF64748B),
      fontSize: 11,
      letterSpacing: 1.5,
    ),
  );

  Widget _buildOptionRow(String letter, TextEditingController ctrl) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              letter,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),
        Expanded(child: _buildTextField(ctrl, 'Option $letter')),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF334155), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF0F1923),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1E293B)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1E293B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF6366F1)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required Map<String, String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1923),
        border: Border.all(color: const Color(0xFF1E293B)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF0F1923),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          items: items.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

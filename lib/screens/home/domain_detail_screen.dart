import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';
import '../../app/widgets.dart';

class DomainDetailScreen extends StatefulWidget {
  final String domaine;
  final String label;
  final Color color;

  const DomainDetailScreen({
    super.key,
    required this.domaine,
    required this.label,
    required this.color,
  });

  @override
  State<DomainDetailScreen> createState() => _DomainDetailScreenState();
}

class _DomainDetailScreenState extends State<DomainDetailScreen> {
  final _api = ApiService();
  List<String> _sousdomaines = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _api.getSousdomaines(widget.domaine);
    if (mounted)
      setState(() {
        _sousdomaines = data;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      body: SafeArea(
        child: Padding(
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
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              const Text(
                'SOUS-DOMAINES',
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),

              _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD4A953),
                      ),
                    )
                  : Expanded(
                      child: ListView.separated(
                        itemCount: _sousdomaines.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final sd = _sousdomaines[i];
                          return GestureDetector(
                            onTap: () => context.go(
                              '/quiz',
                              extra: {
                                'domaine': widget.domaine,
                                'sous_domaine': sd,
                              },
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F1923),
                                border: Border.all(
                                  color: widget.color.withOpacity(0.25),
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: widget.color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          color: widget.color,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      sd,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: widget.color.withOpacity(0.5),
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              const PoweredByAgorai(),
            ],
          ),
        ),
      ),
    );
  }
}

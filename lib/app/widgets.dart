import 'package:flutter/material.dart';

class PoweredByAgorai extends StatelessWidget {
  const PoweredByAgorai({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          'Powered by AgorAI',
          style: TextStyle(
            color: Color(0xFF334155),
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

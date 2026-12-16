import 'package:flutter/material.dart';

class CollarControlScreen extends StatelessWidget {
  const CollarControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Collar Hardware Control', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3E2723))),
        SizedBox(height: 12),
        Text('MicroPython firmware parameters, buzzer triggers, and power mode settings.', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
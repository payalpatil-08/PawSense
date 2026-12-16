import 'package:flutter/material.dart';

class HealthVitalsScreen extends StatelessWidget {
  const HealthVitalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Health & Detailed Vitals', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3E2723))),
        SizedBox(height: 12),
        Text('Detailed real-time data from ESP32 bio-sensors (ECG, Temp, SpO2).', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
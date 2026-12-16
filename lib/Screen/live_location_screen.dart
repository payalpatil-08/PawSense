import 'package:flutter/material.dart';

class LiveLocationScreen extends StatelessWidget {
  const LiveLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Live Location & Geofence', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3E2723))),
        SizedBox(height: 12),
        Text('GPS collar mapping and safe-zone boundaries alert history.', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import '../models/detection.dart';

class ResultCard extends StatelessWidget {
  final Detection detection;

  const ResultCard({super.key, required this.detection});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Text(_getIcon(), style: const TextStyle(fontSize: 32)),
        title: Text(
          _getMaterialName(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (detection.color.isNotEmpty) Text('Cor: ${detection.color}'),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: detection.confidence,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
            ),
            const SizedBox(height: 4),
            Text(
              'Confiança: ${(detection.confidence * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  String _getIcon() {
    if (detection.className.contains('metal')) return '🔩';
    if (detection.className.contains('papel')) return '📄';
    if (detection.className.contains('Vidro')) return '🍾';
    return '🥤';
  }

  String _getMaterialName() {
    if (detection.className.contains('metal')) return 'Metal';
    if (detection.className.contains('papel')) return 'Papel';
    if (detection.className.contains('Vidro')) return 'Vidro';
    return 'Plástico';
  }
}
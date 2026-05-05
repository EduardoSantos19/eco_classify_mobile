import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final Map<String, dynamic> weatherData;
  final String alertaReciclagem;

  const WeatherCard({
    super.key,
    required this.weatherData,
    required this.alertaReciclagem,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Card principal do clima
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    weatherData['cidade'] ?? 'Cidade',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${weatherData['temperatura']}°C',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${weatherData['condicao']}'.toUpperCase(),
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text('Umidade: ${weatherData['umidade']}%'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Alerta de reciclagem
          Card(
            color: alertaReciclagem.contains('✅') ? Colors.green[50] : Colors.red[50],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    alertaReciclagem.contains('✅') ? Icons.check_circle : Icons.warning_amber,
                    color: alertaReciclagem.contains('✅') ? Colors.green : Colors.red,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(alertaReciclagem, style: const TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Previsão próximas 4h
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Previsão (próximas 4h)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: (weatherData['previsao_proximas_4h'] as List?)?.length ?? 0,
              itemBuilder: (context, index) {
                final previsao = weatherData['previsao_proximas_4h'][index];
                return Card(
                  margin: const EdgeInsets.only(right: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(previsao['hora'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${previsao['temperatura']}°C', style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 4),
                        Text(previsao['condicao'], style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
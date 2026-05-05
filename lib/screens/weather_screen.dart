import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../widgets/weather_card.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String? _error;
  String _alertaReciclagem = '';

  Future<void> _consultarClima() async {
    final cidade = _cityController.text.trim();
    if (cidade.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _weatherService.consultarClima(cidade);
      setState(() {
        _weatherData = data;
        _alertaReciclagem = _weatherService.getAlertaReciclagem(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erro ao consultar clima: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌤️ Monitoramento Climático'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Campo de busca
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'Cidade',
                hintText: 'Ex: São Paulo',
                prefixIcon: const Icon(Icons.location_city),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _consultarClima,
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _consultarClima(),
            ),
            const SizedBox(height: 16),

            // Resultados
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 48, color: Colors.red),
                              const SizedBox(height: 8),
                              Text(_error!, style: const TextStyle(color: Colors.red)),
                            ],
                          ),
                        )
                      : _weatherData != null
                          ? WeatherCard(
                              weatherData: _weatherData!,
                              alertaReciclagem: _alertaReciclagem,
                            )
                          : const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cloud, size: 64, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text('Digite uma cidade para consultar'),
                                ],
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
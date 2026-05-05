import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Map<String, dynamic>> consultarClima(String cidade) async {
    try {
      // Buscar clima atual
      final urlAtual = Uri.parse(
        '$_baseUrl/weather?q=$cidade&appid=${ApiKeys.openWeatherMap}&units=metric&lang=pt'
      );
      final responseAtual = await http.get(urlAtual);

      if (responseAtual.statusCode == 200) {
        final dataAtual = json.decode(responseAtual.body);
        
        final double lat = dataAtual['coord']['lat'];
        final double lon = dataAtual['coord']['lon'];

        // Buscar previsão para próximas horas
        final urlPrevisao = Uri.parse(
          '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=${ApiKeys.openWeatherMap}&units=metric&lang=pt&cnt=8'
        );
        final responsePrevisao = await http.get(urlPrevisao);
        
        List<Map<String, String>> previsaoList = [];
        
        if (responsePrevisao.statusCode == 200) {
          final dataPrevisao = json.decode(responsePrevisao.body);
          
          for (var item in dataPrevisao['list']) {
            final dataHora = DateTime.parse(item['dt_txt']);
            final horaStr = '${dataHora.hour.toString().padLeft(2, '0')}:${dataHora.minute.toString().padLeft(2, '0')}';
            
            previsaoList.add({
              'hora': horaStr,
              'temperatura': item['main']['temp'].round().toString(),
              'condicao': item['weather'][0]['description'],
            });
          }
        }

        return {
          'cidade': dataAtual['name'],
          'temperatura': dataAtual['main']['temp'].round(),
          'umidade': dataAtual['main']['humidity'],
          'condicao': dataAtual['weather'][0]['description'],
          'previsao_proximas_4h': previsaoList,
        };
      } else if (responseAtual.statusCode == 404) {
        throw Exception('Cidade não encontrada. Verifique o nome.');
      } else {
        throw Exception('Erro na API: ${responseAtual.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro ao consultar clima: $e');
    }
  }

  String getAlertaReciclagem(Map<String, dynamic> weatherData) {
    final temperatura = weatherData['temperatura'] as int;
    final condicao = (weatherData['condicao'] as String).toLowerCase();

    if (condicao.contains('chuva') || condicao.contains('tempestade') || condicao.contains('trovoada')) {
      return '⚠️ Condições climáticas desfavoráveis para coleta de resíduos!';
    } else if (temperatura > 30) {
      return '🌡️ Temperatura elevada. Risco de decomposição acelerada de resíduos.';
    } else if (temperatura < 10) {
      return '🥶 Temperatura baixa. Materiais podem ficar quebradiços.';
    } else {
      return '✅ Condições favoráveis para descarte e coleta de resíduos.';
    }
  }
}
import 'dart:convert';
import 'dart:typed_data';
import '../models/detection.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:5000';

  Future<List<Detection>> detectImage(Uint8List imageBytes) async {
    try {
      final uri = Uri.parse('$baseUrl/detect');

      print('📤 Enviando ${imageBytes.length} bytes para a API...');

      final request = http.MultipartRequest('POST', uri);
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: 'photo.jpg',
      ));

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      print('📥 Status: ${streamedResponse.statusCode}');
      print('📥 Resposta da API: $responseBody');

      if (streamedResponse.statusCode == 200) {
        final data = json.decode(responseBody);
        if (data['detections'] != null && data['detections'] is List) {
          List<Detection> detections = [];
          for (var det in data['detections']) {
            detections.add(Detection.fromJson(det));
          }
          detections.sort((a, b) => b.confidence.compareTo(a.confidence));
          print('✅ Detectados: ${detections.length} objetos');
          return detections;
        }
        print('⚠️ Nenhuma detecção na resposta');
        return [];
      } else {
        throw Exception('Erro ${streamedResponse.statusCode}: $responseBody');
      }
    } catch (e) {
      print('❌ Erro: $e');
      throw Exception('Falha na comunicação com a API: $e');
    }
  }
}
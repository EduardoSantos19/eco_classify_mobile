import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../models/detection.dart';
import 'dart:io';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  
  File? _image;
  Uint8List? _imageBytes;
  List<Detection> _detections = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _captureImage() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
      if (photo != null) {
        setState(() { _isLoading = true; _error = null; });

        final bytes = await photo.readAsBytes();
        
        setState(() {
          if (kIsWeb) {
            _imageBytes = bytes;
            _image = null;
          } else {
            _image = File(photo.path);
            _imageBytes = null;
          }
        });

        final result = await _apiService.detectImage(bytes);
        
        setState(() {
          _detections = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() { _error = 'Erro ao capturar imagem: $e'; _isLoading = false; });
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (image != null) {
        setState(() { _isLoading = true; _error = null; });

        final bytes = await image.readAsBytes();
        
        setState(() {
          if (kIsWeb) {
            _imageBytes = bytes;
            _image = null;
          } else {
            _image = File(image.path);
            _imageBytes = null;
          }
        });

        final result = await _apiService.detectImage(bytes);
        
        setState(() {
          _detections = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() { _error = 'Erro ao selecionar imagem: $e'; _isLoading = false; });
    }
  }

  String _getIcon(String material) {
    switch (material) { case 'metal': return '🔩'; case 'papel': return '📄'; case 'vidro': return '🍾'; case 'plastico': return '🥤'; default: return '♻️'; }
  }

  String _getMaterialName(String className) {
    if (className.contains('metal')) return 'metal';
    if (className.contains('papel')) return 'papel';
    if (className.contains('Vidro')) return 'vidro';
    return 'plastico';
  }

  String _getDisposalTip(String material) {
    switch (material) {
      case 'metal': return 'Lixeira amarela - Metais';
      case 'papel': return 'Lixeira azul - Papéis secos';
      case 'vidro': return 'Lixeira verde - Vidros inteiros';
      case 'plastico': return 'Lixeira vermelha - Plásticos limpos';
      default: return 'Consulte um ecoponto';
    }
  }

  Color _getMaterialColor(String material) {
    switch (material) { case 'metal': return Color(0xFFFFD700); case 'papel': return Color(0xFF2196F3); case 'vidro': return Color(0xFF4CAF50); case 'plastico': return Color(0xFFFF5722); default: return Colors.grey; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EcoClassify'), actions: [IconButton(icon: const Icon(Icons.photo_library), onPressed: _pickFromGallery)]),
      body: Column(children: [
        Expanded(flex: 3, child: Container(width: double.infinity, color: Colors.grey[900], 
          child: _imageBytes != null 
            ? Image.memory(_imageBytes!, fit: BoxFit.contain) 
            : _image != null 
              ? Image.file(_image!, fit: BoxFit.contain)
              : const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, size: 80, color: Colors.white54), SizedBox(height: 16), Text('Tire uma foto do resíduo', style: TextStyle(color: Colors.white54, fontSize: 16))])))),
        Expanded(flex: 2, child: Container(width: double.infinity, padding: const EdgeInsets.all(16), color: Colors.grey[100], child: _buildResults()))
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: _isLoading ? null : _captureImage, backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white, icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.camera), label: Text(_isLoading ? 'Classificando...' : 'Tirar Foto')),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildResults() {
    if (_error != null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.error_outline, size: 48, color: Colors.red), const SizedBox(height: 8), Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red))]));
    if (_isLoading) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Color(0xFF2E7D32)), SizedBox(height: 16), Text('Analisando imagem...')]));
    if (_detections.isEmpty) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search, size: 48, color: Colors.grey), SizedBox(height: 8), Text('Nenhum resultado ainda', style: TextStyle(color: Colors.grey))]));
    final bestResult = _detections.first;
    final material = _getMaterialName(bestResult.className);
    return Column(children: [
      Card(elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
        Text(_getIcon(material), style: const TextStyle(fontSize: 64)), const SizedBox(height: 12),
        Text(material[0].toUpperCase() + material.substring(1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
        if (bestResult.color.isNotEmpty) Text('Cor: ${bestResult.color}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: bestResult.confidence, minHeight: 10, backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation<Color>(_getMaterialColor(material)))),
        const SizedBox(height: 8), Text('Confiança: ${(bestResult.confidence * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))
      ]))),
      const SizedBox(height: 12),
      Card(color: Colors.green[50], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [const Icon(Icons.info_outline, color: Color(0xFF2E7D32)), const SizedBox(width: 12), Expanded(child: Text(_getDisposalTip(material), style: const TextStyle(fontSize: 14)))]))),
      if (_detections.length > 1) Padding(padding: const EdgeInsets.only(top: 8), child: Text('+${_detections.length - 1} outro(s) objeto(s)', style: TextStyle(color: Colors.grey[600], fontSize: 12)))
    ]);
  }
}
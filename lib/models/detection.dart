class Detection {
  final String className;
  final int classId;
  final double confidence;
  final List<int> bbox;

  Detection({
    required this.className,
    required this.classId,
    required this.confidence,
    required this.bbox,
  });

  factory Detection.fromJson(Map<String, dynamic> json) {
    return Detection(
      className: json['class_name'] ?? 'Desconhecido',
      classId: json['class_id'] ?? -1,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      bbox: List<int>.from(json['bbox'] ?? []),
    );
  }

  String get color {
    if (className.contains('Verde')) return 'Verde';
    if (className.contains('Transparente')) return 'Transparente';
    if (className.contains('Colorido')) return 'Colorido';
    if (className.contains('PEAD')) return 'PEAD';
    return '';
  }
}
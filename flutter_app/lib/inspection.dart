class Inspection {
  const Inspection({
    required this.id,
    required this.station,
    required this.condition,
    required this.bottleCount,
    this.note,
  });

  final int id;
  final String station;
  final String condition;
  final int bottleCount;
  final String? note;

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as int,
      station: json['station'] as String,
      condition: json['condition'] as String,
      bottleCount: json['bottle_count'] as int,
      note: json['note'] as String?,
    );
  }

  String get conditionLabel => switch (condition) {
    'ready' => 'Siap dipakai',
    'check' => 'Perlu dicek',
    _ => condition,
  };
}

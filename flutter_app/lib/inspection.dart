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
    // TODO(A): Petakan atribut JSON sesuai kontrak API.
    throw UnimplementedError('Lengkapi Inspection.fromJson');
  }

  String get conditionLabel => switch (condition) {
    'ready' => 'Siap dipakai',
    'check' => 'Perlu dicek',
    _ => condition,
  };
}

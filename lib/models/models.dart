class Quantity {
  final int id;
  final String name;
  final String filename;

  Quantity({required this.id, required this.name, required this.filename});

  factory Quantity.fromMap(Map<String, dynamic> map) {
    return Quantity(
      id: map['id'],
      name: map['name'],
      filename: map['filename']
    );
  }
}

class Measure {
  final int id;
  final String name;
  final String shortName;
  final String toSI;
  final String fromSI;
  final int degree;

  Measure({
    required this.id,
    required this.name,
    required this.shortName,
    required this.toSI,
    required this.fromSI,
    required this.degree,
  });

  factory Measure.fromMap(Map<String, dynamic> map) {
    return Measure(
      id: map['id'],
      name: map['name'],
      shortName: map['short_name'],
      toSI: map['to_SI'],
      fromSI: map['from_SI'],
      degree: map['degree'] ?? 1,
    );
  }
}

class ConversionCategory {
  final int id;
  final String name;
  final String filename;

  ConversionCategory({
    required this.id,
    required this.name,
    required this.filename,
  });
}
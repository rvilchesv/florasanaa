// ─── MODELOS DE DATOS FLORASANA ──────────────────────────────────────────────

class Plant {
  final int? id;
  final String name;
  final String emoji;
  final String category;
  final String uses;
  final String preparation;
  final String symptoms; // CSV string almacenado en SQLite
  final String avoidWith; // CSV string
  final String precautions;
  final int isLocal; // SQLite no tiene bool, usamos 0/1
  final String locality;
  final String scientificName;
  final String region;
  final String dosage;

  const Plant({
    this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.uses,
    required this.preparation,
    required this.symptoms,
    this.avoidWith = '',
    this.precautions = '',
    this.isLocal = 0,
    this.locality = '',
    this.scientificName = '',
    this.region = '',
    this.dosage = '',
  });

  List<String> get symptomList =>
      symptoms.isEmpty ? [] : symptoms.split(',').map((s) => s.trim()).toList();

  List<String> get avoidList =>
      avoidWith.isEmpty ? [] : avoidWith.split(',').map((s) => s.trim()).toList();

  bool get isLocalBool => isLocal == 1;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'category': category,
    'uses': uses,
    'preparation': preparation,
    'symptoms': symptoms,
    'avoidWith': avoidWith,
    'precautions': precautions,
    'isLocal': isLocal,
    'locality': locality,
    'scientificName': scientificName,
    'region': region,
    'dosage': dosage,
  };

  factory Plant.fromMap(Map<String, dynamic> map) => Plant(
    id: map['id'],
    name: map['name'],
    emoji: map['emoji'],
    category: map['category'],
    uses: map['uses'],
    preparation: map['preparation'],
    symptoms: map['symptoms'],
    avoidWith: map['avoidWith'] ?? '',
    precautions: map['precautions'] ?? '',
    isLocal: map['isLocal'] ?? 0,
    locality: map['locality'] ?? '',
    scientificName: map['scientificName'] ?? '',
    region: map['region'] ?? '',
    dosage: map['dosage'] ?? '',
  );
}

class UserProfile {
  final int? id;
  final String name;
  final String chronicConditions; // CSV

  const UserProfile({
    this.id,
    required this.name,
    required this.chronicConditions,
  });

  List<String> get conditionList => chronicConditions.isEmpty
      ? []
      : chronicConditions.split(',').map((s) => s.trim()).toList();

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'chronicConditions': chronicConditions,
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
    id: map['id'],
    name: map['name'],
    chronicConditions: map['chronicConditions'] ?? '',
  );
}

class ChronicCondition {
  final int? id;
  final String name;
  final String description;

  const ChronicCondition({this.id, required this.name, this.description = ''});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
  };

  factory ChronicCondition.fromMap(Map<String, dynamic> map) => ChronicCondition(
    id: map['id'],
    name: map['name'],
    description: map['description'] ?? '',
  );
}

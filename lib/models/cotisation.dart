import 'package:uuid/uuid.dart';

class Cotisation {
  final String id;
  final String nom;
  final double objectif;
  final DateTime? dateLimite;
  final DateTime dateCreation;
  final String? description;

  Cotisation({
    String? id,
    required this.nom,
    required this.objectif,
    this.dateLimite,
    DateTime? dateCreation,
    this.description,
  })  : id = id ?? const Uuid().v4(),
        dateCreation = dateCreation ?? DateTime.now();

  // Conversion vers Map pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'objectif': objectif,
      'dateLimite': dateLimite?.millisecondsSinceEpoch,
      'dateCreation': dateCreation.millisecondsSinceEpoch,
      'description': description,
    };
  }

  // Création depuis Map (base de données)
  factory Cotisation.fromMap(Map<String, dynamic> map) {
    return Cotisation(
      id: map['id'],
      nom: map['nom'],
      objectif: map['objectif'].toDouble(),
      dateLimite: map['dateLimite'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateLimite'])
          : null,
      dateCreation: DateTime.fromMillisecondsSinceEpoch(map['dateCreation']),
      description: map['description'],
    );
  }

  // Copie avec modifications
  Cotisation copyWith({
    String? id,
    String? nom,
    double? objectif,
    DateTime? dateLimite,
    DateTime? dateCreation,
    String? description,
  }) {
    return Cotisation(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      objectif: objectif ?? this.objectif,
      dateLimite: dateLimite ?? this.dateLimite,
      dateCreation: dateCreation ?? this.dateCreation,
      description: description ?? this.description,
    );
  }

  @override
  String toString() {
    return 'Cotisation{id: $id, nom: $nom, objectif: $objectif, dateLimite: $dateLimite, dateCreation: $dateCreation, description: $description}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cotisation &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
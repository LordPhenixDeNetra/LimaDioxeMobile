import 'package:uuid/uuid.dart';

class Participant {
  final String id;
  final String cotisationId;
  final String nom;
  final String? telephone;
  final String? email;
  final DateTime dateAjout;

  Participant({
    String? id,
    required this.cotisationId,
    required this.nom,
    this.telephone,
    this.email,
    DateTime? dateAjout,
  })  : id = id ?? const Uuid().v4(),
        dateAjout = dateAjout ?? DateTime.now();

  // Conversion vers Map pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cotisationId': cotisationId,
      'nom': nom,
      'telephone': telephone,
      'email': email,
      'dateAjout': dateAjout.millisecondsSinceEpoch,
    };
  }

  // Création depuis Map (base de données)
  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'],
      cotisationId: map['cotisationId'],
      nom: map['nom'],
      telephone: map['telephone'],
      email: map['email'],
      dateAjout: DateTime.fromMillisecondsSinceEpoch(map['dateAjout']),
    );
  }

  // Copie avec modifications
  Participant copyWith({
    String? id,
    String? cotisationId,
    String? nom,
    String? telephone,
    String? email,
    DateTime? dateAjout,
  }) {
    return Participant(
      id: id ?? this.id,
      cotisationId: cotisationId ?? this.cotisationId,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      email: email ?? this.email,
      dateAjout: dateAjout ?? this.dateAjout,
    );
  }

  @override
  String toString() {
    return 'Participant{id: $id, cotisationId: $cotisationId, nom: $nom, telephone: $telephone, email: $email, dateAjout: $dateAjout}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Participant &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
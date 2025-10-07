import 'package:uuid/uuid.dart';

enum MoyenPaiement {
  wave,
  orangeMoney,
  especes,
  virement,
  cheque,
  autre,
}

extension MoyenPaiementExtension on MoyenPaiement {
  String get displayName {
    switch (this) {
      case MoyenPaiement.wave:
        return 'Wave';
      case MoyenPaiement.orangeMoney:
        return 'Orange Money';
      case MoyenPaiement.especes:
        return 'Espèces';
      case MoyenPaiement.virement:
        return 'Virement';
      case MoyenPaiement.cheque:
        return 'Chèque';
      case MoyenPaiement.autre:
        return 'Autre';
    }
  }

  String get value {
    return toString().split('.').last;
  }

  static MoyenPaiement fromString(String value) {
    return MoyenPaiement.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MoyenPaiement.autre,
    );
  }
}

class Versement {
  final String id;
  final String participantId;
  final double montant;
  final DateTime dateVersement;
  final MoyenPaiement moyenPaiement;
  final String? commentaire;

  Versement({
    String? id,
    required this.participantId,
    required this.montant,
    DateTime? dateVersement,
    required this.moyenPaiement,
    this.commentaire,
  })  : id = id ?? const Uuid().v4(),
        dateVersement = dateVersement ?? DateTime.now();

  // Conversion vers Map pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participantId': participantId,
      'montant': montant,
      'dateVersement': dateVersement.millisecondsSinceEpoch,
      'moyenPaiement': moyenPaiement.value,
      'commentaire': commentaire,
    };
  }

  // Création depuis Map (base de données)
  factory Versement.fromMap(Map<String, dynamic> map) {
    return Versement(
      id: map['id'],
      participantId: map['participantId'],
      montant: map['montant'].toDouble(),
      dateVersement: DateTime.fromMillisecondsSinceEpoch(map['dateVersement']),
      moyenPaiement: MoyenPaiementExtension.fromString(map['moyenPaiement']),
      commentaire: map['commentaire'],
    );
  }

  // Copie avec modifications
  Versement copyWith({
    String? id,
    String? participantId,
    double? montant,
    DateTime? dateVersement,
    MoyenPaiement? moyenPaiement,
    String? commentaire,
  }) {
    return Versement(
      id: id ?? this.id,
      participantId: participantId ?? this.participantId,
      montant: montant ?? this.montant,
      dateVersement: dateVersement ?? this.dateVersement,
      moyenPaiement: moyenPaiement ?? this.moyenPaiement,
      commentaire: commentaire ?? this.commentaire,
    );
  }

  @override
  String toString() {
    return 'Versement{id: $id, participantId: $participantId, montant: $montant, dateVersement: $dateVersement, moyenPaiement: $moyenPaiement, commentaire: $commentaire}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Versement &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
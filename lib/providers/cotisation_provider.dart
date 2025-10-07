import 'package:flutter/foundation.dart';
import '../models/cotisation.dart';
import '../models/participant.dart';
import '../models/versement.dart';
import '../services/database_service.dart';

class CotisationProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Cotisation> _cotisations = [];
  List<Participant> _participants = [];
  List<Versement> _versements = [];
  
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<Cotisation> get cotisations => _cotisations;
  List<Participant> get participants => _participants;
  List<Versement> get versements => _versements;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Initialize the provider
  Future<void> initialize() async {
    await _databaseService.database; // This will initialize the database
    await loadCotisations();
  }
  
  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  // Set error state
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  
  // Load all cotisations
  Future<void> loadCotisations() async {
    try {
      _setLoading(true);
      _setError(null);
      _cotisations = await _databaseService.getAllCotisations();
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors du chargement des cotisations: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Create a new cotisation
  Future<bool> createCotisation(Cotisation cotisation) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final id = await _databaseService.insertCotisation(cotisation);
      final newCotisation = cotisation.copyWith(id: id);
      
      _cotisations.add(newCotisation);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de la création de la cotisation: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Update a cotisation
  Future<bool> updateCotisation(Cotisation cotisation) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.updateCotisation(cotisation);
      
      final index = _cotisations.indexWhere((c) => c.id == cotisation.id);
      if (index != -1) {
        _cotisations[index] = cotisation;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Erreur lors de la mise à jour de la cotisation: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Delete a cotisation
  Future<bool> deleteCotisation(String id) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.deleteCotisation(id);
      
      _cotisations.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de la suppression de la cotisation: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Load participants for a specific cotisation
  Future<void> loadParticipants(String cotisationId) async {
    try {
      _setLoading(true);
      _setError(null);
      _participants = await _databaseService.getParticipantsByCotisation(cotisationId);
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors du chargement des participants: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Add a participant to a cotisation
  Future<bool> addParticipant(Participant participant) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final id = await _databaseService.insertParticipant(participant);
      final newParticipant = participant.copyWith(id: id);
      
      _participants.add(newParticipant);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de l\'ajout du participant: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Update a participant
  Future<bool> updateParticipant(Participant participant) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.updateParticipant(participant);
      
      final index = _participants.indexWhere((p) => p.id == participant.id);
      if (index != -1) {
        _participants[index] = participant;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Erreur lors de la mise à jour du participant: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Delete a participant
  Future<bool> deleteParticipant(String id) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.deleteParticipant(id);
      
      _participants.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de la suppression du participant: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Load versements for a specific participant
  Future<void> loadVersements(String participantId) async {
    try {
      _setLoading(true);
      _setError(null);
      _versements = await _databaseService.getVersementsByParticipant(participantId);
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors du chargement des versements: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Add a versement
  Future<bool> addVersement(Versement versement) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final id = await _databaseService.insertVersement(versement);
      final newVersement = versement.copyWith(id: id);
      
      _versements.add(newVersement);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de l\'ajout du versement: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Update a versement
  Future<bool> updateVersement(Versement versement) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.updateVersement(versement);
      
      final index = _versements.indexWhere((v) => v.id == versement.id);
      if (index != -1) {
        _versements[index] = versement;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Erreur lors de la mise à jour du versement: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Delete a versement
  Future<bool> deleteVersement(String id) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _databaseService.deleteVersement(id);
      
      _versements.removeWhere((v) => v.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Erreur lors de la suppression du versement: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Get comprehensive statistics for a cotisation
  Future<Map<String, dynamic>> getCotisationStats(String cotisationId) async {
    try {
      final stats = await _databaseService.getCotisationStats(cotisationId);
      
      // Get detailed participant statistics
      final participantStats = await _databaseService.getVersementsParParticipant(cotisationId);
      
      // Calculate additional statistics
      final totalVersements = stats['totalVersements'] as double;
      final objectif = stats['objectif'] as double;
      final participantsCount = stats['participantsCount'] as int;
      
      // Calculate average contribution
      final moyenneContribution = participantsCount > 0 ? totalVersements / participantsCount : 0.0;
      
      // Calculate remaining amount
      final montantRestant = objectif - totalVersements;
      
      // Calculate days remaining (if date limite exists)
      final cotisation = await _databaseService.getCotisationById(cotisationId);
      int? joursRestants;
      if (cotisation?.dateLimite != null) {
        final now = DateTime.now();
        final dateLimite = cotisation!.dateLimite!;
        joursRestants = dateLimite.difference(now).inDays;
      }
      
      // Get recent versements for trend analysis
      final recentVersements = await _databaseService.getVersementsByCotisation(cotisationId);
      final versementsThisWeek = recentVersements.where((v) {
        final weekAgo = DateTime.now().subtract(const Duration(days: 7));
        return v.dateVersement.isAfter(weekAgo);
      }).toList();
      
      final totalThisWeek = versementsThisWeek.fold<double>(0.0, (sum, v) => sum + v.montant);
      
      return {
        ...stats,
        'participantStats': participantStats,
        'moyenneContribution': moyenneContribution,
        'montantRestant': montantRestant,
        'joursRestants': joursRestants,
        'totalThisWeek': totalThisWeek,
        'versementsThisWeek': versementsThisWeek.length,
        'isCompleted': totalVersements >= objectif,
        'completionRate': objectif > 0 ? (totalVersements / objectif) : 0.0,
      };
    } catch (e) {
      _setError('Erreur lors du calcul des statistiques: $e');
      return {};
    }
  }

  // Get participant ranking by contribution
  Future<List<Map<String, dynamic>>> getParticipantRanking(String cotisationId) async {
    try {
      final participantStats = await _databaseService.getVersementsParParticipant(cotisationId);
      final totalCotisation = await _databaseService.getTotalVersementsByCotisation(cotisationId);
      
      final ranking = participantStats.entries.map((entry) {
        final pourcentage = totalCotisation > 0 ? (entry.value / totalCotisation * 100) : 0.0;
        return {
          'nom': entry.key,
          'montant': entry.value,
          'pourcentage': pourcentage,
        };
      }).toList();
      
      // Sort by contribution amount (descending)
      ranking.sort((a, b) => (b['montant'] as double).compareTo(a['montant'] as double));
      
      return ranking;
    } catch (e) {
      _setError('Erreur lors du calcul du classement: $e');
      return [];
    }
  }

  // Get monthly statistics for a cotisation
  Future<Map<String, double>> getMonthlyStats(String cotisationId) async {
    try {
      final versements = await _databaseService.getVersementsByCotisation(cotisationId);
      final Map<String, double> monthlyTotals = {};
      
      for (final versement in versements) {
        final monthKey = '${versement.dateVersement.year}-${versement.dateVersement.month.toString().padLeft(2, '0')}';
        monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0.0) + versement.montant;
      }
      
      return monthlyTotals;
    } catch (e) {
      _setError('Erreur lors du calcul des statistiques mensuelles: $e');
      return {};
    }
  }

  // Get payment method statistics
  Future<Map<String, dynamic>> getPaymentMethodStats(String cotisationId) async {
    try {
      final versements = await _databaseService.getVersementsByCotisation(cotisationId);
      final Map<String, double> methodTotals = {};
      final Map<String, int> methodCounts = {};
      
      for (final versement in versements) {
        final method = versement.moyenPaiement.displayName;
        methodTotals[method] = (methodTotals[method] ?? 0.0) + versement.montant;
        methodCounts[method] = (methodCounts[method] ?? 0) + 1;
      }
      
      return {
        'totals': methodTotals,
        'counts': methodCounts,
      };
    } catch (e) {
      _setError('Erreur lors du calcul des statistiques de paiement: $e');
      return {'totals': <String, double>{}, 'counts': <String, int>{}};
    }
  }
  
  // Get a specific cotisation by ID
  Cotisation? getCotisationById(int id) {
    try {
      return _cotisations.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
  
  // Get a specific participant by ID
  Participant? getParticipantById(int id) {
    try {
      return _participants.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
  
  // Clear error
  void clearError() {
    _setError(null);
  }
  
  @override
  void dispose() {
    _databaseService.close();
    super.dispose();
  }
}
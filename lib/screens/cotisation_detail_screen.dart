import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cotisation_provider.dart';
import '../models/cotisation.dart';
import '../models/participant.dart';
import '../models/versement.dart';
import '../constants/app_colors.dart';
import '../widgets/loading_widget.dart';
import '../widgets/statistics_widgets.dart';
import 'create_cotisation_screen.dart';
import 'participant_detail_screen.dart';
import 'add_versement_screen.dart';

class CotisationDetailScreen extends StatefulWidget {
  final Cotisation cotisation;

  const CotisationDetailScreen({
    super.key,
    required this.cotisation,
  });

  @override
  State<CotisationDetailScreen> createState() => _CotisationDetailScreenState();
}

class _CotisationDetailScreenState extends State<CotisationDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Participant> _participants = [];
  List<Versement> _versements = [];
  bool _isLoading = true;
  double _totalCollecte = 0.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final cotisationProvider = context.read<CotisationProvider>();
      await cotisationProvider.loadParticipants(widget.cotisation.id!);
      
      _participants = cotisationProvider.participants;
      _versements = [];
      _totalCollecte = 0.0;
      
      // Charger tous les versements pour tous les participants
      for (final participant in _participants) {
        await cotisationProvider.loadVersements(participant.id!);
        final participantVersements = cotisationProvider.versements;
        _versements.addAll(participantVersements);
        
        // Calculer le total collecté
        for (final versement in participantVersements) {
          _totalCollecte += versement.montant;
        }
      }
      
      _versements.sort((a, b) => b.dateVersement.compareTo(a.dateVersement));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading ? const LoadingWidget() : _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(widget.cotisation.nom),
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        IconButton(
          onPressed: () => _editCotisation(),
          icon: const Icon(Icons.edit),
          tooltip: 'Modifier',
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'delete':
                _deleteCotisation();
                break;
              case 'stats':
                _showStats();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'stats',
              child: ListTile(
                leading: Icon(Icons.analytics),
                title: Text('Statistiques'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
      bottom: TabBar(
        controller: _tabController,
        tabs: [
          Tab(
            icon: const Icon(Icons.people),
            text: 'Participants (${_participants.length})',
          ),
          Tab(
            icon: const Icon(Icons.payment),
            text: 'Versements (${_versements.length})',
          ),
          const Tab(
            icon: Icon(Icons.analytics),
            text: 'Statistiques',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildSummaryCard(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildParticipantsTab(),
              _buildVersementsTab(),
              _buildStatisticsTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final progressPercentage = widget.cotisation.objectif > 0 
        ? (_totalCollecte / widget.cotisation.objectif * 100).clamp(0, 100)
        : 0.0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total collecté',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${NumberFormat('#,###').format(_totalCollecte)} FCFA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Objectif',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${NumberFormat('#,###').format(widget.cotisation.objectif)} FCFA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${progressPercentage.toStringAsFixed(1)}% atteint',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Reste: ${NumberFormat('#,###').format(widget.cotisation.objectif - _totalCollecte)} FCFA',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progressPercentage / 100,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 6,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsTab() {
    if (_participants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun participant',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoutez le premier participant pour commencer',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addParticipant,
              icon: const Icon(Icons.person_add),
              label: const Text('Ajouter un participant'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _participants.length,
        itemBuilder: (context, index) {
          final participant = _participants[index];
          return _buildParticipantCard(participant);
        },
      ),
    );
  }

  Widget _buildParticipantCard(Participant participant) {
    // Calculer le total versé par ce participant
    final participantVersements = _versements
        .where((v) => v.participantId == participant.id)
        .toList();
    final totalVerse = participantVersements
        .fold<double>(0.0, (sum, v) => sum + v.montant);
    
    final pourcentage = _totalCollecte > 0 
        ? (totalVerse / _totalCollecte * 100)
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            participant.nom.isNotEmpty ? participant.nom[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          participant.nom,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (participant.telephone?.isNotEmpty == true)
              Text(participant.telephone!),
            const SizedBox(height: 4),
            Text(
              '${NumberFormat('#,###').format(totalVerse)} FCFA (${pourcentage.toStringAsFixed(1)}%)',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text('${participantVersements.length} versement${participantVersements.length > 1 ? 's' : ''}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'details':
                _navigateToParticipantDetails(participant);
                break;
              case 'add_versement':
                _addVersement(participant);
                break;
              case 'edit':
                _editParticipant(participant);
                break;
              case 'delete':
                _deleteParticipant(participant);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'details',
              child: ListTile(
                leading: Icon(Icons.visibility),
                title: Text('Voir détails'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'add_versement',
              child: ListTile(
                leading: Icon(Icons.payment),
                title: Text('Ajouter versement'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Modifier'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
        onTap: () => _navigateToParticipantDetails(participant),
      ),
    );
  }

  Widget _buildVersementsTab() {
    if (_versements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.payment_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun versement',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les versements apparaîtront ici',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _versements.length,
        itemBuilder: (context, index) {
          final versement = _versements[index];
          final participant = _participants
              .firstWhere((p) => p.id == versement.participantId);
          return _buildVersementCard(versement, participant);
        },
      ),
    );
  }

  Widget _buildVersementCard(Versement versement, Participant participant) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          child: const Icon(Icons.payment, color: Colors.white),
        ),
        title: Text(
          '${NumberFormat('#,###').format(versement.montant)} FCFA',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Par ${participant.nom}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(DateFormat('dd/MM/yyyy à HH:mm').format(versement.dateVersement)),
            if (versement.moyenPaiement != null)
              Text('Via ${versement.moyenPaiement!.displayName}'),
            if (versement.commentaire?.isNotEmpty == true)
              Text(
                versement.commentaire!,
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _editVersement(versement);
                break;
              case 'delete':
                _deleteVersement(versement);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Modifier'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
         ),
        ),
      );
    }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () {
        if (_participants.isEmpty) {
          _addParticipant();
        } else {
          _showAddOptions();
        }
      },
      icon: const Icon(Icons.add),
      label: Text(_participants.isEmpty ? 'Ajouter participant' : 'Ajouter'),
    );
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add),
              title: const Text('Ajouter un participant'),
              onTap: () {
                Navigator.pop(context);
                _addParticipant();
              },
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Ajouter un versement'),
              onTap: () {
                Navigator.pop(context);
                _addVersement();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addParticipant() {
    _showParticipantDialog();
  }

  void _addVersement([Participant? participant]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddVersementScreen(
          cotisation: widget.cotisation,
          participants: _participants,
          selectedParticipant: participant,
        ),
      ),
    ).then((_) => _loadData());
  }

  void _showParticipantDialog([Participant? participant]) {
    final isEditing = participant != null;
    final nomController = TextEditingController(text: participant?.nom ?? '');
    final telephoneController = TextEditingController(text: participant?.telephone ?? '');
    final emailController = TextEditingController(text: participant?.email ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Modifier le participant' : 'Nouveau participant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(
                labelText: 'Nom *',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: telephoneController,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nomController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Le nom est obligatoire')),
                );
                return;
              }

              final newParticipant = Participant(
                id: participant?.id,
                cotisationId: widget.cotisation.id!,
                nom: nomController.text.trim(),
                telephone: telephoneController.text.trim().isEmpty 
                    ? null 
                    : telephoneController.text.trim(),
                email: emailController.text.trim().isEmpty 
                    ? null 
                    : emailController.text.trim(),
                dateAjout: participant?.dateAjout ?? DateTime.now(),
              );

              try {
                final cotisationProvider = context.read<CotisationProvider>();
                bool success;
                
                if (isEditing) {
                  success = await cotisationProvider.updateParticipant(newParticipant);
                } else {
                  success = await cotisationProvider.addParticipant(newParticipant);
                }

                if (success && mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing 
                            ? 'Participant modifié avec succès'
                            : 'Participant ajouté avec succès',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            child: Text(isEditing ? 'Modifier' : 'Ajouter'),
          ),
        ],
      ),
    );
  }

  void _editCotisation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateCotisationScreen(cotisation: widget.cotisation),
      ),
    ).then((_) => _loadData());
  }

  void _editParticipant(Participant participant) {
    _showParticipantDialog(participant);
  }

  void _editVersement(Versement versement) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddVersementScreen(
          cotisation: widget.cotisation,
          participants: _participants,
          versement: versement,
        ),
      ),
    ).then((_) => _loadData());
  }

  void _navigateToParticipantDetails(Participant participant) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ParticipantDetailScreen(
          participant: participant,
          cotisation: widget.cotisation,
        ),
      ),
    ).then((_) => _loadData());
  }

  void _deleteCotisation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la cotisation'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${widget.cotisation.nom}" ?\n\n'
          'Cette action supprimera également tous les participants et versements associés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final success = await context
                    .read<CotisationProvider>()
                    .deleteCotisation(widget.cotisation.id!);
                
                if (success && mounted) {
                  Navigator.pop(context); // Fermer le dialog
                  Navigator.pop(context); // Retourner à l'écran précédent
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cotisation supprimée')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _deleteParticipant(Participant participant) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le participant'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${participant.nom}" ?\n\n'
          'Cette action supprimera également tous ses versements.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final success = await context
                    .read<CotisationProvider>()
                    .deleteParticipant(participant.id!);
                
                if (success && mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Participant supprimé')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _deleteVersement(Versement versement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le versement'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer ce versement de ${NumberFormat('#,###').format(versement.montant)} FCFA ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final success = await context
                    .read<CotisationProvider>()
                    .deleteVersement(versement.id!);
                
                if (success && mounted) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Versement supprimé')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showStats() {
    // Naviguer vers l'onglet des statistiques
    _tabController.animateTo(2);
  }

  Widget _buildStatisticsTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: context.read<CotisationProvider>().getCotisationStats(widget.cotisation.id!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget();
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Erreur lors du chargement des statistiques',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final stats = snapshot.data ?? {};
        if (stats.isEmpty) {
          return const Center(
            child: Text('Aucune statistique disponible'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Cartes de statistiques principales
              _buildMainStatsCards(stats),
              const SizedBox(height: 16),
              
              // Graphique de progression
              _buildProgressSection(stats),
              const SizedBox(height: 16),
              
              // Classement des participants
              FutureBuilder<List<Map<String, dynamic>>>(
                future: context.read<CotisationProvider>().getParticipantRanking(widget.cotisation.id!),
                builder: (context, rankingSnapshot) {
                  if (rankingSnapshot.hasData) {
                    return ParticipantRankingWidget(ranking: rankingSnapshot.data!);
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 16),
              
              // Statistiques des moyens de paiement
              FutureBuilder<Map<String, dynamic>>(
                future: context.read<CotisationProvider>().getPaymentMethodStats(widget.cotisation.id!),
                builder: (context, paymentSnapshot) {
                  if (paymentSnapshot.hasData) {
                    final paymentStats = paymentSnapshot.data!;
                    return PaymentMethodChart(
                      methodTotals: Map<String, double>.from(paymentStats['totals'] ?? {}),
                      methodCounts: Map<String, int>.from(paymentStats['counts'] ?? {}),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 16),
              
              // Évolution mensuelle
              FutureBuilder<Map<String, double>>(
                future: context.read<CotisationProvider>().getMonthlyStats(widget.cotisation.id!),
                builder: (context, monthlySnapshot) {
                  if (monthlySnapshot.hasData && monthlySnapshot.data!.isNotEmpty) {
                    return MonthlyTrendWidget(monthlyStats: monthlySnapshot.data!);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        );
      },
    );
  }

    Widget _buildMainStatsCards(Map<String, dynamic> stats) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        StatisticsCard(
          title: 'Total collecté',
          value: currencyFormat.format(stats['totalVersements'] ?? 0.0),
          subtitle: '${stats['versementsThisWeek'] ?? 0} cette semaine',
          icon: Icons.account_balance_wallet,
          color: Colors.green,
        ),
        StatisticsCard(
          title: 'Montant restant',
          value: currencyFormat.format(stats['montantRestant'] ?? 0.0),
          subtitle: stats['joursRestants'] != null 
              ? '${stats['joursRestants']} jours restants'
              : null,
          icon: Icons.trending_up,
          color: Colors.orange,
        ),
        StatisticsCard(
          title: 'Participants',
          value: '${stats['participantsCount'] ?? 0}',
          subtitle: 'Moyenne: ${currencyFormat.format(stats['moyenneContribution'] ?? 0.0)}',
          icon: Icons.people,
          color: Colors.blue,
        ),
        StatisticsCard(
          title: 'Taux de réalisation',
          value: '${((stats['completionRate'] ?? 0.0) * 100).toStringAsFixed(1)}%',
          subtitle: stats['isCompleted'] == true ? 'Objectif atteint!' : 'En cours',
          icon: stats['isCompleted'] == true ? Icons.check_circle : Icons.schedule,
          color: stats['isCompleted'] == true ? Colors.green : Colors.amber,
        ),
      ],
    );
  }

  Widget _buildProgressSection(Map<String, dynamic> stats) {
    final completionRate = (stats['completionRate'] ?? 0.0) as double;
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, color: Colors.purple[700]),
                const SizedBox(width: 8),
                Text(
                  'Progression de la cotisation',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ProgressIndicatorWidget(
              progress: completionRate,
              label: 'Objectif de ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(stats['objectif'] ?? 0.0)}',
              color: completionRate >= 1.0 ? Colors.green : Colors.blue,
            ),
            if (stats['totalThisWeek'] != null && stats['totalThisWeek'] > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.trending_up, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Cette semaine: ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(stats['totalThisWeek'])}',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
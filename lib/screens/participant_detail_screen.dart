import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cotisation_provider.dart';
import '../models/cotisation.dart';
import '../models/participant.dart';
import '../models/versement.dart';
import '../constants/app_colors.dart';
import '../widgets/loading_widget.dart';
import 'add_versement_screen.dart';

class ParticipantDetailScreen extends StatefulWidget {
  final Participant participant;
  final Cotisation cotisation;

  const ParticipantDetailScreen({
    super.key,
    required this.participant,
    required this.cotisation,
  });

  @override
  State<ParticipantDetailScreen> createState() => _ParticipantDetailScreenState();
}

class _ParticipantDetailScreenState extends State<ParticipantDetailScreen> {
  List<Versement> _versements = [];
  bool _isLoading = true;
  double _totalVerse = 0.0;

  @override
  void initState() {
    super.initState();
    _loadVersements();
  }

  Future<void> _loadVersements() async {
    setState(() => _isLoading = true);
    
    try {
      final cotisationProvider = context.read<CotisationProvider>();
      await cotisationProvider.loadVersements(widget.participant.id!);
      
      _versements = cotisationProvider.versements;
      _versements.sort((a, b) => b.dateVersement.compareTo(a.dateVersement));
      
      _totalVerse = _versements.fold<double>(0.0, (sum, v) => sum + v.montant);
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addVersement,
        icon: const Icon(Icons.payment),
        label: const Text('Nouveau versement'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(widget.participant.nom),
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        IconButton(
          onPressed: _editParticipant,
          icon: const Icon(Icons.edit),
          tooltip: 'Modifier',
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'delete':
                _deleteParticipant();
                break;
              case 'contact':
                _contactParticipant();
                break;
            }
          },
          itemBuilder: (context) => [
            if (widget.participant.telephone?.isNotEmpty == true ||
                widget.participant.email?.isNotEmpty == true)
              const PopupMenuItem(
                value: 'contact',
                child: ListTile(
                  leading: Icon(Icons.contact_phone),
                  title: Text('Contacter'),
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
    );
  }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: _loadVersements,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildParticipantInfo()),
          SliverToBoxAdapter(child: _buildStatsCard()),
          SliverToBoxAdapter(child: _buildSectionHeader()),
          _buildVersementsList(),
        ],
      ),
    );
  }

  Widget _buildParticipantInfo() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Text(
              widget.participant.nom.isNotEmpty 
                  ? widget.participant.nom[0].toUpperCase() 
                  : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.participant.nom,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (widget.participant.telephone?.isNotEmpty == true) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.phone,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.participant.telephone!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          if (widget.participant.email?.isNotEmpty == true) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.email,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.participant.email!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Text(
                'Ajouté le ${DateFormat('dd/MM/yyyy').format(widget.participant.dateAjout)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    final moyenneVersement = _versements.isNotEmpty 
        ? _totalVerse / _versements.length 
        : 0.0;
    
    final dernierVersement = _versements.isNotEmpty 
        ? _versements.first.dateVersement 
        : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total versé',
                  '${NumberFormat('#,###').format(_totalVerse)} FCFA',
                  Icons.account_balance_wallet,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  'Versements',
                  '${_versements.length}',
                  Icons.payment,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Moyenne',
                  '${NumberFormat('#,###').format(moyenneVersement)} FCFA',
                  Icons.trending_up,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  'Dernier versement',
                  dernierVersement != null 
                      ? DateFormat('dd/MM/yyyy').format(dernierVersement)
                      : 'Aucun',
                  Icons.schedule,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.8),
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.history,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'Historique des versements',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersementsList() {
    if (_versements.isEmpty) {
      return SliverFillRemaining(
        child: Center(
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
                'Ce participant n\'a pas encore effectué de versement',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _addVersement,
                icon: const Icon(Icons.payment),
                label: const Text('Ajouter un versement'),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final versement = _versements[index];
          return _buildVersementCard(versement, index);
        },
        childCount: _versements.length,
      ),
    );
  }

  Widget _buildVersementCard(Versement versement, int index) {
    final isFirst = index == 0;
    final isLast = index == _versements.length - 1;

    return Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: isLast ? 100 : 12, // Extra space for FAB
      ),
      child: Card(
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isFirst 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.payment,
              color: Colors.white,
              size: 20,
            ),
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
                DateFormat('dd/MM/yyyy à HH:mm').format(versement.dateVersement),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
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
      ),
    );
  }

  void _addVersement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddVersementScreen(
          cotisation: widget.cotisation,
          participants: [widget.participant],
          selectedParticipant: widget.participant,
        ),
      ),
    ).then((_) => _loadVersements());
  }

  void _editParticipant() {
    _showParticipantDialog();
  }

  void _showParticipantDialog() {
    final nomController = TextEditingController(text: widget.participant.nom);
    final telephoneController = TextEditingController(text: widget.participant.telephone ?? '');
    final emailController = TextEditingController(text: widget.participant.email ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le participant'),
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

              final updatedParticipant = Participant(
                id: widget.participant.id,
                cotisationId: widget.participant.cotisationId,
                nom: nomController.text.trim(),
                telephone: telephoneController.text.trim().isEmpty 
                    ? null 
                    : telephoneController.text.trim(),
                email: emailController.text.trim().isEmpty 
                    ? null 
                    : emailController.text.trim(),
                dateAjout: widget.participant.dateAjout,
              );

              try {
                final success = await context
                    .read<CotisationProvider>()
                    .updateParticipant(updatedParticipant);

                if (success && mounted) {
                  Navigator.pop(context);
                  setState(() {
                    // Update local participant data
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Participant modifié avec succès')),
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
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _editVersement(Versement versement) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddVersementScreen(
          cotisation: widget.cotisation,
          participants: [widget.participant],
          selectedParticipant: widget.participant,
          versement: versement,
        ),
      ),
    ).then((_) => _loadVersements());
  }

  void _deleteParticipant() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le participant'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${widget.participant.nom}" ?\n\n'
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
                    .deleteParticipant(widget.participant.id!);
                
                if (success && mounted) {
                  Navigator.pop(context); // Fermer le dialog
                  Navigator.pop(context); // Retourner à l'écran précédent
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
                  _loadVersements();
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

  void _contactParticipant() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Contacter ${widget.participant.nom}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (widget.participant.telephone?.isNotEmpty == true)
              ListTile(
                leading: const Icon(Icons.phone),
                title: Text(widget.participant.telephone!),
                subtitle: const Text('Appeler'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implémenter l'appel téléphonique
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fonction d\'appel à implémenter')),
                  );
                },
              ),
            if (widget.participant.email?.isNotEmpty == true)
              ListTile(
                leading: const Icon(Icons.email),
                title: Text(widget.participant.email!),
                subtitle: const Text('Envoyer un email'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implémenter l'envoi d'email
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fonction d\'email à implémenter')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
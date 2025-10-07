import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cotisation_provider.dart';
import '../models/cotisation.dart';
import '../models/participant.dart';
import '../models/versement.dart';
import '../constants/app_colors.dart';

class AddVersementScreen extends StatefulWidget {
  final Cotisation cotisation;
  final List<Participant> participants;
  final Participant? selectedParticipant;
  final Versement? versement; // Pour l'édition

  const AddVersementScreen({
    super.key,
    required this.cotisation,
    required this.participants,
    this.selectedParticipant,
    this.versement,
  });

  @override
  State<AddVersementScreen> createState() => _AddVersementScreenState();
}

class _AddVersementScreenState extends State<AddVersementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _commentaireController = TextEditingController();
  
  Participant? _selectedParticipant;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedMoyenPaiement;
  bool _isLoading = false;

  final List<String> _moyensPaiement = [
    'Espèces',
    'Virement bancaire',
    'Mobile Money',
    'Chèque',
    'Carte bancaire',
    'Autre',
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.versement != null) {
      // Mode édition
      final versement = widget.versement!;
      _montantController.text = versement.montant.toString();
      _commentaireController.text = versement.commentaire ?? '';
      _selectedDate = DateTime(
        versement.dateVersement.year,
        versement.dateVersement.month,
        versement.dateVersement.day,
      );
      _selectedTime = TimeOfDay.fromDateTime(versement.dateVersement);
      _selectedMoyenPaiement = versement.moyenPaiement.displayName;
      _selectedParticipant = widget.participants
          .firstWhere((p) => p.id == versement.participantId);
    } else {
      // Mode création
      _selectedParticipant = widget.selectedParticipant;
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _commentaireController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.versement != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le versement' : 'Nouveau versement'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCotisationInfo(),
              const SizedBox(height: 24),
              _buildParticipantSelector(),
              const SizedBox(height: 20),
              _buildMontantField(),
              const SizedBox(height: 20),
              _buildDateTimeSelector(),
              const SizedBox(height: 20),
              _buildMoyenPaiementSelector(),
              const SizedBox(height: 20),
              _buildCommentaireField(),
              const SizedBox(height: 32),
              _buildSubmitButton(isEditing),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCotisationInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cotisation',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.cotisation.nom,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Objectif: ${NumberFormat('#,###').format(widget.cotisation.objectif)} FCFA',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Participant *',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Participant>(
          value: _selectedParticipant,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hintText: 'Sélectionner un participant',
          ),
          items: widget.participants.map((participant) {
            return DropdownMenuItem<Participant>(
              value: participant,
              child: Text(participant.nom),
            );
          }).toList(),
          onChanged: (participant) {
            setState(() {
              _selectedParticipant = participant;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Veuillez sélectionner un participant';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildMontantField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Montant *',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _montantController,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.attach_money),
            suffixText: 'FCFA',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hintText: 'Entrer le montant',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            TextInputFormatter.withFunction((oldValue, newValue) {
              if (newValue.text.isEmpty) return newValue;
              final number = int.tryParse(newValue.text);
              if (number == null) return oldValue;
              final formatted = NumberFormat('#,###').format(number);
              return TextEditingValue(
                text: formatted.replaceAll(',', ''),
                selection: TextSelection.collapsed(offset: formatted.replaceAll(',', '').length),
              );
            }),
          ],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer un montant';
            }
            final montant = double.tryParse(value);
            if (montant == null || montant <= 0) {
              return 'Veuillez entrer un montant valide';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDateTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date et heure *',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 12),
                      Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: _selectTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time),
                      const SizedBox(width: 8),
                      Text(_selectedTime.format(context)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMoyenPaiementSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Moyen de paiement',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMoyenPaiement,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.payment),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hintText: 'Sélectionner un moyen de paiement',
          ),
          items: _moyensPaiement.map((moyen) {
            return DropdownMenuItem<String>(
              value: moyen,
              child: Text(moyen),
            );
          }).toList(),
          onChanged: (moyen) {
            setState(() {
              _selectedMoyenPaiement = moyen;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCommentaireField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Commentaire',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _commentaireController,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.note),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            hintText: 'Ajouter un commentaire (optionnel)',
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isEditing) {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              isEditing ? 'Modifier le versement' : 'Enregistrer le versement',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final montant = double.parse(_montantController.text.replaceAll(',', ''));
      final dateVersement = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final versement = Versement(
        id: widget.versement?.id,
        participantId: _selectedParticipant!.id!,
        montant: montant,
        dateVersement: dateVersement,
        moyenPaiement: _getMoyenPaiementFromString(_selectedMoyenPaiement!),
        commentaire: _commentaireController.text.trim().isEmpty 
            ? null 
            : _commentaireController.text.trim(),
      );

      final cotisationProvider = context.read<CotisationProvider>();
      bool success;

      if (widget.versement != null) {
        // Mode édition
        success = await cotisationProvider.updateVersement(versement);
      } else {
        // Mode création
        success = await cotisationProvider.addVersement(versement);
      }

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.versement != null
                  ? 'Versement modifié avec succès'
                  : 'Versement ajouté avec succès',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.versement != null
                  ? 'Erreur lors de la modification du versement'
                  : 'Erreur lors de l\'ajout du versement',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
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

  MoyenPaiement _getMoyenPaiementFromString(String displayName) {
    switch (displayName) {
      case 'Espèces':
        return MoyenPaiement.especes;
      case 'Virement bancaire':
        return MoyenPaiement.virement;
      case 'Mobile Money':
        return MoyenPaiement.wave; // Using wave as default for mobile money
      case 'Chèque':
        return MoyenPaiement.cheque;
      case 'Carte bancaire':
        return MoyenPaiement.autre; // Using autre for card payments
      case 'Autre':
      default:
        return MoyenPaiement.autre;
    }
  }
}
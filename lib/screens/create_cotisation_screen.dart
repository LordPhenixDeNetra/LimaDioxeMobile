import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cotisation_provider.dart';
import '../models/cotisation.dart';
import '../widgets/loading_widget.dart';

class CreateCotisationScreen extends StatefulWidget {
  final Cotisation? cotisation;

  const CreateCotisationScreen({
    super.key,
    this.cotisation,
  });

  @override
  State<CreateCotisationScreen> createState() => _CreateCotisationScreenState();
}

class _CreateCotisationScreenState extends State<CreateCotisationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _objectifController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateLimiteController = TextEditingController();

  DateTime? _selectedDateLimite;
  bool _isLoading = false;

  bool get isEditing => widget.cotisation != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _initializeForEditing();
    }
  }

  void _initializeForEditing() {
    final cotisation = widget.cotisation!;
    _nomController.text = cotisation.nom;
    _objectifController.text = cotisation.objectif.toString();
    _descriptionController.text = cotisation.description ?? '';
    
    if (cotisation.dateLimite != null) {
      _selectedDateLimite = cotisation.dateLimite;
      _dateLimiteController.text = DateFormat('dd/MM/yyyy').format(cotisation.dateLimite!);
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _objectifController.dispose();
    _descriptionController.dispose();
    _dateLimiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: LoadingOverlay(
        isLoading: _isLoading,
        loadingMessage: isEditing ? 'Modification en cours...' : 'Création en cours...',
        child: _buildBody(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(isEditing ? 'Modifier la cotisation' : 'Nouvelle cotisation'),
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        TextButton(
          onPressed: _isLoading ? null : _saveCotisation,
          child: Text(
            isEditing ? 'Modifier' : 'Créer',
            style: TextStyle(
              color: _isLoading 
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                : Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFormCard(context),
            const SizedBox(height: 24),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informations de la cotisation',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildNomField(),
            const SizedBox(height: 16),
            _buildObjectifField(),
            const SizedBox(height: 16),
            _buildDescriptionField(),
            const SizedBox(height: 16),
            _buildDateLimiteField(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNomField() {
    return TextFormField(
      controller: _nomController,
      decoration: const InputDecoration(
        labelText: 'Nom de la cotisation *',
        hintText: 'Ex: Cotisation voyage scolaire',
        prefixIcon: Icon(Icons.title),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le nom est obligatoire';
        }
        if (value.trim().length < 3) {
          return 'Le nom doit contenir au moins 3 caractères';
        }
        return null;
      },
      textCapitalization: TextCapitalization.words,
    );
  }

  Widget _buildObjectifField() {
    return TextFormField(
      controller: _objectifController,
      decoration: const InputDecoration(
        labelText: 'Objectif (FCFA) *',
        hintText: 'Ex: 50000',
        prefixIcon: Icon(Icons.monetization_on),
        suffixText: 'FCFA',
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'L\'objectif est obligatoire';
        }
        final objectif = double.tryParse(value.trim());
        if (objectif == null || objectif <= 0) {
          return 'Veuillez saisir un montant valide';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: const InputDecoration(
        labelText: 'Description (optionnel)',
        hintText: 'Décrivez l\'objectif de cette cotisation...',
        prefixIcon: Icon(Icons.description),
      ),
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _buildDateLimiteField(BuildContext context) {
    return TextFormField(
      controller: _dateLimiteController,
      decoration: const InputDecoration(
        labelText: 'Date limite (optionnel)',
        hintText: 'Sélectionnez une date',
        prefixIcon: Icon(Icons.calendar_today),
        suffixIcon: Icon(Icons.arrow_drop_down),
      ),
      readOnly: true,
      onTap: () => _selectDateLimite(context),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _saveCotisation,
          icon: Icon(isEditing ? Icons.edit : Icons.add),
          label: Text(isEditing ? 'Modifier la cotisation' : 'Créer la cotisation'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.cancel),
          label: const Text('Annuler'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDateLimite(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateLimite ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: const Locale('fr', 'FR'),
    );

    if (picked != null) {
      setState(() {
        _selectedDateLimite = picked;
        _dateLimiteController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _saveCotisation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final cotisation = Cotisation(
        id: isEditing ? widget.cotisation!.id : null,
        nom: _nomController.text.trim(),
        objectif: double.parse(_objectifController.text.trim()),
        dateLimite: _selectedDateLimite,
        dateCreation: isEditing ? widget.cotisation!.dateCreation : DateTime.now(),
        description: _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
      );

      final cotisationProvider = context.read<CotisationProvider>();
      bool success;

      if (isEditing) {
        success = await cotisationProvider.updateCotisation(cotisation);
      } else {
        success = await cotisationProvider.createCotisation(cotisation);
      }

      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing 
                ? 'Cotisation modifiée avec succès'
                : 'Cotisation créée avec succès',
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cotisationProvider.error ?? 
              (isEditing 
                ? 'Erreur lors de la modification'
                : 'Erreur lors de la création'),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur inattendue: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
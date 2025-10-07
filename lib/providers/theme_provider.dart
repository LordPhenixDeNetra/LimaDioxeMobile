import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  
  ThemeMode _themeMode = ThemeMode.system;
  
  ThemeMode get themeMode => _themeMode;
  
  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }
  
  bool get isLightMode {
    if (_themeMode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.light;
    }
    return _themeMode == ThemeMode.light;
  }
  
  bool get isSystemMode => _themeMode == ThemeMode.system;

  /// Initialise le thème depuis les préférences stockées
  Future<void> initializeTheme() async {
    // Pour l'instant, on utilise le mode système par défaut
    // Dans une version future, on pourrait utiliser SharedPreferences
    _themeMode = ThemeMode.system;
    notifyListeners();
  }

  /// Change le mode de thème
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    
    // Mise à jour de la barre de statut selon le thème
    _updateSystemUI();
    
    // Sauvegarde des préférences (à implémenter avec SharedPreferences si nécessaire)
    // await _saveThemePreference(mode);
    
    notifyListeners();
  }

  /// Bascule entre les modes clair et sombre
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
    } else if (_themeMode == ThemeMode.dark) {
      await setThemeMode(ThemeMode.light);
    } else {
      // Si on est en mode système, on bascule vers le mode opposé
      final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      if (brightness == Brightness.dark) {
        await setThemeMode(ThemeMode.light);
      } else {
        await setThemeMode(ThemeMode.dark);
      }
    }
  }

  /// Met à jour l'interface système (barre de statut, navigation)
  void _updateSystemUI() {
    final brightness = isDarkMode ? Brightness.dark : Brightness.light;
    final statusBarBrightness = isDarkMode ? Brightness.light : Brightness.dark;
    
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness: statusBarBrightness,
        systemNavigationBarColor: isDarkMode 
            ? const Color(0xFF1E293B) 
            : const Color(0xFFFFFFFF),
        systemNavigationBarIconBrightness: statusBarBrightness,
      ),
    );
  }

  /// Obtient l'icône appropriée pour le bouton de basculement de thème
  IconData get themeIcon {
    switch (_themeMode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  /// Obtient le texte descriptif du mode de thème actuel
  String get themeModeText {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Mode clair';
      case ThemeMode.dark:
        return 'Mode sombre';
      case ThemeMode.system:
        return 'Automatique';
    }
  }

  /// Obtient la couleur d'accentuation selon le thème
  Color getAccentColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  /// Obtient la couleur de surface selon le thème
  Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  /// Obtient la couleur de fond selon le thème
  Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).colorScheme.background;
  }

  /// Obtient la couleur de texte principal selon le thème
  Color getTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  /// Obtient la couleur de texte secondaire selon le thème
  Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withOpacity(0.7);
  }

  // Méthodes utilitaires pour les animations de transition
  Duration get themeTransitionDuration => const Duration(milliseconds: 300);
  
  Curve get themeTransitionCurve => Curves.easeInOut;
}
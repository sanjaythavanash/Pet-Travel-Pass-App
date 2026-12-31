import 'package:material_ui/material_ui.dart';

/// Top-level navigation destinations in PetTravelPass.
enum AppDestination {
  home(
    label: 'Home',
    tooltip: 'Home dashboard',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  pets(
    label: 'Pets',
    tooltip: 'Pet profiles',
    icon: Icons.pets_outlined,
    selectedIcon: Icons.pets_rounded,
  ),
  health(
    label: 'Health',
    tooltip: 'Health records and documents',
    icon: Icons.medical_services_outlined,
    selectedIcon: Icons.medical_services_rounded,
  ),
  trips(
    label: 'Trips',
    tooltip: 'Trips and checklists',
    icon: Icons.luggage_outlined,
    selectedIcon: Icons.luggage_rounded,
  ),
  settings(
    label: 'Settings',
    tooltip: 'Settings and help',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  );

  const AppDestination({
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String tooltip;
  final IconData icon;
  final IconData selectedIcon;
}

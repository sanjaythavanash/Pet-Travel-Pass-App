import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_spacing.dart';
import 'app_destination.dart';
import 'destination_placeholder_screen.dart';

/// Responsive application shell providing a bottom bar on narrow screens
/// and a navigation rail on tablet/web widths.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.initialDestination = AppDestination.home,
    this.pagesBuilder,
  });

  final AppDestination initialDestination;

  /// Optional builder returning the five destination pages in
  /// [AppDestination.values] order. Receives a callback to switch tabs.
  final List<Widget> Function(ValueChanged<AppDestination> onSelect)?
  pagesBuilder;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialDestination.index;
  }

  void _selectDestination(AppDestination destination) {
    if (_selectedIndex == destination.index) return;
    setState(() {
      _selectedIndex = destination.index;
    });
  }

  List<Widget> _buildDefaultPages() {
    return const [
      DestinationPlaceholderScreen(
        title: 'Home',
        description: 'Your upcoming trips, pet readiness overview, and quick actions will appear here.',
        icon: Icons.home_rounded,
      ),
      DestinationPlaceholderScreen(
        title: 'Pets',
        description: 'Manage profiles, photos, breeds, microchip IDs, and owner details.',
        icon: Icons.pets_rounded,
      ),
      DestinationPlaceholderScreen(
        title: 'Health & Docs',
        description: 'Track vaccinations, vet checks, certificates, and travel documents offline.',
        icon: Icons.medical_services_rounded,
      ),
      DestinationPlaceholderScreen(
        title: 'Trips',
        description:
            'Plan upcoming trips and track travel preparation checklists.',
        icon: Icons.luggage_rounded,
      ),
      DestinationPlaceholderScreen(
        title: 'Settings',
        description: 'Configure appearance, manage local offline data, and view help information.',
        icon: Icons.settings_rounded,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages =
        widget.pagesBuilder?.call(_selectDestination) ?? _buildDefaultPages();
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = AppBreakpoints.isCompact(width);
    final isExpanded = AppBreakpoints.isExpanded(width);

    final body = IndexedStack(index: _selectedIndex, children: pages);

    if (isCompact) {
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              _selectDestination(AppDestination.values[index]),
          destinations: [
            for (final destination in AppDestination.values)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
                tooltip: destination.tooltip,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: isExpanded,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                _selectDestination(AppDestination.values[index]),
            labelType: isExpanded
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: _RailBrandHeader(extended: isExpanded),
            destinations: [
              for (final destination in AppDestination.values)
                NavigationRailDestination(
                  icon: Tooltip(
                    message: destination.tooltip,
                    child: Icon(destination.icon),
                  ),
                  selectedIcon: Tooltip(
                    message: destination.tooltip,
                    child: Icon(destination.selectedIcon),
                  ),
                  label: Text(destination.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _RailBrandHeader extends StatelessWidget {
  const _RailBrandHeader({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: AppRadii.control,
      ),
      child: Icon(
        Icons.pets_rounded,
        color: theme.colorScheme.onPrimaryContainer,
        size: AppIconSizes.md,
      ),
    );

    if (!extended) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: badge,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          badge,
          const SizedBox(width: AppSpacing.md),
          Text(
            AppConstants.appName,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

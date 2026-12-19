import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/warning.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/call_000_button.dart';
import 'emergency_pages.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _watchZoneController = TextEditingController();
  int _bottomTab = 0;
  int _categoryTab = 0;
  int _hubTab = 0;
  bool _menuOpen = false;
  bool _mapOpen = false;
  Warning? _selectedWarning;
  final List<String> _watchZones = [];

  @override
  void dispose() {
    _searchController.dispose();
    _watchZoneController.dispose();
    super.dispose();
  }

  void _selectBottomTab(int index) {
    setState(() {
      _bottomTab = index;
      _menuOpen = false;
      _mapOpen = false;
      _selectedWarning = null;
    });
  }

  void _selectCategory(int index) {
    setState(() {
      _bottomTab = 0;
      _categoryTab = index;
      _menuOpen = false;
      _mapOpen = false;
      _selectedWarning = null;
    });
  }

  void _openMenuItem(String label) {
    setState(() {
      _menuOpen = false;
      _selectedWarning = null;
      _mapOpen = label == 'Map';
      switch (label) {
        case 'Map':
          _bottomTab = 0;
        case 'Warnings':
          _bottomTab = 1;
        case 'Alerts inbox':
          _bottomTab = 2;
        case 'Watch zones':
          _bottomTab = 3;
          _hubTab = 0;
        case 'Resources':
          _bottomTab = 3;
          _hubTab = 1;
      }
    });
  }

  Future<void> _addWatchZone() async {
    _watchZoneController.clear();
    final zone = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a watch zone'),
        content: TextField(
          controller: _watchZoneController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Suburb or town',
            hintText: 'e.g. Midland',
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _watchZoneController.text.trim()),
            child: const Text('Add zone'),
          ),
        ],
      ),
    );
    if (zone != null && zone.isNotEmpty && mounted) {
      setState(() => _watchZones.add(zone));
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnings = context.watch<AppState>().warnings;
    final search = _searchController.text.trim().toLowerCase();
    final filteredWarnings = warnings.where((warning) {
      return warning.title.toLowerCase().contains(search) ||
          warning.area.toLowerCase().contains(search);
    }).toList();
    final showingDetail = _selectedWarning != null;
    final showingHeader = !_menuOpen && !showingDetail;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (showingDetail)
              _BackHeader(onBack: () => setState(() => _selectedWarning = null))
            else if (_menuOpen)
              _BackHeader(onBack: () => setState(() => _menuOpen = false))
            else
              _BrandHeader(
                onRadio: () => _showMessage('Emergency radio is a preview.'),
                onMenu: () => setState(() => _menuOpen = true),
              ),
            if (showingHeader &&
                !_mapOpen &&
                (_bottomTab == 0 || _bottomTab == 1))
              _SearchBar(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                onNearMe: () => _showMessage('Location search is a preview.'),
              ),
            if (showingHeader && _bottomTab == 0 && !_mapOpen)
              _CategoryTabs(
                selectedIndex: _categoryTab,
                onSelected: _selectCategory,
              ),
            Expanded(child: _buildPage(filteredWarnings)),
          ],
        ),
      ),
      floatingActionButton: const Call000Button(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _BottomNavigation(
        selectedIndex: _bottomTab,
        onSelected: _selectBottomTab,
      ),
    );
  }

  Widget _buildPage(List<Warning> warnings) {
    if (_menuOpen) {
      return MenuPage(
        onSelect: _openMenuItem,
        onClose: () => setState(() => _menuOpen = false),
      );
    }
    if (_selectedWarning case final warning?) {
      return WarningDetailContent(
        warning: warning,
        onReadAloud: () => _showMessage('Read aloud is a preview.'),
        onWhatToDo: () => _showWhatToDo(warning),
      );
    }
    if (_mapOpen) {
      return MapAlertsPage(
        category: _categoryTab,
        warnings: warnings,
        onBack: () => setState(() => _mapOpen = false),
        onCategorySelected: _selectCategory,
        onWarningSelected: (warning) =>
            setState(() => _selectedWarning = warning),
      );
    }
    if (_bottomTab == 0) {
      switch (_categoryTab) {
        case 1:
          return const FireDangerPage();
        case 2:
          return const FireBansPage();
        default:
          return WarningHomePage(
            warnings: warnings,
            onWarningSelected: (warning) =>
                setState(() => _selectedWarning = warning),
            onMapSelected: () => setState(() => _mapOpen = true),
          );
      }
    }
    if (_bottomTab == 1) {
      return WarningsPage(
        warnings: warnings,
        onWarningSelected: (warning) =>
            setState(() => _selectedWarning = warning),
        onMapSelected: () => setState(() => _mapOpen = true),
      );
    }
    if (_bottomTab == 2) {
      return const InboxPage();
    }
    return HubPage(
      selectedTab: _hubTab,
      watchZones: _watchZones,
      onTabSelected: (tab) => setState(() => _hubTab = tab),
      onAddWatchZone: _addWatchZone,
      onRemoveWatchZone: (zone) => setState(() => _watchZones.remove(zone)),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showWhatToDo(Warning warning) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What to do'),
        content: Text(warning.whatToDo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  final VoidCallback onRadio;
  final VoidCallback onMenu;

  const _BrandHeader({required this.onRadio, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency WA',
                  style: TextStyle(
                    color: AppColors.deepTeal,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'WA warnings · sample data',
                  style: TextStyle(color: AppColors.slate, fontSize: 11),
                ),
              ],
            ),
          ),
          _HeaderButton(icon: Icons.radio, label: 'Radio', onPressed: onRadio),
          const SizedBox(width: 8),
          _HeaderButton(icon: Icons.menu, label: 'Menu', onPressed: onMenu),
        ],
      ),
    );
  }
}

class _BackHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _BackHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Back'),
          ),
          const Spacer(),
          _HeaderButton(
            icon: Icons.radio,
            label: 'Radio',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Emergency radio is a preview.')),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _HeaderButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.deepTeal,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        minimumSize: const Size(0, 38),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onNearMe;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onNearMe,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search a WA suburb or town',
                hintStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.search, size: 19),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: AppColors.grayGreen),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: AppColors.grayGreen),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onNearMe,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: const Text('Near me'),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _CategoryTabs({required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const labels = ['Warnings', 'Fire danger', 'Fire bans'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0) const SizedBox(width: 7),
            Expanded(
              child: SizedBox(
                height: 40,
                child: selectedIndex == index
                    ? FilledButton(
                        onPressed: () => onSelected(index),
                        child: Text(labels[index]),
                      )
                    : OutlinedButton(
                        onPressed: () => onSelected(index),
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _BottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const destinations = [
      NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Map'),
      NavigationDestination(
        icon: Icon(Icons.warning_amber_outlined),
        label: 'Warnings',
      ),
      NavigationDestination(
        icon: Badge(label: Text('2'), child: Icon(Icons.inbox_outlined)),
        label: 'Inbox',
      ),
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'My hub'),
    ];
    return NavigationBar(
      height: 68,
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: destinations,
    );
  }
}

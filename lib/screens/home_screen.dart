import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/watch_zone.dart';
import '../models/warning.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/call_000_button.dart';
import 'emergency_pages.dart';
import 'search_places_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _bottomTab = 0;
  int _categoryTab = 0;
  int _hubTab = 0;
  bool _menuOpen = false;
  bool _mapOpen = false;
  bool _searchOpen = false;
  bool _addingWatchZone = false;
  WatchZone? _savedWatchZone;
  WatchZone? _managingWatchZone;
  Warning? _selectedWarning;
  bool _animateWhatToDoTransition = false;
  bool _selectedWarningFromWhatToDo = false;
  bool _returningFromWhatToDo = false;
  Timer? _whatToDoTransitionTimer;
  String? _selectedLocation;
  final List<WatchZone> _watchZones = [
    const WatchZone(
      name: 'Home zone',
      address: 'Margaret River WA',
      warningCount: 1,
    ),
  ];

  @override
  void dispose() {
    _whatToDoTransitionTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _stopWhatToDoTransition() {
    _whatToDoTransitionTimer?.cancel();
    _whatToDoTransitionTimer = null;
    _animateWhatToDoTransition = false;
    _selectedWarningFromWhatToDo = false;
    _returningFromWhatToDo = false;
  }

  void _startWhatToDoTransition(VoidCallback updatePage) {
    _whatToDoTransitionTimer?.cancel();
    setState(() {
      _animateWhatToDoTransition = true;
      updatePage();
    });
    _whatToDoTransitionTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _animateWhatToDoTransition = false;
          _returningFromWhatToDo = false;
        });
      }
    });
  }

  void _openWhatToDoPage(Warning warning) {
    _startWhatToDoTransition(() {
      _selectedWarning = warning;
      _selectedWarningFromWhatToDo = true;
      _returningFromWhatToDo = false;
    });
  }

  void _openWarningDetails(Warning warning) {
    _stopWhatToDoTransition();
    setState(() => _selectedWarning = warning);
  }

  void _closeWarningDetails() {
    if (_selectedWarningFromWhatToDo) {
      _startWhatToDoTransition(() {
        _selectedWarning = null;
        _selectedWarningFromWhatToDo = false;
        _returningFromWhatToDo = true;
      });
      return;
    }

    _stopWhatToDoTransition();
    setState(() => _selectedWarning = null);
  }

  void _openMapPage() {
    _stopWhatToDoTransition();
    setState(() => _mapOpen = true);
  }

  void _openMapFromWarningDetails() {
    _stopWhatToDoTransition();
    setState(() => _mapOpen = true);
  }

  void _selectBottomTab(int index) {
    _stopWhatToDoTransition();
    setState(() {
      _bottomTab = index;
      _menuOpen = false;
      _mapOpen = false;
      _searchOpen = false;
      _selectedLocation = null;
      _searchController.clear();
      _selectedWarning = null;
      _addingWatchZone = false;
      _savedWatchZone = null;
      _managingWatchZone = null;
    });
  }

  void _selectCategory(int index) {
    _stopWhatToDoTransition();
    setState(() {
      _bottomTab = 0;
      _categoryTab = index;
      _menuOpen = false;
      _mapOpen = false;
      _searchOpen = false;
      _selectedLocation = null;
      _searchController.clear();
      _selectedWarning = null;
    });
  }

  void _openMenuItem(String label) {
    _stopWhatToDoTransition();
    setState(() {
      _menuOpen = false;
      _searchOpen = false;
      _selectedLocation = null;
      _searchController.clear();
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

  void _saveWatchZone(WatchZone zone) {
    _stopWhatToDoTransition();
    setState(() {
      _watchZones.add(zone);
      _addingWatchZone = false;
      _savedWatchZone = zone;
    });
  }

  void _viewWatchZones() {
    _stopWhatToDoTransition();
    setState(() {
      _bottomTab = 3;
      _hubTab = 0;
      _searchOpen = false;
      _selectedLocation = null;
      _searchController.clear();
      _savedWatchZone = null;
      _managingWatchZone = null;
    });
  }

  void _closeWatchZoneFlow() {
    _stopWhatToDoTransition();
    setState(() {
      if (_searchOpen && _selectedLocation != null) {
        _bottomTab = 0;
      }
      _addingWatchZone = false;
      _savedWatchZone = null;
      _managingWatchZone = null;
    });
  }

  void _openSearchPage() {
    _stopWhatToDoTransition();
    setState(() {
      _bottomTab = 0;
      _searchOpen = true;
      _selectedLocation = null;
      _searchController.clear();
    });
  }

  void _closeSearchPage() {
    _stopWhatToDoTransition();
    setState(() {
      if (_selectedLocation != null) {
        _selectedLocation = null;
      } else {
        _searchOpen = false;
        _searchController.clear();
      }
    });
  }

  void _onPlaceSearchChanged(String query) {
    _stopWhatToDoTransition();
    setState(() {
      _selectedLocation = null;
      if (_searchController.text != query) _searchController.text = query;
    });
  }

  void _selectPlace(String location) {
    _stopWhatToDoTransition();
    setState(() {
      _selectedLocation = location;
      _searchController.text = location;
    });
  }

  void _addSelectedLocationAsWatchZone() {
    _stopWhatToDoTransition();
    setState(() {
      _bottomTab = 3;
      _addingWatchZone = true;
    });
  }

  void _viewNearby() {
    _stopWhatToDoTransition();
    setState(() {
      _searchOpen = false;
      _selectedLocation = null;
      _searchController.clear();
      _bottomTab = 0;
      _categoryTab = 0;
    });
  }

  void _updateWatchZone(WatchZone updatedZone) {
    _stopWhatToDoTransition();
    final index = _watchZones.indexWhere(
      (zone) =>
          zone.name == updatedZone.name && zone.address == updatedZone.address,
    );
    if (index < 0) return;
    setState(() {
      _watchZones[index] = updatedZone;
      _managingWatchZone = null;
    });
  }

  void _removeWatchZone(WatchZone zone) {
    _stopWhatToDoTransition();
    setState(() {
      _watchZones.removeWhere(
        (item) => item.name == zone.name && item.address == zone.address,
      );
      _managingWatchZone = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final warnings = context.watch<AppState>().warnings;
    final search = _searchController.text.trim().toLowerCase();
    final filteredWarnings = warnings.where((warning) {
      return warning.title.toLowerCase().contains(search) ||
          warning.area.toLowerCase().contains(search);
    }).toList();
    final showingDetail = _selectedWarning != null && !_mapOpen;
    final showingWatchZoneFlow =
        _addingWatchZone ||
        _savedWatchZone != null ||
        _managingWatchZone != null;
    final showingHeader =
        !_menuOpen &&
        !showingDetail &&
        !showingWatchZoneFlow &&
        !_searchOpen &&
        !_mapOpen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (showingDetail)
              _BackHeader(onBack: _closeWarningDetails)
            else if (_menuOpen)
              _BackHeader(onBack: () => setState(() => _menuOpen = false))
            else if (showingWatchZoneFlow)
              _BackHeader(onBack: _closeWatchZoneFlow)
            else if (_searchOpen)
              _BackHeader(onBack: _closeSearchPage)
            else if (_mapOpen)
              const SizedBox.shrink()
            else if (_bottomTab == 2)
              _BackHeader(onBack: () => _selectBottomTab(0))
            else
              _BrandHeader(
                onRadio: () => _showMessage('Emergency radio is a preview.'),
                onMenu: () {
                  _stopWhatToDoTransition();
                  setState(() => _menuOpen = true);
                },
              ),
            if (showingHeader &&
                !_mapOpen &&
                (_bottomTab == 0 || _bottomTab == 1))
              _SearchBar(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                onNearMe: () => _showMessage('Location search is a preview.'),
                onTap: _openSearchPage,
              ),
            if (showingHeader && _bottomTab == 0 && !_mapOpen)
              _CategoryTabs(
                selectedIndex: _categoryTab,
                onSelected: _selectCategory,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  fit: StackFit.expand,
                  children: _returningFromWhatToDo
                      ? [
                          if (currentChild != null) currentChild,
                          ...previousChildren,
                        ]
                      : [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                ),
                transitionBuilder: (child, animation) => AnimatedBuilder(
                  animation: animation,
                  child: child,
                  builder: (context, child) {
                    final isWhatToDoPage =
                        child?.key is ValueKey<String> &&
                        (child!.key! as ValueKey<String>).value.startsWith(
                          'what-to-do-',
                        );
                    final offset =
                        !_animateWhatToDoTransition || !isWhatToDoPage
                        ? Offset.zero
                        : animation.status == AnimationStatus.reverse
                        ? Offset.lerp(
                            Offset.zero,
                            const Offset(1, 0),
                            Curves.easeOut.transform(1 - animation.value),
                          )!
                        : Offset.lerp(
                            const Offset(1, 0),
                            Offset.zero,
                            Curves.easeOut.transform(animation.value),
                          )!;
                    return FractionalTranslation(
                      translation: offset,
                      child: child,
                    );
                  },
                ),
                child: _keyedPage(_buildPage(filteredWarnings)),
              ),
            ),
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

    if (_addingWatchZone) {
      return AddWatchZonePage(
        onSave: _saveWatchZone,
        onCancel: _closeWatchZoneFlow,
        onNotificationSettings: () =>
            _showMessage('Notification settings are a preview.'),
        initialName: _selectedLocation == null ? '' : 'Home',
        initialAddress: _selectedLocation == null
            ? ''
            : _selectedLocation == 'Perth WA'
            ? '27 St Georges Terrace\nPerth WA 6000'
            : _selectedLocation!,
      );
    }
    if (_savedWatchZone case final zone?) {
      return WatchZoneSavedPage(
        zone: zone,
        onManage: () => setState(() {
          _savedWatchZone = null;
          _managingWatchZone = zone;
        }),
        onViewZones: _viewWatchZones,
      );
    }
    if (_managingWatchZone case final zone?) {
      return ManageWatchZonePage(
        zone: zone,
        onSave: _updateWatchZone,
        onRemove: () => _removeWatchZone(zone),
      );
    }
    if (_searchOpen) {
      if (_selectedLocation case final location?) {
        return LocationDetailPage(
          location: location,
          controller: _searchController,
          onQueryChanged: _onPlaceSearchChanged,
          onNearMe: () => _selectPlace('Perth WA'),
          onAddAsWatchZone: _addSelectedLocationAsWatchZone,
          onViewNearby: _viewNearby,
        );
      }
      return SearchPlacesPage(
        controller: _searchController,
        watchZones: _watchZones,
        onQueryChanged: _onPlaceSearchChanged,
        onPlaceSelected: _selectPlace,
        onNearMe: () => _selectPlace('Perth WA'),
      );
    }
    if (_mapOpen) {
      return MapAlertsPage(
        category: _categoryTab,
        warnings: warnings,
        onBack: () => setState(() => _mapOpen = false),
        onCategorySelected: _selectCategory,
        onWarningSelected: (warning) {
          _stopWhatToDoTransition();
          setState(() {
            _mapOpen = false;
            _bottomTab = 1;
            _selectedWarning = warning;
          });
        },
      );
    }
    if (_selectedWarning case final warning?) {
      return WarningDetailContent(
        key: ValueKey(
          '${_selectedWarningFromWhatToDo ? 'what-to-do' : 'warning-detail'}-${warning.id}',
        ),
        warning: warning,
        onReadAloud: () => _showMessage('Read aloud is a preview.'),
        onWhatToDo: () => _showWhatToDo(warning),
        onOpenMap: _openMapFromWarningDetails,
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
            onWarningSelected: _openWhatToDoPage,
            onMapSelected: _openMapPage,
          );
      }
    }
    if (_bottomTab == 1) {
      return WarningsPage(
        warnings: warnings,
        onWarningSelected: _openWarningDetails,
        onMapSelected: _openMapPage,
      );
    }
    if (_bottomTab == 2) {
      return InboxPage(
        onRefresh: () => _showMessage('Inbox is up to date.'),
        onManageWatchZones: _viewWatchZones,
      );
    }
    return HubPage(
      selectedTab: _hubTab,
      watchZones: _watchZones,
      onTabSelected: (tab) => setState(() => _hubTab = tab),
      onAddWatchZone: () => setState(() => _addingWatchZone = true),
      onManageWatchZone: (zone) => setState(() => _managingWatchZone = zone),
      onToggleAlerts: _updateWatchZone,
      onNotificationSettings: () =>
          _showMessage('Notification settings are a preview.'),
    );
  }

  Widget _keyedPage(Widget page) {
    final warning = _selectedWarning;
    final key = warning != null && !_mapOpen
        ? ValueKey(
            '${_selectedWarningFromWhatToDo ? 'what-to-do' : 'warning-detail'}-${warning.id}',
          )
        : ValueKey(page.runtimeType);
    return KeyedSubtree(
      key: key,
      child: Material(color: Colors.white, child: page),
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
  final VoidCallback onTap;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onNearMe,
    required this.onTap,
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
              onTap: onTap,
              readOnly: true,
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
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    : OutlinedButton(
                        onPressed: () => onSelected(index),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.mint,
                          foregroundColor: AppColors.deepTeal,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          side: const BorderSide(color: AppColors.grayGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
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

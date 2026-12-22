import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/watch_zone.dart';
import '../models/warning.dart';
import '../theme.dart';
import '../widgets/warning_card.dart';

class WarningHomePage extends StatelessWidget {
  final List<Warning> warnings;
  final ValueChanged<Warning> onWarningSelected;
  final VoidCallback onMapSelected;

  const WarningHomePage({
    super.key,
    required this.warnings,
    required this.onWarningSelected,
    required this.onMapSelected,
  });

  @override
  Widget build(BuildContext context) {
    final featured = warnings.isEmpty ? null : warnings.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        if (featured == null)
          _EmptyState(
            icon: Icons.check_circle_outline,
            title: 'No warnings near you',
            message: 'Conditions can change. Keep checking for updates.',
            actionLabel: 'View map',
            onAction: onMapSelected,
          )
        else
          _FeaturedWarningCard(
            warning: featured,
            onOpen: () => onWarningSelected(featured),
          ),
        const SizedBox(height: 14),
        Text(
          'Warnings near Perth',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Material(
            color: const Color(0xFFE7EDE3),
            child: InkWell(
              key: const Key('home-map-preview'),
              onTap: onMapSelected,
              child: const SizedBox(
                height: 194,
                child: IllustratedEmergencyMap(
                  showHomeZone: true,
                  showIncidentMarkers: true,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _WarningLegend(warningCount: warnings.length),
      ],
    );
  }
}

class WarningsPage extends StatelessWidget {
  final List<Warning> warnings;
  final ValueChanged<Warning> onWarningSelected;
  final VoidCallback onMapSelected;

  const WarningsPage({
    super.key,
    required this.warnings,
    required this.onWarningSelected,
    required this.onMapSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        Text(
          'Warnings near you',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.deepTeal,
          ),
        ),
        const SizedBox(height: 12),
        if (warnings.isEmpty)
          _EmptyState(
            icon: Icons.check_circle_outline,
            title: 'No warnings in this area',
            message: 'Conditions can change. Keep checking for updates.',
            actionLabel: 'View nearby',
            onAction: onMapSelected,
          )
        else ...[
          _InformationCard(
            title:
                '${warnings.length} active warning${warnings.length == 1 ? '' : 's'}',
            message: 'Select a warning for affected areas and safety advice.',
            color: AppColors.mint,
            icon: Icons.info_outline,
          ),
          const SizedBox(height: 8),
          for (final warning in warnings)
            WarningCard(
              warning: warning,
              onTap: () => onWarningSelected(warning),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onMapSelected,
            icon: const Icon(Icons.map_outlined),
            label: const Text('See warnings on map'),
          ),
        ],
      ],
    );
  }
}

class FireDangerPage extends StatefulWidget {
  const FireDangerPage({super.key});

  @override
  State<FireDangerPage> createState() => _FireDangerPageState();
}

class _FireDangerPageState extends State<FireDangerPage> {
  int _day = 0;

  @override
  Widget build(BuildContext context) {
    final dayLabel = _day == 0 ? 'today' : 'tomorrow';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'Fire danger',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          'Perth · Western Australia',
          style: TextStyle(color: AppColors.slate, fontSize: 12),
        ),
        const SizedBox(height: 12),
        _TwoWaySelector(
          first: 'Today',
          second: 'Tomorrow',
          selected: _day,
          onSelected: (value) => setState(() => _day = value),
        ),
        const SizedBox(height: 12),
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: const Color(0xFFC0DFE2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 12,
                top: 12,
                child: Row(
                  children: [
                    const Icon(Icons.arrow_upward, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'High in Perth $dayLabel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Center(
                child: _WaForecastGraphic(
                  colors: const [
                    Color(0xFF00656B),
                    Color(0xFF607477),
                    Color(0xFFA53C08),
                    Color(0xFFA32C25),
                    Color(0xFFF2D34E),
                  ],
                  perthLabel: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Illustrative forecast · not live emergency data',
          style: TextStyle(fontSize: 10, color: AppColors.slate),
        ),
        const SizedBox(height: 8),
        const _DangerLegend(),
        const SizedBox(height: 12),
        _InformationCard(
          title: 'What does this mean?',
          message: 'High means fires can be dangerous. Be ready to act and check your bushfire plan.',
          color: const Color(0xFFFFF7D8),
          icon: Icons.info_outline,
        ),
        const SizedBox(height: 48),
      ],
    );
  }
}

class FireBansPage extends StatefulWidget {
  const FireBansPage({super.key});

  @override
  State<FireBansPage> createState() => _FireBansPageState();
}

class _FireBansPageState extends State<FireBansPage> {
  int _day = 1;

  @override
  Widget build(BuildContext context) {
    final isTomorrow = _day == 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'Fire bans',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          'Perth · Western Australia',
          style: TextStyle(color: AppColors.slate, fontSize: 12),
        ),
        const SizedBox(height: 12),
        _TwoWaySelector(
          first: 'Today',
          second: 'Tomorrow',
          selected: _day,
          onSelected: (value) => setState(() => _day = value),
        ),
        const SizedBox(height: 12),
        Container(
          height: 155,
          decoration: BoxDecoration(
            color: const Color(0xFFC0DFE2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 12,
                top: 12,
                child: Text(
                  isTomorrow
                      ? 'No total fire ban\nin Perth tomorrow'
                      : 'No total fire ban\nin Perth today',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Center(
                child: _WaForecastGraphic(
                  colors: const [Color(0xFF9F2B26), Colors.white],
                  perthLabel: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Illustrative forecast · not live emergency data',
          style: TextStyle(fontSize: 10, color: AppColors.slate),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            _LegendItem(color: AppColors.red, label: 'Total fire ban'),
            SizedBox(width: 20),
            _LegendItem(color: AppColors.slate, label: 'No total fire ban'),
          ],
        ),
        const SizedBox(height: 14),
        _InformationCard(
          title: 'What does this mean?',
          message: 'A total fire ban means no fires in the open air. Check your area before using equipment that could spark.',
          color: AppColors.mint,
          icon: Icons.info_outline,
        ),
        const SizedBox(height: 48),
      ],
    );
  }
}

class MapAlertsPage extends StatelessWidget {
  final int category;
  final List<Warning> warnings;
  final VoidCallback onBack;
  final ValueChanged<int> onCategorySelected;
  final ValueChanged<Warning> onWarningSelected;

  const MapAlertsPage({
    super.key,
    required this.category,
    required this.warnings,
    required this.onBack,
    required this.onCategorySelected,
    required this.onWarningSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, size: 17),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => _showAlertTypes(context),
                icon: const Icon(Icons.layers_outlined, size: 17),
                label: const Text('Alert type'),
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _ZoomableMap(
                  onMapTap: warnings.isEmpty
                      ? null
                      : () => onWarningSelected(warnings.first),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.teal),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Perth area · sample locations only',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Alert type',
                          onPressed: () => _showAlertTypes(context),
                          icon: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _LegendItem(color: AppColors.orange, label: 'Warnings'),
              const _LegendItem(color: AppColors.yellow, label: 'Fire danger'),
              const _LegendItem(color: AppColors.red, label: 'Fire bans'),
            ],
          ),
        ),
      ],
    );
  }

  void _showAlertTypes(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alert type',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                for (final item in const [
                  (
                    Icons.diamond_outlined,
                    'Warnings',
                    'Bushfires and other emergencies',
                  ),
                  (
                    Icons.warning_amber,
                    'Fire danger',
                    'Daily rating for each district',
                  ),
                  (
                    Icons.local_fire_department_outlined,
                    'Fire bans',
                    'Total fire bans in force',
                  ),
                ])
                  ListTile(
                    leading: Icon(item.$1, color: AppColors.teal),
                    title: Text(item.$2),
                    subtitle: Text(item.$3),
                    trailing: category == _categoryFor(item.$2)
                        ? const Icon(Icons.check, color: AppColors.teal)
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(context);
                      onCategorySelected(_categoryFor(item.$2));
                    },
                  ),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _categoryFor(String label) {
    switch (label) {
      case 'Fire danger':
        return 1;
      case 'Fire bans':
        return 2;
      default:
        return 0;
    }
  }
}

class _ZoomableMap extends StatefulWidget {
  final VoidCallback? onMapTap;

  const _ZoomableMap({required this.onMapTap});

  @override
  State<_ZoomableMap> createState() => _ZoomableMapState();
}

class _ZoomableMapState extends State<_ZoomableMap> {
  final _transformationController = TransformationController();
  final _viewportKey = GlobalKey();

  double get _zoom => _transformationController.value.getMaxScaleOnAxis();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _zoomIn() => _setZoom(_zoom * 1.25);

  void _zoomOut() => _setZoom(_zoom / 1.25);

  void _setZoom(double scale) {
    final size = _viewportKey.currentContext?.size;
    if (size == null) return;

    final zoom = scale.clamp(1.0, 4.0).toDouble();
    _transformationController.value = Matrix4.identity()
      ..translate(size.width * (1 - zoom) / 2, size.height * (1 - zoom) / 2)
      ..scale(zoom);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.equal ||
        event.logicalKey == LogicalKeyboardKey.numpadAdd) {
      _zoomIn();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.minus ||
        event.logicalKey == LogicalKeyboardKey.numpadSubtract) {
      _zoomOut();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            key: _viewportKey,
            transformationController: _transformationController,
            minScale: 1,
            maxScale: 4,
            child: GestureDetector(
              onTap: widget.onMapTap,
              child: const IllustratedEmergencyMap(
                showWarningBoundary: true,
                showHomeZone: true,
                showIncidentMarkers: true,
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Material(
              key: const Key('map-zoom-controls'),
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              elevation: 2,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Zoom in',
                    onPressed: _zoomIn,
                    icon: Image.asset(
                      'assets/images/zoomin.png',
                      width: 20,
                      height: 20,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Zoom out',
                    onPressed: _zoomOut,
                    icon: Image.asset(
                      'assets/images/zoomout.png',
                      width: 20,
                      height: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onManageWatchZones;

  const InboxPage({
    super.key,
    required this.onRefresh,
    required this.onManageWatchZones,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        Text(
          'Alerts inbox',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Updated just now',
                style: TextStyle(color: AppColors.slate, fontSize: 11),
              ),
            ),
            OutlinedButton(
              onPressed: onRefresh,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(92, 34),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('Refresh'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'emergency WA · New · Yesterday',
                style: TextStyle(color: AppColors.teal, fontSize: 9),
              ),
              SizedBox(height: 10),
              Text(
                'Access your watch zones\non all devices',
                style: TextStyle(
                  color: AppColors.deepTeal,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Hello! Now that you're logged in, you can access your watch zones on all devices.",
                style: TextStyle(
                  color: AppColors.slate,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFD4E0E0)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'emergency WA · Friday',
                style: TextStyle(color: AppColors.slate, fontSize: 9),
              ),
              SizedBox(height: 10),
              Text(
                'Welcome to emergency WA',
                style: TextStyle(
                  color: AppColors.deepTeal,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 16),
              Text(
                "Welcome to your emergency WA inbox.\nHere, you'll receive important alerts.",
                style: TextStyle(
                  color: AppColors.slate,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 18),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Alerts for your watch zones also appear here.',
          style: TextStyle(color: AppColors.slate, fontSize: 11),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onManageWatchZones,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(34),
              padding: const EdgeInsets.symmetric(vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            child: const Text('Manage watch zones'),
          ),
        ),
      ],
    );
  }
}

class HubPage extends StatelessWidget {
  final int selectedTab;
  final List<WatchZone> watchZones;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onAddWatchZone;
  final ValueChanged<WatchZone> onManageWatchZone;
  final ValueChanged<WatchZone> onToggleAlerts;
  final VoidCallback onNotificationSettings;

  const HubPage({
    super.key,
    required this.selectedTab,
    required this.watchZones,
    required this.onTabSelected,
    required this.onAddWatchZone,
    required this.onManageWatchZone,
    required this.onToggleAlerts,
    required this.onNotificationSettings,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        Text(
          'My hub',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _TwoWaySelector(
          first: 'Watch zones',
          second: 'Resources',
          selected: selectedTab,
          onSelected: onTabSelected,
        ),
        const SizedBox(height: 14),
        if (selectedTab == 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _NotificationStatusCard(onOpenSettings: onNotificationSettings),
              const SizedBox(height: 10),
              if (watchZones.isEmpty)
                _EmptyState(
                  icon: Icons.add_location_alt_outlined,
                  title: 'No watch zones yet',
                  message: 'Add a place to keep track of warnings around it.',
                  actionLabel: 'Add a watch zone',
                  onAction: onAddWatchZone,
                )
              else ...[
                for (final zone in watchZones)
                  _WatchZoneCard(
                    zone: zone,
                    onManage: () => onManageWatchZone(zone),
                    onToggleAlerts: (enabled) =>
                        onToggleAlerts(zone.copyWith(alertsEnabled: enabled)),
                  ),
                const SizedBox(height: 4),
                FilledButton.icon(
                  onPressed: onAddWatchZone,
                  icon: const Icon(Icons.add),
                  label: const Text('Add a watch zone'),
                ),
              ],
            ],
          )
        else
          const Column(
            children: [
              _ResourceCard(
                icon: Icons.checklist,
                title: 'Make an emergency plan',
                message: 'Plan how you and your household will stay safe.',
              ),
              _ResourceCard(
                icon: Icons.backpack_outlined,
                title: 'Prepare an emergency kit',
                message: 'Keep essential supplies ready to take with you.',
              ),
              _ResourceCard(
                icon: Icons.local_fire_department_outlined,
                title: 'Bushfire safety',
                message: 'Learn what to do before, during and after a fire.',
              ),
            ],
          ),
      ],
    );
  }
}

class AddWatchZonePage extends StatefulWidget {
  final ValueChanged<WatchZone> onSave;
  final String initialName;
  final String initialAddress;
  final VoidCallback onCancel;
  final VoidCallback onNotificationSettings;

  const AddWatchZonePage({
    super.key,
    required this.onSave,
    required this.onCancel,
    required this.onNotificationSettings,
    this.initialName = '',
    this.initialAddress = '',
  });

  @override
  State<AddWatchZonePage> createState() => _AddWatchZonePageState();
}

class _AddWatchZonePageState extends State<AddWatchZonePage> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  int _radiusKm = 1;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName;
    _addressController.text = widget.initialAddress;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave =
        _nameController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'Add watch zone',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Keep track of warnings around a place.',
          style: TextStyle(color: AppColors.slate),
        ),
        const SizedBox(height: 14),
        _NotificationStatusCard(onOpenSettings: widget.onNotificationSettings),
        const SizedBox(height: 14),
        const Text(
          'Zone name',
          style: TextStyle(
            color: AppColors.deepTeal,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'e.g. Home',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Location',
          style: TextStyle(
            color: AppColors.deepTeal,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _addressController,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          minLines: 2,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Enter a suburb or address',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Enter a suburb or address',
          style: TextStyle(color: AppColors.slate, fontSize: 10),
        ),
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Watch radius',
                  style: TextStyle(
                    color: AppColors.deepTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DropdownButton<int>(
                value: _radiusKm,
                underline: const SizedBox.shrink(),
                icon: const Icon(Icons.arrow_forward_ios, size: 13),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 km')),
                  DropdownMenuItem(value: 5, child: Text('5 km')),
                  DropdownMenuItem(value: 10, child: Text('10 km')),
                ],
                onChanged: (radius) {
                  if (radius != null) setState(() => _radiusKm = radius);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Included alerts',
          style: TextStyle(
            color: AppColors.deepTeal,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Emergency warnings, incidents and fire bans',
          style: TextStyle(color: AppColors.deepTeal, fontSize: 11),
        ),
        const SizedBox(height: 4),
        const Text(
          'Alerts appear in your Inbox. Push notifications follow your device settings.',
          style: TextStyle(color: AppColors.slate, fontSize: 10),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: canSave
              ? () => widget.onSave(
                  WatchZone(
                    name: _nameController.text.trim(),
                    address: _addressController.text.trim(),
                    radiusKm: _radiusKm,
                  ),
                )
              : null,
          child: const Text('Save watch zone'),
        ),
        const SizedBox(height: 4),
        OutlinedButton(onPressed: widget.onCancel, child: const Text('Cancel')),
      ],
    );
  }
}

class WatchZoneSavedPage extends StatelessWidget {
  final WatchZone zone;
  final VoidCallback onManage;
  final VoidCallback onViewZones;

  const WatchZoneSavedPage({
    super.key,
    required this.zone,
    required this.onManage,
    required this.onViewZones,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'Watch zone saved',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle, color: AppColors.teal),
              const SizedBox(height: 12),
              Text(
                '${zone.name} has been saved',
                style: const TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(zone.address),
              Text('${zone.radiusKm} km radius'),
              const SizedBox(height: 12),
              const Text(
                'Warnings for this zone will appear in your Inbox.',
                style: TextStyle(color: AppColors.slate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _WatchZoneCard(zone: zone, onManage: onManage),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: onViewZones,
          child: const Text('View my watch zones'),
        ),
      ],
    );
  }
}

class ManageWatchZonePage extends StatefulWidget {
  final WatchZone zone;
  final ValueChanged<WatchZone> onSave;
  final VoidCallback onRemove;

  const ManageWatchZonePage({
    super.key,
    required this.zone,
    required this.onSave,
    required this.onRemove,
  });

  @override
  State<ManageWatchZonePage> createState() => _ManageWatchZonePageState();
}

class _ManageWatchZonePageState extends State<ManageWatchZonePage> {
  late int _radiusKm = widget.zone.radiusKm;
  late bool _alertsEnabled = widget.zone.alertsEnabled;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(
          'Manage watch zone',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.zone.name,
                style: const TextStyle(
                  color: AppColors.deepTeal,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.zone.address,
                style: const TextStyle(color: AppColors.slate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Watch radius',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 1, label: Text('1 km')),
            ButtonSegment(value: 5, label: Text('5 km')),
            ButtonSegment(value: 10, label: Text('10 km')),
          ],
          selected: {_radiusKm},
          onSelectionChanged: (selection) =>
              setState(() => _radiusKm = selection.first),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Alert me about warnings'),
          subtitle: const Text('New alerts will appear in your inbox.'),
          value: _alertsEnabled,
          activeThumbColor: AppColors.teal,
          onChanged: (enabled) => setState(() => _alertsEnabled = enabled),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => widget.onSave(
            widget.zone.copyWith(
              radiusKm: _radiusKm,
              alertsEnabled: _alertsEnabled,
            ),
          ),
          child: const Text('Save changes'),
        ),
        TextButton.icon(
          onPressed: widget.onRemove,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Remove watch zone'),
        ),
      ],
    );
  }
}

class _NotificationStatusCard extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const _NotificationStatusCard({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Push notifications are disabled',
            style: TextStyle(
              color: AppColors.deepTeal,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Enable them in app settings to receive alerts.',
            style: TextStyle(color: AppColors.slate, fontSize: 12),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onOpenSettings,
              child: const Text('Go to settings'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchZoneCard extends StatelessWidget {
  final WatchZone zone;
  final VoidCallback onManage;
  final ValueChanged<bool>? onToggleAlerts;

  const _WatchZoneCard({
    required this.zone,
    required this.onManage,
    this.onToggleAlerts,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFD4E0E0)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    zone.name,
                    style: const TextStyle(
                      color: AppColors.deepTeal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onToggleAlerts != null)
                  Switch(
                    value: zone.alertsEnabled,
                    activeThumbColor: AppColors.teal,
                    onChanged: onToggleAlerts,
                  ),
              ],
            ),
            Text(
              zone.address,
              style: const TextStyle(color: AppColors.slate, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              '${zone.radiusKm} km radius · ${zone.alertsEnabled ? 'Alerts on' : 'Alerts off'}',
              style: const TextStyle(color: AppColors.slate, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  zone.warningCount == 0 ? Icons.check : Icons.diamond,
                  size: 14,
                  color: zone.warningCount == 0
                      ? AppColors.teal
                      : AppColors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  zone.warningCount == 0
                      ? 'No warnings'
                      : '${zone.warningCount} warning${zone.warningCount == 1 ? '' : 's'}',
                  style: TextStyle(
                    color: zone.warningCount == 0
                        ? AppColors.teal
                        : AppColors.orange,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onManage,
                child: const Text('Manage watch zone'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MenuPage extends StatelessWidget {
  final ValueChanged<String> onSelect;
  final VoidCallback onClose;

  const MenuPage({super.key, required this.onSelect, required this.onClose});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.map_outlined, 'Map'),
      (Icons.warning_amber_outlined, 'Warnings'),
      (Icons.inbox_outlined, 'Alerts inbox'),
      (Icons.home_outlined, 'Watch zones'),
      (Icons.menu_book_outlined, 'Resources'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
      children: [
        Text(
          'Menu',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final item in items)
          Card(
            color: AppColors.mint,
            child: ListTile(
              leading: Icon(item.$1, color: AppColors.teal),
              title: Text(item.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onSelect(item.$2),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onClose, child: const Text('Close menu')),
      ],
    );
  }
}

class WarningDetailContent extends StatelessWidget {
  final Warning warning;
  final VoidCallback onReadAloud;
  final VoidCallback onWhatToDo;
  final VoidCallback onOpenMap;

  const WarningDetailContent({
    super.key,
    required this.warning,
    required this.onReadAloud,
    required this.onWhatToDo,
    required this.onOpenMap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
      children: [
        Tooltip(
          message: 'Open warning area on map',
          child: GestureDetector(
            key: const Key('warning-detail-map'),
            behavior: HitTestBehavior.opaque,
            onTap: onOpenMap,
            child: SizedBox(
              height: 186,
              child: IllustratedEmergencyMap(
                showWarningArea: true,
                showWarningBoundary: true,
                showHomeZone: false,
                label: 'Affected area · ${warning.area}',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Source: ${warning.source} Department of Fire and Emergency Services (DFES)',
                style: const TextStyle(color: AppColors.slate, fontSize: 12),
              ),
              const SizedBox(height: 12),
              const _InformationCard(
                title: 'Update',
                message: 'The warning area may change. Travellers may see smoke nearby. Follow emergency advice.',
                color: AppColors.mint,
                icon: Icons.info_outline,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Issued: ${warning.lastUpdated}',
                      style: const TextStyle(
                        color: AppColors.slate,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onReadAloud,
                    icon: const Icon(Icons.volume_up, size: 17),
                    label: const Text('Read aloud'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _FeaturedWarningCard(
                warning: warning,
                onOpen: onWhatToDo,
                detail: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class IllustratedEmergencyMap extends StatelessWidget {
  final bool showWarningArea;
  final bool showWarningBoundary;
  final bool showHomeZone;
  final bool showLocationPin;
  final bool showIncidentMarkers;
  final String? label;

  const IllustratedEmergencyMap({
    super.key,
    this.showWarningArea = false,
    this.showWarningBoundary = false,
    this.showHomeZone = false,
    this.showLocationPin = false,
    this.showIncidentMarkers = false,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          key: const Key('local-map-canvas'),
          painter: _StreetMapPainter(showWarningBoundary: showWarningBoundary),
        ),
        const Align(
          alignment: Alignment(-0.68, 0.18),
          child: Text('Perth', style: TextStyle(fontSize: 10)),
        ),
        const Align(
          alignment: Alignment(0.58, -0.58),
          child: Text('Midland', style: TextStyle(fontSize: 10)),
        ),
        const Align(
          alignment: Alignment(0.28, 0.72),
          child: Text(
            'Swan River',
            style: TextStyle(fontSize: 9, color: AppColors.slate),
          ),
        ),
        if (showHomeZone)
          Align(
            alignment: Alignment.center,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text(
                  'Home zone',
                  style: TextStyle(color: AppColors.teal),
                ),
              ),
            ),
          ),
        if (showLocationPin)
          const Align(
            alignment: Alignment(-0.42, 0.02),
            child: Icon(Icons.location_on, color: AppColors.teal, size: 34),
          ),
        if (showIncidentMarkers) ...[
          const Align(
            alignment: Alignment(-0.32, -0.48),
            child: _GroupedMapMarker(count: 2),
          ),
          const Align(
            alignment: Alignment(0.72, 0.42),
            child: _GroupedMapMarker(count: 3),
          ),
          const Align(
            alignment: Alignment(0.05, -0.6),
            child: Icon(Icons.warning, color: AppColors.yellow, size: 22),
          ),
          const Align(
            alignment: Alignment(0.42, -0.02),
            child: Icon(Icons.diamond, color: AppColors.orange, size: 24),
          ),
        ],
        if (label != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label!,
                style: const TextStyle(
                  color: AppColors.deepTeal,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        if (showWarningArea)
          Align(
            alignment: const Alignment(0.55, -0.3),
            child: const Icon(Icons.diamond, color: AppColors.orange, size: 26),
          ),
      ],
    );
  }
}

class _GroupedMapMarker extends StatelessWidget {
  final int count;

  const _GroupedMapMarker({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.deepTeal,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeaturedWarningCard extends StatelessWidget {
  final Warning warning;
  final VoidCallback onOpen;
  final bool detail;

  const _FeaturedWarningCard({
    required this.warning,
    required this.onOpen,
    this.detail = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = warning.level.color;
    return Card(
      margin: EdgeInsets.zero,
      color: warning.level == WarningLevel.advice
          ? const Color(0xFFFFF9DE)
          : const Color(0xFFFFF2E8),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.diamond, color: borderColor, size: 17),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${warning.level.label} · Updated',
                    style: TextStyle(
                      color: warning.level == WarningLevel.advice
                          ? AppColors.deepTeal
                          : AppColors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!detail)
                  Text(
                    warning.lastUpdated,
                    style: const TextStyle(
                      color: AppColors.slate,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              warning.title,
              style: const TextStyle(
                color: AppColors.deepTeal,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Do this:  ${warning.doThis}',
              style: const TextStyle(
                color: AppColors.deepTeal,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (detail) ...[
              const SizedBox(height: 8),
              Text(
                'Affects:  ${warning.area}',
                style: const TextStyle(color: AppColors.slate, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                warning.whatToDo,
                style: const TextStyle(color: AppColors.slate, fontSize: 12),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: FilledButton(
                onPressed: onOpen,
                child: const Text('What to do'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningLegend extends StatelessWidget {
  final int warningCount;

  const _WarningLegend({required this.warningCount});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        const _LegendItem(color: AppColors.orange, label: 'Watch and act'),
        const _LegendItem(color: AppColors.yellow, label: 'Advice'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 13, color: AppColors.teal),
            const SizedBox(width: 4),
            Text(
              '$warningCount grouped incident${warningCount == 1 ? '' : 's'}',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _TwoWaySelector extends StatelessWidget {
  final String first;
  final String second;
  final int selected;
  final ValueChanged<int> onSelected;

  const _TwoWaySelector({
    required this.first,
    required this.second,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: selected == 0
              ? FilledButton(onPressed: () => onSelected(0), child: Text(first))
              : OutlinedButton(
                  onPressed: () => onSelected(0),
                  child: Text(first),
                ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: selected == 1
              ? FilledButton(
                  onPressed: () => onSelected(1),
                  child: Text(second),
                )
              : OutlinedButton(
                  onPressed: () => onSelected(1),
                  child: Text(second),
                ),
        ),
      ],
    );
  }
}

class _DangerLegend extends StatelessWidget {
  const _DangerLegend();

  @override
  Widget build(BuildContext context) {
    const entries = [
      (Color(0xFF00656B), '1', 'Low–Moderate'),
      (Color(0xFFF2D34E), '2', 'High'),
      (Color(0xFFA53C08), '3', 'Extreme'),
      (Color(0xFFA32C25), '4', 'Catastrophic'),
      (Color(0xFF607477), '—', 'No rating'),
    ];
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        for (final entry in entries)
          SizedBox(
            width: 132,
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: entry.$1,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    entry.$2,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    entry.$3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.diamond, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _InformationCard extends StatelessWidget {
  final String title;
  final String message;
  final Color color;
  final IconData icon;

  const _InformationCard({
    required this.title,
    required this.message,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.deepTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepTeal,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(color: AppColors.slate, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.teal),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.deepTeal,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: const TextStyle(color: AppColors.slate)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _ResourceCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.mint,
      child: ListTile(
        leading: Icon(icon, color: AppColors.teal),
        title: Text(title),
        subtitle: Text(message),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _WaForecastGraphic extends StatelessWidget {
  final List<Color> colors;
  final bool perthLabel;

  const _WaForecastGraphic({required this.colors, required this.perthLabel});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 150,
      child: CustomPaint(
        painter: _WaPainter(colors: colors),
        child: perthLabel
            ? const Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 14, bottom: 10),
                  child: Text(
                    '• Perth',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _WaPainter extends CustomPainter {
  final List<Color> colors;

  const _WaPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final region = Path()
      ..moveTo(size.width * .38, size.height * .08)
      ..lineTo(size.width * .68, size.height * .02)
      ..lineTo(size.width * .86, size.height * .08)
      ..lineTo(size.width * .88, size.height * .73)
      ..lineTo(size.width * .60, size.height * .88)
      ..lineTo(size.width * .38, size.height * .82)
      ..lineTo(size.width * .25, size.height * .56)
      ..lineTo(size.width * .30, size.height * .34)
      ..close();
    canvas.save();
    canvas.clipPath(region);
    final bandHeight = size.height / colors.length;
    for (var index = 0; index < colors.length; index++) {
      canvas.drawRect(
        Rect.fromLTWH(0, index * bandHeight, size.width, bandHeight + 1),
        Paint()..color = colors[index],
      );
    }
    canvas.restore();
    canvas.drawPath(
      region,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _WaPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _StreetMapPainter extends CustomPainter {
  final bool showWarningBoundary;

  const _StreetMapPainter({this.showWarningBoundary = false});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFE7EDE3), BlendMode.src);
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;
    final minorRoadPaint = Paint()
      ..color = const Color(0xFFCAD7CC)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final river = Path()
      ..moveTo(size.width * .08, size.height * .86)
      ..quadraticBezierTo(
        size.width * .34,
        size.height * .58,
        size.width * .52,
        size.height * .72,
      )
      ..quadraticBezierTo(
        size.width * .72,
        size.height * .87,
        size.width * .98,
        size.height * .52,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFB8D9DC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * .14,
    );
    for (var index = -2; index < 7; index++) {
      final path = Path()
        ..moveTo(size.width * (index * .2), 0)
        ..lineTo(size.width * (index * .2 + .34), size.height);
      canvas.drawPath(path, roadPaint);
      final cross = Path()
        ..moveTo(0, size.height * (index * .22))
        ..lineTo(size.width, size.height * (index * .22 + .18));
      canvas.drawPath(cross, roadPaint);
    }
    for (var index = 1; index < 9; index++) {
      final path = Path()
        ..moveTo(size.width * index / 9, 0)
        ..lineTo(size.width * (index / 9 + .04), size.height);
      canvas.drawPath(path, minorRoadPaint);
    }

    if (showWarningBoundary) {
      final area = Path()
        ..moveTo(size.width * .56, size.height * .28)
        ..lineTo(size.width * .70, size.height * .20)
        ..lineTo(size.width * .86, size.height * .31)
        ..lineTo(size.width * .93, size.height * .58)
        ..lineTo(size.width * .76, size.height * .76)
        ..lineTo(size.width * .59, size.height * .61)
        ..lineTo(size.width * .50, size.height * .43)
        ..close();
      canvas.drawPath(area, Paint()..color = const Color(0x66F49A53));
      canvas.drawPath(
        area,
        Paint()
          ..color = AppColors.orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StreetMapPainter oldDelegate) =>
      showWarningBoundary != oldDelegate.showWarningBoundary;
}

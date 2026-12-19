import 'package:flutter/material.dart';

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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        if (featured == null)
          _EmptyState(
            icon: Icons.check_circle_outline,
            title: 'No warnings near you',
            message: 'Conditions can change. Keep checking for updates.',
            actionLabel: 'View map',
            onAction: onMapSelected,
          )
        else ...[
          _FeaturedWarningCard(
            warning: featured,
            onOpen: () => onWarningSelected(featured),
          ),
          const SizedBox(height: 10),
          _WarningLegend(warningCount: warnings.length),
          const SizedBox(height: 12),
          const _InformationCard(
            title: 'High fire danger today',
            message: 'Fires can be dangerous. Be ready to act and check your bushfire plan.',
            color: Color(0xFFFFF7D8),
            icon: Icons.warning_amber,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onMapSelected,
            icon: const Icon(Icons.map_outlined),
            label: const Text('View alerts on map'),
          ),
          if (warnings.length > 1) ...[
            const SizedBox(height: 16),
            Text(
              'More warnings',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.deepTeal,
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final warning in warnings.skip(1))
              WarningCard(
                warning: warning,
                onTap: () => onWarningSelected(warning),
              ),
          ],
        ],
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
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
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: warnings.isEmpty
                      ? null
                      : () => onWarningSelected(warnings.first),
                  child: const IllustratedEmergencyMap(
                    showWarningArea: true,
                    showHomeZone: true,
                    useWesternAustraliaMap: true,
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: OutlinedButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, size: 17),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: OutlinedButton.icon(
                  onPressed: () => _showAlertTypes(context),
                  icon: const Icon(Icons.layers_outlined, size: 17),
                  label: const Text('Alert type'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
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
                            'Map preview · sample locations only',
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
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alert type', style: Theme.of(context).textTheme.titleLarge),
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

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Text(
          'Alerts inbox',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        const _EmptyState(
          icon: Icons.mark_email_read_outlined,
          title: "You're all caught up",
          message: 'New alerts for your watch zones will appear here.',
        ),
      ],
    );
  }
}

class HubPage extends StatelessWidget {
  final int selectedTab;
  final List<String> watchZones;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onAddWatchZone;
  final ValueChanged<String> onRemoveWatchZone;

  const HubPage({
    super.key,
    required this.selectedTab,
    required this.watchZones,
    required this.onTabSelected,
    required this.onAddWatchZone,
    required this.onRemoveWatchZone,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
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
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(zone),
                  subtitle: const Text('Watch zone'),
                  trailing: IconButton(
                    tooltip: 'Remove watch zone',
                    onPressed: () => onRemoveWatchZone(zone),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
            FilledButton.icon(
              onPressed: onAddWatchZone,
              icon: const Icon(Icons.add),
              label: const Text('Add a watch zone'),
            ),
          ]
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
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

  const WarningDetailContent({
    super.key,
    required this.warning,
    required this.onReadAloud,
    required this.onWhatToDo,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 104),
      children: [
        SizedBox(
          height: 186,
          child: IllustratedEmergencyMap(
            showWarningArea: true,
            showHomeZone: false,
            label: 'Affected area · ${warning.area}',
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
  final bool showHomeZone;
  final bool useWesternAustraliaMap;
  final String? label;

  const IllustratedEmergencyMap({
    super.key,
    this.showWarningArea = false,
    this.showHomeZone = false,
    this.useWesternAustraliaMap = false,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (useWesternAustraliaMap)
          const ColoredBox(
            color: Color(0xFFD8E9E8),
            child: Image(
              image: AssetImage('assets/images/map.jpg'),
              fit: BoxFit.contain,
            ),
          )
        else
          const CustomPaint(painter: _StreetMapPainter()),
        if (!useWesternAustraliaMap) ...[
          const Positioned(
            left: 15,
            top: 58,
            child: Text('Midland', style: TextStyle(fontSize: 11)),
          ),
          const Positioned(
            right: 22,
            top: 70,
            child: Text('Swan View', style: TextStyle(fontSize: 11)),
          ),
          const Positioned(
            left: 18,
            bottom: 56,
            child: Text('Great Northern Hwy', style: TextStyle(fontSize: 9)),
          ),
        ],
        if (showHomeZone)
          Align(
            alignment: useWesternAustraliaMap
                ? const Alignment(-0.58, 0.65)
                : Alignment.center,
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
            alignment: useWesternAustraliaMap
                ? const Alignment(-0.58, 0.45)
                : const Alignment(0.55, -0.3),
            child: const Icon(Icons.diamond, color: AppColors.orange, size: 26),
          ),
      ],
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
  const _StreetMapPainter();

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

  @override
  bool shouldRepaint(covariant _StreetMapPainter oldDelegate) => false;
}

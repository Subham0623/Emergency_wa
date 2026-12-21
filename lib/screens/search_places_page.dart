import 'package:flutter/material.dart';

import '../models/watch_zone.dart';
import '../theme.dart';
import 'emergency_pages.dart';

class SearchPlacesPage extends StatelessWidget {
  final TextEditingController controller;
  final List<WatchZone> watchZones;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onPlaceSelected;
  final VoidCallback onNearMe;

  const SearchPlacesPage({
    super.key,
    required this.controller,
    required this.watchZones,
    required this.onQueryChanged,
    required this.onPlaceSelected,
    required this.onNearMe,
  });

  static const _places = [
    _PlaceResult('Perth WA', 'City', 'No warnings'),
    _PlaceResult('South Perth WA', 'Suburb', 'No warnings'),
    _PlaceResult('Perth Airport WA', 'Locality', 'No warnings'),
    _PlaceResult('Busselton WA', 'Town', '1 warning'),
    _PlaceResult('Perth Hills WA', 'Region', 'Fire ban today'),
  ];

  @override
  Widget build(BuildContext context) {
    final query = controller.text.trim();
    final results = _resultsFor(query);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Text(
          query.isEmpty ? 'Find a place' : 'Search results',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _LocationSearchBar(
          controller: controller,
          onChanged: onQueryChanged,
          onNearMe: onNearMe,
        ),
        if (query.isEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Search a suburb or town, or use Near me.',
            style: TextStyle(color: AppColors.slate),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('YOUR WATCH ZONES'),
          const SizedBox(height: 8),
          if (watchZones.isEmpty)
            _NoWatchZonesCard()
          else
            for (final zone in watchZones.take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _WatchZoneSummary(zone: zone),
              ),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: const SizedBox(
              height: 194,
              child: IllustratedEmergencyMap(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Explore warnings around places you care about.',
            style: TextStyle(color: AppColors.slate, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onPlaceSelected('Perth WA'),
                  child: const Text('Perth'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onQueryChanged('xyz'),
                  child: const Text('xyz · No results'),
                ),
              ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 14),
          if (watchZones.isNotEmpty) ...[
            const _SectionLabel('YOUR WATCH ZONES'),
            const SizedBox(height: 8),
            for (final zone in watchZones.take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _WatchZoneSummary(zone: zone),
              ),
            const SizedBox(height: 8),
          ],
          const _SectionLabel('PLACES AND INCIDENTS'),
          const SizedBox(height: 8),
          if (results.isEmpty)
            _NoPlacesFound(query: query, onClear: () => onQueryChanged(''))
          else
            for (final place in results)
              _PlaceResultCard(
                place: place,
                onTap: () => onPlaceSelected(place.name),
              ),
        ],
      ],
    );
  }

  List<_PlaceResult> _resultsFor(String query) {
    final normalized = query.toLowerCase();
    if (normalized.contains('perth')) return _places;
    return _places
        .where(
          (place) =>
              place.name.toLowerCase().contains(normalized) ||
              place.type.toLowerCase().contains(normalized),
        )
        .toList();
  }
}

class LocationDetailPage extends StatelessWidget {
  final String location;
  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onNearMe;
  final VoidCallback onAddAsWatchZone;
  final VoidCallback onViewNearby;

  const LocationDetailPage({
    super.key,
    required this.location,
    required this.controller,
    required this.onQueryChanged,
    required this.onNearMe,
    required this.onAddAsWatchZone,
    required this.onViewNearby,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Text(
          'Location',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.deepTeal,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _LocationSearchBar(
          controller: controller,
          onChanged: onQueryChanged,
          onNearMe: onNearMe,
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: const SizedBox(
            height: 194,
            child: IllustratedEmergencyMap(showLocationPin: true),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFD4E0E0)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location,
                style: const TextStyle(
                  color: AppColors.deepTeal,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Icon(Icons.check, color: AppColors.teal, size: 17),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'No warnings in this area',
                      maxLines: 2,
                      style: TextStyle(
                        color: AppColors.teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Updated 2:26 pm',
                style: TextStyle(color: AppColors.slate, fontSize: 11),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onAddAsWatchZone,
                  child: const Text('Add as watch zone'),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onViewNearby,
                  child: const Text('View nearby'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onNearMe;

  const _LocationSearchBar({
    required this.controller,
    required this.onChanged,
    required this.onNearMe,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search a suburb or town, e.g. Midland',
              hintStyle: const TextStyle(fontSize: 11),
              prefixIcon: const Icon(Icons.search, size: 18),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.grayGreen),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.grayGreen),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: onNearMe,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: const Text('Near me'),
        ),
      ],
    );
  }
}

class _WatchZoneSummary extends StatelessWidget {
  final WatchZone zone;

  const _WatchZoneSummary({required this.zone});

  @override
  Widget build(BuildContext context) {
    final hasWarning = zone.warningCount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  zone.name,
                  style: const TextStyle(
                    color: AppColors.deepTeal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  zone.address,
                  style: const TextStyle(color: AppColors.slate, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(
            hasWarning ? Icons.diamond : Icons.check,
            color: hasWarning ? AppColors.orange : AppColors.teal,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            hasWarning
                ? '${zone.warningCount} warning${zone.warningCount == 1 ? '' : 's'}'
                : 'No warnings',
            style: TextStyle(
              color: hasWarning ? AppColors.orange : AppColors.teal,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceResultCard extends StatelessWidget {
  final _PlaceResult place;
  final VoidCallback onTap;

  const _PlaceResultCard({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasWarning = place.status.contains('warning');
    final hasFireBan = place.status.contains('Fire ban');
    final statusColor = hasFireBan
        ? AppColors.orange
        : hasWarning
        ? AppColors.orange
        : AppColors.teal;
    final statusIcon = hasFireBan
        ? Icons.priority_high
        : hasWarning
        ? Icons.diamond
        : Icons.check;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFD4E0E0)),
          borderRadius: BorderRadius.circular(9),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: const TextStyle(
                          color: AppColors.deepTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        place.type,
                        style: const TextStyle(
                          color: AppColors.slate,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(statusIcon, color: statusColor, size: 13),
                const SizedBox(width: 3),
                Text(
                  place.status,
                  style: TextStyle(color: statusColor, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoWatchZonesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        'Add a watch zone to see alerts for places you care about.',
        style: TextStyle(color: AppColors.slate, fontSize: 12),
      ),
    );
  }
}

class _NoPlacesFound extends StatelessWidget {
  final String query;
  final VoidCallback onClear;

  const _NoPlacesFound({required this.query, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.search, color: AppColors.teal),
          const SizedBox(height: 8),
          Text(
            'No places found for $query',
            style: const TextStyle(
              color: AppColors.deepTeal,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Check the spelling or search a nearby suburb or town.',
            style: TextStyle(color: AppColors.slate, fontSize: 12),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onClear,
              child: const Text('Clear search'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.slate,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PlaceResult {
  final String name;
  final String type;
  final String status;

  const _PlaceResult(this.name, this.type, this.status);
}

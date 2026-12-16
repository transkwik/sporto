import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/providers/location_provider.dart';
import '../marketplace.dart';
import 'playground_browse_chrome.dart';

class MarketplaceFilters extends StatefulWidget {
  const MarketplaceFilters({
    super.key,
    required this.players,
    required this.initial,
  });
  final bool players;
  final BrowseFilters initial;
  @override
  State<MarketplaceFilters> createState() => _MarketplaceFiltersState();
}

class _MarketplaceFiltersState extends State<MarketplaceFilters> {
  late String city = widget.initial.city;
  late String radius = widget.initial.radius?.toString() ?? '';
  late bool nearby = widget.initial.origin != null;
  bool save = false;
  bool busy = false;
  String? error;

  Future<void> apply() async {
    final km = nearby ? double.tryParse(radius.trim()) : null;
    if (nearby &&
        radius.trim().isNotEmpty &&
        (km == null || !km.isFinite || km <= 0 || km > 20016)) {
      setState(
        () => error = 'Enter a radius greater than 0 and up to 20,016 km.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    Origin? origin;
    try {
      if (nearby) {
        final location = context.read<LocationProvider>();
        final position = await location.searchPosition();
        if (!mounted) return;
        if (!(position.latitude.abs() <= 90 &&
            position.longitude.abs() <= 180)) {
          throw const FormatException('Location unavailable.');
        }
        origin = (latitude: position.latitude, longitude: position.longitude);
        if (save) {
          final messenger = ScaffoldMessenger.of(context);
          // Searching uses the GPS result, independent of the optional profile update.
          unawaited(
            location.saveMarketplaceLocation(position).catchError((Object _) {
              if (messenger.mounted) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Nearby search applied. Could not save your profile location.',
                    ),
                  ),
                );
              }
            }),
          );
        }
      }
      if (mounted) {
        Navigator.pop(context, (
          city: widget.players ? city.trim() : '',
          origin: origin,
          radius: km,
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e is FormatException
              ? e.message
              : 'Location unavailable. Turn off nearby search to continue.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Theme(
        data: ThemeData.dark(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Search filters',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (widget.players)
              TextFormField(
                initialValue: city,
                enabled: !busy,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'City (optional)'),
                onChanged: (v) => city = v,
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: playgroundLime,
              title: const Text('Search near me'),
              value: nearby,
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      nearby = v;
                      error = null;
                    }),
            ),
            if (nearby) ...[
              TextFormField(
                initialValue: radius,
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Radius in km (optional)',
                ),
                onChanged: (v) => radius = v,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: save,
                onChanged: busy
                    ? null
                    : (v) => setState(() => save = v == true),
                title: const Text(
                  'Also save my current location to my profile',
                ),
              ),
            ],
            if (error != null)
              Text(
                error!,
                style: const TextStyle(color: AppColors.amberAccent),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.pop(context, noFilters),
                  child: const Text('Clear filters'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: playgroundLime,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: busy ? null : apply,
                  child: Text(busy ? 'Please wait…' : 'Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

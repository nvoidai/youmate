import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youmate/core/location/location_service.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/features/places/model/place.dart';
import 'package:youmate/features/places/controller/places_bloc.dart';
import 'package:youmate/features/ideas/controller/ideas_bloc.dart';
import 'package:youmate/features/ideas/controller/ideas_event.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, this.fromLocation});

  final Place place;
  final GeoPoint? fromLocation;

  String get distanceLabel {
    if (fromLocation == null) return 'Nearby';
    final meters = Geolocator.distanceBetween(
      fromLocation!.latitude,
      fromLocation!.longitude,
      place.latitude,
      place.longitude,
    );
    return meters >= 1000
        ? '${(meters / 1000).toStringAsFixed(1)} km away'
        : '${meters.round()} m away';
  }

  @override
  Widget build(BuildContext context) {
    final icon = place.primaryType?.contains('cafe') == true
        ? Icons.local_cafe_rounded
        : place.primaryType?.contains('park') == true
            ? Icons.park_rounded
            : Icons.restaurant_rounded;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PlaceDetailPage(place: place)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76,
                height: 82,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF312E81),
                      Color(0xFFD81B60),
                      Color(0xFFFF9A5C),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 34),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: YouMateColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.address.isEmpty
                          ? 'Address not provided by Google'
                          : place.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: YouMateColors.muted,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 5,
                      children: [
                        if (place.rating != null)
                          _meta(
                            Icons.star_rounded,
                            place.rating!.toStringAsFixed(1),
                            color: const Color(0xFFB67B12),
                          ),
                        _meta(Icons.near_me_rounded, distanceLabel),
                        _meta(Icons.payments_outlined, place.priceLabel),
                      ],
                    ),
                    if (place.openNow == true) ...[
                      const SizedBox(height: 7),
                      const Text(
                        'Open now',
                        style: TextStyle(
                          color: YouMateColors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _meta(
    IconData icon,
    String value, {
    Color color = YouMateColors.muted,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class PlaceDetailPage extends StatelessWidget {
  const PlaceDetailPage({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Venue detail'),
        actions: [
          IconButton(
            tooltip: 'Save place',
            onPressed: () => _savePlace(context),
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF312E81),
                  Color(0xFFD81B60),
                  Color(0xFFFF9A5C),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(Icons.local_cafe_rounded, color: Colors.white, size: 72),
            ),
          ),
          const SizedBox(height: 18),
          Text(place.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (place.rating != null)
                _detailTag(
                  Icons.star_rounded,
                  '${place.rating!.toStringAsFixed(1)} rating',
                ),
              _detailTag(Icons.payments_outlined, place.priceLabel),
              if (place.openNow == true)
                _detailTag(Icons.schedule_rounded, 'Open now', active: true),
            ],
          ),
          const SizedBox(height: 18),
          _infoCard(
            Icons.location_on_outlined,
            'Address',
            place.address.isEmpty ? 'Not provided' : place.address,
          ),
          if (place.websiteUri != null)
            _infoCard(Icons.language_rounded, 'Website', place.websiteUri!),
          const SizedBox(height: 12),
          const Text(
            'A good date starts with a place where both people feel comfortable. Check opening hours and venue details before travelling.',
            style: TextStyle(color: YouMateColors.muted, height: 1.45),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () => _openDirections(context),
            icon: const Icon(Icons.directions_rounded),
            label: const Text('Directions in Google Maps'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Table requests will be available after venue partner onboarding.',
                ),
              ),
            ),
            icon: const Icon(Icons.event_available_rounded),
            label: const Text('Request table'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Place data and opening hours are provided by Google. Confirm directly with the venue before making plans.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: YouMateColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _detailTag(IconData icon, String text, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: active ? YouMateColors.greenSoft : Colors.white,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: active ? YouMateColors.green : YouMateColors.navy,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? YouMateColors.green : YouMateColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: YouMateColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: YouMateColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _savePlace(BuildContext context) async {
    try {
      await context.read<PlacesBloc>().savePlace(place);
      context.read<IdeasBloc>().add(const IdeasLoadRequested());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Place saved to your YouMate account.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${place.latitude},${place.longitude}'
      '&destination_place_id=${place.id}',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }
}

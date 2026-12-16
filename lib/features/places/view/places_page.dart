import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:youmate/core/config/app_config.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/section_title.dart';
import 'package:youmate/features/places/model/place.dart';
import 'package:youmate/features/places/controller/places_bloc.dart';
import '../controller/places_event.dart';
import '../controller/places_state.dart';
import 'place_card.dart';

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key});
  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<PlacesBloc>().state.status == PlacesStatus.initial) {
        context.read<PlacesBloc>().add(const PlacesLoadRequested());
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Places', style: Theme.of(context).textTheme.headlineMedium)),
              BlocBuilder<PlacesBloc, PlacesState>(builder: (context, state) => IconButton.filledTonal(
                    onPressed: () => context.read<PlacesBloc>().add(const PlacesMapModeToggled()),
                    tooltip: state.mapMode ? 'List view' : 'Map view',
                    style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: YouMateColors.navy),
                    icon: Icon(state.mapMode ? Icons.list_rounded : Icons.map_outlined),
                  )),
            ]),
            const SizedBox(height: 3),
            const Text('Find a date-friendly place near you', style: TextStyle(color: YouMateColors.muted, fontSize: 13)),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => context.read<PlacesBloc>().add(PlacesSearchSubmitted(value)),
              decoration: InputDecoration(
                hintText: 'Search a café, area or landmark',
                prefixIcon: const Icon(Icons.search_rounded, color: YouMateColors.muted),
                suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward_rounded), onPressed: () => context.read<PlacesBloc>().add(PlacesSearchSubmitted(_searchController.text))),
              ),
            ),
            const SizedBox(height: 12),
            BlocBuilder<PlacesBloc, PlacesState>(builder: (context, state) => Column(children: [
              SizedBox(
                height: 40,
                child: ListView(scrollDirection: Axis.horizontal, children: PlaceCategory.values.map((category) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: state.category == category,
                    onSelected: (_) => context.read<PlacesBloc>().add(PlacesCategorySelected(category)),
                    selectedColor: YouMateColors.navy,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: state.category == category ? Colors.white : YouMateColors.muted),
                    side: BorderSide(color: state.category == category ? YouMateColors.navy : YouMateColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                  ),
                )).toList()),
              ),
              const SizedBox(height: 8),
              Row(children: [
                FilterChip(
                  selected: state.openNowOnly,
                  label: const Text('Open now'),
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  onSelected: (value) => context.read<PlacesBloc>().add(PlacesOpenNowToggled(value)),
                  selectedColor: YouMateColors.greenSoft,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: YouMateColors.border),
                  labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => _showRadiusPicker(context, state.radiusMeters),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.tune_rounded, size: 13, color: YouMateColors.muted),
                      const SizedBox(width: 5),
                      Text('${(state.radiusMeters / 1000).round()} km', style: const TextStyle(fontSize: 11, color: YouMateColors.muted, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
                const Spacer(),
                TextButton.icon(onPressed: () => context.read<PlacesBloc>().add(const PlacesLoadRequested()), icon: const Icon(Icons.refresh_rounded, size: 16), label: const Text('Refresh')),
              ]),
            ])),
            const SizedBox(height: 4),
            Expanded(child: BlocBuilder<PlacesBloc, PlacesState>(builder: (context, state) {
              if (state.status == PlacesStatus.initial || state.status == PlacesStatus.loading) {
                return const Center(child: CircularProgressIndicator(color: YouMateColors.primary));
              }
              if (state.status == PlacesStatus.failure) return _errorPanel(context, state.errorMessage ?? 'Something went wrong.');
              final places = state.visiblePlaces;
              if (state.mapMode) return _mapPanel(context, state, places);
              if (places.isEmpty) return _emptyPanel(state.openNowOnly ? 'No places marked open right now.' : 'No places found in this area.', 'Try another category or increase your search area.');
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SectionTitle('Places near you', action: '${places.length} found'),
                const SizedBox(height: 10),
                Expanded(child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: places.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => PlaceCard(
                    place: places[index],
                    fromLocation: state.location,
                  ),
                )),
              ]);
            })),
          ]),
        ),
      );

  Widget _mapPanel(BuildContext context, PlacesState state, List<Place> places) {
    if (state.location == null) return _emptyPanel('Location is needed for map results.', 'Allow location permission and refresh.');
    if (!AppConfig.mapsSdkConfigured) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.map_rounded, size: 46, color: YouMateColors.primary),
          const SizedBox(height: 12),
          const Text('Map preview is ready to connect', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 7),
          const Text('Add the native Google Maps SDK key in Android and iOS configuration, then set GOOGLE_MAPS_SDK_CONFIGURED=true.', textAlign: TextAlign.center, style: TextStyle(color: YouMateColors.muted, height: 1.4)),
          const SizedBox(height: 12),
          Text('${places.length} nearby places loaded from Google Places API', style: const TextStyle(color: YouMateColors.green, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 14),
          Expanded(child: ListView.separated(itemCount: places.length, separatorBuilder: (_, __) => const Divider(), itemBuilder: (_, i) => ListTile(dense: true, leading: const Icon(Icons.place, color: YouMateColors.primary), title: Text(places[i].name), subtitle: Text(places[i].address, maxLines: 1, overflow: TextOverflow.ellipsis), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlaceDetailPage(place: places[i], origin: state.location)))))),
        ]),
      );
    }
    final center = LatLng(state.location!.latitude, state.location!.longitude);
    final markers = places.map((place) => Marker(
      markerId: MarkerId(place.id),
      position: LatLng(place.latitude, place.longitude),
      infoWindow: InfoWindow(title: place.name, snippet: place.address),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlaceDetailPage(place: place, origin: state.location))),
    )).toSet();
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: center, zoom: 13.5),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: markers,
        compassEnabled: true,
        zoomControlsEnabled: false,
      ),
    );
  }


  void _showRadiusPicker(BuildContext context, double currentRadius) {
    var radiusKm = (currentRadius / 1000).clamp(1, 50).toDouble();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: YouMateColors.background,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Search distance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('Choose how far YouMate should look for date-friendly places.', style: TextStyle(color: YouMateColors.muted, fontSize: 12)),
              const SizedBox(height: 18),
              Row(children: [const Text('Radius', style: TextStyle(fontWeight: FontWeight.w700)), const Spacer(), Text('${radiusKm.round()} km', style: const TextStyle(color: YouMateColors.primary, fontWeight: FontWeight.w800))]),
              Slider(
                value: radiusKm,
                min: 1,
                max: 50,
                divisions: 49,
                activeColor: YouMateColors.primary,
                onChanged: (value) => setModalState(() => radiusKm = value),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.read<PlacesBloc>().add(PlacesRadiusChanged(radiusKm * 1000));
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Apply distance'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorPanel(BuildContext context, String message) => Center(child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.location_off_rounded, color: YouMateColors.primary, size: 42),
          const SizedBox(height: 12),
          const Text('Could not load nearby places', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: YouMateColors.muted, height: 1.4, fontSize: 12)),
          const SizedBox(height: 14),
          ElevatedButton.icon(onPressed: () => context.read<PlacesBloc>().add(const PlacesLoadRequested()), icon: const Icon(Icons.refresh), label: const Text('Try again')),
        ]),
      ));

  Widget _emptyPanel(String title, String subtitle) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.search_off_rounded, color: YouMateColors.muted, size: 42), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text(subtitle, style: const TextStyle(color: YouMateColors.muted, fontSize: 12))]));
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import '../controller/places_bloc.dart';
import '../controller/places_event.dart';
import '../controller/places_state.dart';

class SavedPlacesPage extends StatefulWidget {
  const SavedPlacesPage({super.key});

  @override
  State<SavedPlacesPage> createState() => _SavedPlacesPageState();
}

class _SavedPlacesPageState extends State<SavedPlacesPage> {
  @override
  void initState() {
    super.initState();
    context.read<PlacesBloc>().add(const PlacesSavedItemsRequested());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved places')),
    body: BlocBuilder<PlacesBloc, PlacesState>(
      builder: (context, state) {
        if (state.savedPlacesLoading) {
          return const Center(child: CircularProgressIndicator(color: YouMateColors.primary));
        }
        if (state.errorMessage != null && state.savedPlaces.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<PlacesBloc>().add(const PlacesSavedItemsRequested()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }
        if (state.savedPlaces.isEmpty) {
          return const Center(
            child: Text('You have not saved any places yet.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.savedPlaces.length,
          separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (context, index) {
            final place = state.savedPlaces[index];
            final name = (place['place_name'] ?? 'Saved place').toString();
            final address = (place['address'] ?? '').toString();
            final placeId = (place['google_place_id'] ?? '').toString();
            return Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: const Icon(Icons.place_rounded, color: YouMateColors.primary),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: address.isEmpty ? null : Text(address, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  tooltip: 'Remove saved place',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    try {
                      await context.read<PlacesBloc>().removeSavedPlace(placeId);
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
                        );
                      }
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/app_shell.dart';
import 'app/app_navigation_cubit.dart';
import 'core/location/location_service.dart';
import 'core/theme/app_theme.dart';
import 'features/discover/presentation/discover_cubit.dart';
import 'features/places/data/datasources/google_places_remote_data_source.dart';
import 'features/places/data/repositories/place_repository_impl.dart';
import 'features/places/presentation/bloc/places_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final placesRepository = PlaceRepositoryImpl(
    GooglePlacesRemoteDataSource(dio: Dio()),
  );
  runApp(YouMateApp(placesRepository: placesRepository));
}

class YouMateApp extends StatelessWidget {
  const YouMateApp({super.key, required this.placesRepository});

  final PlaceRepositoryImpl placesRepository;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AppNavigationCubit()),
      BlocProvider(create: (_) => DiscoverCubit()),
      BlocProvider(
        create: (_) => PlacesBloc(
          repository: placesRepository,
          locationService: LocationService(),
        ),
      ),
    ],
    child: MaterialApp(
      title: 'YouMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    ),
  );
}

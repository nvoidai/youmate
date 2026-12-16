import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/app_shell.dart';
import 'app/controller/app_navigation_bloc.dart';
import 'core/location/location_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controller/auth_bloc.dart';
import 'features/discover/controller/discover_bloc.dart';
import 'features/gifts/controller/gifts_bloc.dart';
import 'features/ideas/controller/ideas_bloc.dart';
import 'features/inbox/controller/inbox_bloc.dart';
import 'features/places/model/data_sources/google_places_remote_data_source.dart';
import 'features/places/model/place_repository_impl.dart';
import 'features/places/controller/places_bloc.dart';
import 'features/profile/controller/profile_bloc.dart';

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
      BlocProvider(create: (_) => AppNavigationBloc()),
      BlocProvider(create: (_) => AuthBloc()),
      BlocProvider(create: (_) => DiscoverBloc()),
      BlocProvider(create: (_) => GiftsBloc()),
      BlocProvider(create: (_) => IdeasBloc()),
      BlocProvider(create: (_) => InboxBloc()),
      BlocProvider(
        create: (_) => PlacesBloc(
          repository: placesRepository,
          locationService: LocationService(),
        ),
      ),
      BlocProvider(create: (_) => ProfileBloc()),
    ],
    child: MaterialApp(
      title: 'YouMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppShell(),
    ),
  );
}

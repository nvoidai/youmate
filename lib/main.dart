import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/app_shell.dart';
import 'app/controller/app_navigation_bloc.dart';
import 'core/location/location_service.dart';
import 'core/network/youmate_api.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controller/auth_bloc.dart';
import 'features/discover/controller/discover_bloc.dart';
import 'features/discover/controller/discover_event.dart';
import 'features/gifts/controller/gifts_bloc.dart';
import 'features/gifts/controller/gifts_event.dart';
import 'features/ideas/controller/ideas_bloc.dart';
import 'features/ideas/controller/ideas_event.dart';
import 'features/inbox/controller/inbox_bloc.dart';
import 'features/inbox/controller/inbox_event.dart';
import 'features/places/model/data_sources/google_places_remote_data_source.dart';
import 'features/places/model/place_repository_impl.dart';
import 'features/places/controller/places_bloc.dart';
import 'features/profile/controller/profile_bloc.dart';
import 'features/profile/controller/profile_event.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = YouMateApi();
  final placesRepository = PlaceRepositoryImpl(
    GooglePlacesRemoteDataSource(api: api),
  );
  runApp(YouMateApp(api: api, placesRepository: placesRepository));
}

class YouMateApp extends StatelessWidget {
  const YouMateApp({
    super.key,
    required this.api,
    required this.placesRepository,
  });

  final YouMateApi api;
  final PlaceRepositoryImpl placesRepository;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<YouMateApi>.value(value: api),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppNavigationBloc()),
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => DiscoverBloc(api: api)..add(const DiscoverLoadRequested())),
        BlocProvider(create: (_) => GiftsBloc(api: api)..add(const GiftsLoadRequested())),
        BlocProvider(create: (_) => IdeasBloc(api: api)..add(const IdeasLoadRequested())),
        BlocProvider(create: (_) => InboxBloc(api: api)..add(const InboxLoadRequested())),
        BlocProvider(
          create: (_) => PlacesBloc(
            repository: placesRepository,
            locationService: LocationService(),
          ),
        ),
        BlocProvider(create: (_) => ProfileBloc(api: api)..add(const ProfileLoadRequested())),
      ],
      child: MaterialApp(
        title: 'YouMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AppShell(),
      ),
    ),
  );
}

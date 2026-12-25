import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/auth_gate.dart';
import 'app/controller/app_navigation_bloc.dart';
import 'core/network/session_store.dart';
import 'core/network/youmate_api.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controller/auth_bloc.dart';
import 'features/places/model/place_repository_impl.dart';
import 'features/places/model/data_sources/google_places_remote_data_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessionStore = SessionStore();
  final api = YouMateApi(sessionStore: sessionStore);
  final initiallyAuthenticated = await sessionStore.hasSession;
  final placesRepository = PlaceRepositoryImpl(
    GooglePlacesRemoteDataSource(),
  );
  runApp(YouMateApp(
    api: api,
    placesRepository: placesRepository,
    initiallyAuthenticated: initiallyAuthenticated,
  ));
}

class YouMateApp extends StatelessWidget {
  const YouMateApp({
    super.key,
    required this.api,
    required this.placesRepository,
    required this.initiallyAuthenticated,
  });

  final YouMateApi api;
  final PlaceRepositoryImpl placesRepository;
  final bool initiallyAuthenticated;

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
    value: api,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppNavigationBloc()),
        BlocProvider(create: (_) => AuthBloc(
          api: api,
          initiallyAuthenticated: initiallyAuthenticated,
        )),
      ],
      child: MaterialApp(
        title: 'YouMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: AuthGate(
          api: api,
          placesRepository: placesRepository,
        ),
      ),
    ),
  );
}

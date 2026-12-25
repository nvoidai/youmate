import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'controller/app_navigation_bloc.dart';
import '../core/location/location_service.dart';
import '../core/network/youmate_api.dart';
import '../features/auth/controller/auth_bloc.dart';
import '../features/auth/controller/auth_state.dart';
import '../features/auth/view/auth_pages.dart';
import '../features/discover/controller/discover_bloc.dart';
import '../features/discover/controller/discover_event.dart';
import '../features/gifts/controller/gifts_bloc.dart';
import '../features/gifts/controller/gifts_event.dart';
import '../features/ideas/controller/ideas_bloc.dart';
import '../features/ideas/controller/ideas_event.dart';
import '../features/inbox/controller/inbox_bloc.dart';
import '../features/inbox/controller/inbox_event.dart';
import '../features/places/controller/places_bloc.dart';
import '../features/places/model/place_repository_impl.dart';
import '../features/profile/controller/profile_bloc.dart';
import '../features/profile/controller/profile_event.dart';
import 'app_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.api,
    required this.placesRepository,
  });

  final YouMateApi api;
  final PlaceRepositoryImpl placesRepository;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    buildWhen: (previous, current) =>
        previous.isAuthenticated != current.isAuthenticated,
    builder: (context, state) {
      if (!state.isAuthenticated) return const WelcomePage();

      // These providers exist only while a user is signed in. They are
      // disposed on logout, preventing one account's data from leaking into
      // the next account's in-memory state.
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AppNavigationBloc()),
          BlocProvider(create: (_) => DiscoverBloc(api: api)..add(const DiscoverLoadRequested())),
          BlocProvider(create: (_) => GiftsBloc(api: api)..add(const GiftsLoadRequested())),
          BlocProvider(create: (_) => IdeasBloc(api: api)..add(const IdeasLoadRequested())),
          BlocProvider(create: (_) => InboxBloc(api: api)..add(const InboxLoadRequested())),
          BlocProvider(
            create: (_) => PlacesBloc(
              api: api,
              repository: placesRepository,
              locationService: LocationService(),
            ),
          ),
          BlocProvider(create: (_) => ProfileBloc(api: api)..add(const ProfileLoadRequested())),
        ],
        child: const AppShell(),
      );
    },
  );
}

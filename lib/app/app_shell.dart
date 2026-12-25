import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/widgets/app_bottom_navigation.dart';
import 'package:youmate/features/discover/view/discover_page.dart';
import 'package:youmate/features/places/view/places_page.dart';
import 'package:youmate/features/ideas/view/ideas_page.dart';
import 'package:youmate/features/gifts/view/gifts_page.dart';
import 'package:youmate/features/inbox/view/inbox_page.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';
import 'package:youmate/features/ideas/controller/ideas_bloc.dart';
import 'package:youmate/features/ideas/controller/ideas_event.dart';
import 'package:youmate/features/gifts/controller/gifts_bloc.dart';
import 'package:youmate/features/gifts/controller/gifts_event.dart';
import 'controller/app_navigation_bloc.dart';
import 'controller/app_navigation_event.dart';
import 'controller/app_navigation_state.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _pages = [
    DiscoverPage(),
    PlacesPage(),
    IdeasPage(),
    GiftsPage(),
    InboxPage(),
  ];

  @override
  Widget build(BuildContext context) => BlocBuilder<AppNavigationBloc, AppNavigationState>(
        builder: (context, state) => Scaffold(
          body: IndexedStack(index: state.index, children: _pages),
          bottomNavigationBar: AppBottomNavigation(
            index: state.index,
            onSelect: (index) {
              context.read<AppNavigationBloc>().add(AppNavigationSelected(index));
              if (index == 2) {
                context.read<IdeasBloc>().add(const IdeasLoadRequested());
              } else if (index == 3) {
                context.read<GiftsBloc>().add(const GiftsLoadRequested());
              } else if (index == 4) {
                context.read<InboxBloc>().add(const InboxLoadRequested());
              }
            },
          ),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/widgets/app_bottom_navigation.dart';
import '../features/discover/presentation/discover_page.dart';
import '../features/places/presentation/pages/places_page.dart';
import '../features/ideas/presentation/ideas_page.dart';
import '../features/gifts/presentation/gifts_page.dart';
import '../features/inbox/presentation/inbox_page.dart';
import 'app_navigation_cubit.dart';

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
  Widget build(BuildContext context) => BlocBuilder<AppNavigationCubit, int>(
        builder: (context, index) => Scaffold(
          body: IndexedStack(index: index, children: _pages),
          bottomNavigationBar: AppBottomNavigation(
            index: index,
            onSelect: context.read<AppNavigationCubit>().select,
          ),
        ),
      );
}

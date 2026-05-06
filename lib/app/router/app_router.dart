import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:side_flow/features/auth/presentation/screens/index.dart';
import 'package:side_flow/features/tabs/presentation/screens/index.dart';

GoRouter createRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: AuthRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final status = authCubit.state.status;
      final isOnSplash = state.matchedLocation == '/splash';
      final isOnEnter = state.matchedLocation == '/enter';

      if (status == AuthStatus.initial || status == AuthStatus.checking) {
        return isOnSplash ? null : '/splash';
      }

      if (status == AuthStatus.unauthenticated ||
          status == AuthStatus.failure) {
        if (isOnSplash) {
          return '/enter';
        }

        return isOnEnter ? null : '/enter';
      }

      if (status == AuthStatus.authenticated && (isOnEnter || isOnSplash)) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            TabsScreen(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/community',
            builder: (context, state) => const CommunityScreen(),
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => CalendarScreen(
              openComposerOnStart: state.uri.queryParameters['create'] == '1',
            ),
          ),
          GoRoute(
            path: '/notes-space',
            builder: (context, state) => const NotesSpaceScreen(),
          ),
          GoRoute(
            path: '/todos',
            builder: (context, state) => const TodosScreen(),
          ),
          GoRoute(
            path: '/insights',
            builder: (context, state) => const InsightsScreen(),
          ),
          GoRoute(
            path: '/focus',
            builder: (context, state) => const FocusScreen(),
          ),
          GoRoute(
            path: '/planner',
            builder: (context, state) => const PlannerScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/widget-prompt',
        builder: (context, state) => const WidgetPromptScreen(),
      ),
      GoRoute(path: '/enter', builder: (context, state) => const EnterScreen()),
    ],
  );
}

class AuthRouterRefreshStream extends ChangeNotifier {
  AuthRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

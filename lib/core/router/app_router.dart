import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/capture/presentation/pages/capture_page.dart';
import '../../features/connect/presentation/pages/connect_page.dart';
import '../../features/connect/presentation/pages/connect_scan_page.dart';
import '../../features/map/presentation/pages/map_page.dart';
import '../../features/memories/presentation/pages/memories_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/shell/presentation/pages/main_shell.dart';
import '../../features/stories/domain/entities/story_entity.dart';
import '../../features/stories/presentation/pages/story_viewer_page.dart';
import '../../features/today/presentation/pages/today_page.dart';
import '../../features/wrapped/domain/repositories/wrapped_repository.dart';
import '../../features/wrapped/presentation/pages/wrapped_page.dart';
import '../widgets/brand_widgets.dart';

class AppRouter {
  AppRouter(this._authBloc);

  final AuthBloc _authBloc;
  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  late final GoRouter config = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: _AuthRefresh(_authBloc),
    redirect: (context, state) {
      final auth = _authBloc.state;
      final location = state.matchedLocation;
      final onSplash = location == '/';
      final onAuth = location.startsWith('/onboarding') || location.startsWith('/sign-in');

      if (auth is AuthInitial || auth is AuthLoading) {
        if (onSplash || onAuth) return null;
        return '/';
      }
      if (auth is AuthUnauthenticated || auth is AuthFailure) {
        if (onSplash || onAuth) return null;
        return '/onboarding';
      }
      if (auth is AuthAuthenticated) {
        if (onAuth) return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const BrandSplash()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInPage()),
      GoRoute(
        path: '/wrapped',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final period = state.uri.queryParameters['period'] == 'weekly'
              ? WrappedPeriod.weekly
              : WrappedPeriod.monthly;
          return CustomTransitionPage<void>(
            fullscreenDialog: true,
            child: WrappedPage(initialPeriod: period),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
      GoRoute(
        path: '/story-viewer',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final group = state.extra as StoryGroupEntity;
          final index = state.uri.queryParameters['index'];
          return CustomTransitionPage<void>(
            fullscreenDialog: true,
            opaque: false,
            transitionDuration: const Duration(milliseconds: 280),
            child: StoryViewerPage(
              group: group,
              initialIndex: index != null ? int.tryParse(index) ?? 0 : 0,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/today', builder: (_, __) => const TodayPage()),
          GoRoute(path: '/capture', builder: (_, __) => const CapturePage()),
          GoRoute(path: '/memories', builder: (_, __) => const MemoriesPage()),
          GoRoute(path: '/map', builder: (_, __) => const MapPage()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
          GoRoute(path: '/connect', builder: (_, __) => const ConnectPage()),
          GoRoute(path: '/connect/scan', builder: (_, __) => const ConnectScanPage()),
        ],
      ),
    ],
  );

  void refresh() => config.refresh();
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this._bloc) {
    _sub = _bloc.stream.listen((_) => notifyListeners());
  }

  final AuthBloc _bloc;
  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

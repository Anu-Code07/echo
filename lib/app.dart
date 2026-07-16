import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/theme/echo_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/capture/domain/repositories/capture_repository.dart';
import 'features/capture/presentation/bloc/capture_bloc.dart';
import 'features/feed/presentation/bloc/feed_bloc.dart';
import 'features/feed/presentation/bloc/profile_bloc.dart';
import 'features/stories/presentation/bloc/story_bloc.dart';

class EchoApp extends StatefulWidget {
  const EchoApp({super.key});

  @override
  State<EchoApp> createState() => _EchoAppState();
}

class _EchoAppState extends State<EchoApp> {
  AppRouter? _router;
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router ??= AppRouter(context.read<AuthBloc>());
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    if (router == null) {
      return const MaterialApp(
        home: Scaffold(
          backgroundColor: Color(0xFF050A2E),
          body: Center(child: CircularProgressIndicator(color: Colors.white54)),
        ),
      );
    }

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            router.refresh();
            if (state is AuthAuthenticated) {
              context.read<ProfileBloc>().add(const ProfileLoadRequested());
              context.read<FeedBloc>().add(const FeedLoadRequested());
              context.read<StoryBloc>().add(const StoryLoadRequested());
            }
          },
        ),
        BlocListener<CaptureBloc, CaptureState>(
          listenWhen: (prev, next) => next is CaptureUploadSettled,
          listener: (context, state) {
            if (state is! CaptureUploadSettled) return;

            if (state.destination == CaptureDestination.feed) {
              context.read<FeedBloc>().add(FeedOptimisticPostResolved(
                    localId: state.localId,
                    post: state.post,
                    errorMessage: state.errorMessage,
                  ));
            } else {
              context.read<StoryBloc>().add(StoryOptimisticResolved(
                    localId: state.localId,
                    story: state.story,
                    errorMessage: state.errorMessage,
                  ));
            }

            if (state.failed) {
              _scaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'Could not share. Please try again.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
      ],
      child: MaterialApp.router(
        title: 'Echo',
        debugShowCheckedModeBanner: false,
        theme: EchoTheme.light,
        scaffoldMessengerKey: _scaffoldMessengerKey,
        routerConfig: router.config,
      ),
    );
  }
}

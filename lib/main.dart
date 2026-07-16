import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/capture/data/repositories/capture_repository_impl.dart';
import 'features/capture/presentation/bloc/capture_bloc.dart';
import 'features/connect/data/repositories/connection_repository_impl.dart';
import 'features/connect/domain/repositories/connection_repository.dart';
import 'features/connect/presentation/bloc/connection_bloc.dart';
import 'features/feed/data/repositories/circle_repository_impl.dart';
import 'features/feed/data/repositories/post_repository_impl.dart';
import 'features/feed/data/repositories/profile_repository_impl.dart';
import 'features/feed/presentation/bloc/feed_bloc.dart';
import 'features/feed/presentation/bloc/profile_bloc.dart';
import 'features/stories/data/repositories/story_repository_impl.dart';
import 'features/stories/presentation/bloc/story_bloc.dart';
import 'features/map/data/repositories/map_repository_impl.dart';
import 'features/map/presentation/bloc/map_bloc.dart';
import 'features/memories/data/repositories/memory_repository_impl.dart';
import 'features/memories/presentation/bloc/memory_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  if (Env.isConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  final client = Env.isConfigured ? Supabase.instance.client : null;

  runApp(
    MultiRepositoryProvider(
      providers: [
        if (client != null) RepositoryProvider<AuthRepositoryImpl>(create: (_) => AuthRepositoryImpl(client)),
        if (client != null) RepositoryProvider<ProfileRepositoryImpl>(create: (_) => ProfileRepositoryImpl(client)),
        if (client != null) RepositoryProvider<PostRepositoryImpl>(create: (_) => PostRepositoryImpl(client)),
        if (client != null) RepositoryProvider<StoryRepositoryImpl>(create: (_) => StoryRepositoryImpl(client)),
        if (client != null) RepositoryProvider<ConnectionRepositoryImpl>(create: (_) => ConnectionRepositoryImpl(client)),
        if (client != null) RepositoryProvider<ConnectionRepository>(create: (ctx) => ctx.read<ConnectionRepositoryImpl>()),
        if (client != null) RepositoryProvider<CircleRepositoryImpl>(create: (_) => CircleRepositoryImpl(client)),
        if (client != null) RepositoryProvider<MemoryRepositoryImpl>(create: (_) => MemoryRepositoryImpl(client)),
        if (client != null) RepositoryProvider<MapRepositoryImpl>(create: (_) => MapRepositoryImpl(client)),
        if (client != null)
          RepositoryProvider<CaptureRepositoryImpl>(
            create: (ctx) => CaptureRepositoryImpl(
              ctx.read<PostRepositoryImpl>(),
              ctx.read<StoryRepositoryImpl>(),
            ),
          ),
      ],
      child: MultiBlocProvider(
        providers: [
          if (client != null)
            BlocProvider(
              create: (ctx) => AuthBloc(ctx.read<AuthRepositoryImpl>())..add(const AuthStarted()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => ProfileBloc(ctx.read<ProfileRepositoryImpl>())..add(const ProfileLoadRequested()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => StoryBloc(ctx.read<StoryRepositoryImpl>())..add(const StoryLoadRequested()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => ConnectionBloc(ctx.read<ConnectionRepositoryImpl>())..add(const ConnectionLoadRequested()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => FeedBloc(ctx.read<PostRepositoryImpl>(), ctx.read<CircleRepositoryImpl>()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => MemoryBloc(ctx.read<MemoryRepositoryImpl>()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => MapBloc(ctx.read<MapRepositoryImpl>()),
            ),
          if (client != null)
            BlocProvider(
              create: (ctx) => CaptureBloc(ctx.read<CaptureRepositoryImpl>()),
            ),
        ],
        child: const EchoApp(),
      ),
    ),
  );
}

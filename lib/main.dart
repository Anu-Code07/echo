import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/theme/echo_colors.dart';
import 'core/theme/echo_typography.dart';
import 'features/ai/data/repositories/ai_repository_impl.dart';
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
import 'features/wrapped/data/repositories/wrapped_repository_impl.dart';
import 'features/wrapped/domain/repositories/wrapped_repository.dart';
import 'features/wrapped/domain/usecases/compute_wrapped_stats.dart';
import 'features/wrapped/presentation/bloc/wrapped_bloc.dart';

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

  if (client == null) {
    runApp(const _SetupRequiredApp());
    return;
  }

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepositoryImpl>(create: (_) => AuthRepositoryImpl(client)),
        RepositoryProvider<ProfileRepositoryImpl>(create: (_) => ProfileRepositoryImpl(client)),
        RepositoryProvider<PostRepositoryImpl>(create: (_) => PostRepositoryImpl(client)),
        RepositoryProvider<StoryRepositoryImpl>(create: (_) => StoryRepositoryImpl(client)),
        RepositoryProvider<ConnectionRepositoryImpl>(create: (_) => ConnectionRepositoryImpl(client)),
        RepositoryProvider<ConnectionRepository>(create: (ctx) => ctx.read<ConnectionRepositoryImpl>()),
        RepositoryProvider<CircleRepositoryImpl>(create: (_) => CircleRepositoryImpl(client)),
        RepositoryProvider<MemoryRepositoryImpl>(create: (_) => MemoryRepositoryImpl(client)),
        RepositoryProvider<MapRepositoryImpl>(create: (_) => MapRepositoryImpl(client)),
        RepositoryProvider<AiRepositoryImpl>(create: (_) => AiRepositoryImpl(client)),
        RepositoryProvider<WrappedRepositoryImpl>(create: (_) => WrappedRepositoryImpl(client)),
        RepositoryProvider<WrappedRepository>(create: (ctx) => ctx.read<WrappedRepositoryImpl>()),
        RepositoryProvider<ComputeWrappedStatsUseCase>(create: (_) => const ComputeWrappedStatsUseCase()),
        RepositoryProvider<CaptureRepositoryImpl>(
          create: (ctx) => CaptureRepositoryImpl(
            ctx.read<PostRepositoryImpl>(),
            ctx.read<StoryRepositoryImpl>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => AuthBloc(ctx.read<AuthRepositoryImpl>())..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (ctx) => ProfileBloc(ctx.read<ProfileRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => StoryBloc(ctx.read<StoryRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => ConnectionBloc(ctx.read<ConnectionRepositoryImpl>())..add(const ConnectionLoadRequested()),
          ),
          BlocProvider(
            create: (ctx) => FeedBloc(ctx.read<PostRepositoryImpl>(), ctx.read<CircleRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => MemoryBloc(ctx.read<MemoryRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => MapBloc(ctx.read<MapRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => CaptureBloc(ctx.read<CaptureRepositoryImpl>()),
          ),
          BlocProvider(
            create: (ctx) => WrappedBloc(
              ctx.read<WrappedRepository>(),
              ctx.read<ComputeWrappedStatsUseCase>(),
            ),
          ),
        ],
        child: Builder(
          builder: (context) => EchoApp(authBloc: context.read<AuthBloc>()),
        ),
      ),
    ),
  );
}

class _SetupRequiredApp extends StatelessWidget {
  const _SetupRequiredApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: EchoColors.heroDeep,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Echo needs configuration',
                  style: EchoTypography.title(color: EchoColors.canvas),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Add your Supabase URL and publishable key to .env, then rebuild.',
                  style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.75)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

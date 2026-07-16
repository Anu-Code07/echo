import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/theme/echo_theme.dart';
import 'core/widgets/brand_widgets.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/feed/presentation/bloc/profile_bloc.dart';

class EchoApp extends StatefulWidget {
  const EchoApp({super.key});

  @override
  State<EchoApp> createState() => _EchoAppState();
}

class _EchoAppState extends State<EchoApp> {
  late final AppRouter _router = AppRouter(context.read<AuthBloc>());

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        _router.refresh();
        if (state is AuthAuthenticated) {
          context.read<ProfileBloc>().add(const ProfileLoadRequested());
        }
      },
      child: MaterialApp.router(
        title: 'Echo',
        debugShowCheckedModeBanner: false,
        theme: EchoTheme.light,
        routerConfig: _router.config,
        builder: (context, child) {
          if (child == null) return const BrandSplash();
          return child;
        },
      ),
    );
  }
}

import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_blobs.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_skeleton.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../stories/presentation/bloc/story_bloc.dart';
import '../../domain/entities/connection_entity.dart';
import '../../domain/repositories/connection_repository.dart';
import '../bloc/connection_bloc.dart';

class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});

  @override
  State<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectPage> {
  @override
  void initState() {
    super.initState();
    context.read<ConnectionBloc>().add(const ConnectionLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';

    return BlocListener<ConnectionBloc, ConnectionState>(
      listener: (context, state) {
        if (state is ConnectionConnected) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connected with ${state.connection.displayName}!'),
              backgroundColor: EchoColors.hero,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<FeedBloc>().add(const FeedLoadRequested());
          context.read<StoryBloc>().add(const StoryLoadRequested());
          context.read<ConnectionBloc>().add(const ConnectionLoadRequested());
        }
        if (state is ConnectionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: const Color(0xFFDC2626),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: EchoColors.soft,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(LucideIcons.arrowLeft, color: EchoColors.ink),
          ),
          title: Text('Connect', style: EchoTypography.title()),
        ),
        body: Stack(
          children: [
            const EchoBlobField(
              blobs: [
                EchoBlobSpec(color: Color(0x47FFE566), size: 110, top: -10, right: -20),
                EchoBlobSpec(color: Color(0x33FFB8D0), size: 80, top: 160, left: -35),
                EchoBlobSpec(color: Color(0x40C8F0A0), size: 65, bottom: 200, right: 8),
              ],
            ),
            SafeArea(
              child: BlocBuilder<ConnectionBloc, ConnectionState>(
                builder: (context, state) {
                  final connections = switch (state) {
                    ConnectionLoaded(:final connections) => connections,
                    ConnectionConnected(:final connections) => connections,
                    _ => <ConnectionEntity>[],
                  };

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 0, EchoSpacing.screenH, 120),
                    children: [
                      EchoCard(
                        tone: EchoTone.canvas,
                        child: Column(
                          children: [
                            const EchoText(
                              'Your QR code',
                              variant: EchoTextVariant.title,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: EchoSpacing.xs),
                            const EchoText(
                              'Friends scan this to connect — no search, no usernames.',
                              variant: EchoTextVariant.caption,
                              color: EchoColors.mute,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: EchoSpacing.lg),
                            Container(
                              padding: const EdgeInsets.all(EchoSpacing.md),
                              decoration: BoxDecoration(
                                color: EchoColors.canvas,
                                borderRadius: BorderRadius.circular(EchoRadii.lg),
                                boxShadow: EchoShadows.card,
                                border: Border.all(color: EchoColors.hero.withValues(alpha: 0.15), width: 2),
                              ),
                              child: QrImageView(
                                data: context.read<ConnectionRepository>().connectQrPayload(userId),
                                version: QrVersions.auto,
                                size: 220,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.circle,
                                  color: EchoColors.hero,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.circle,
                                  color: EchoColors.ink,
                                ),
                              ),
                            ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95), curve: EchoMotion.spring),
                            const SizedBox(height: EchoSpacing.lg),
                            EchoPressable(
                              onTap: () => context.push('/connect/scan'),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [EchoColors.hero, EchoColors.heroDark],
                                  ),
                                  borderRadius: BorderRadius.circular(EchoRadii.pill),
                                  boxShadow: EchoShadows.soft,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(LucideIcons.scanLine, color: EchoColors.canvas, size: 20),
                                    const SizedBox(width: 8),
                                    Text('Scan friend\'s QR code', style: EchoTypography.button(color: EchoColors.canvas)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                      const SizedBox(height: EchoSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const EchoText('Connected friends', variant: EchoTextVariant.caption, color: EchoColors.mute),
                          if (state is ConnectionLoaded && state.isRefreshing)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: EchoColors.hero),
                            ),
                        ],
                      ),
                      const SizedBox(height: EchoSpacing.sm),
                      if (state is ConnectionLoading)
                        const Padding(
                          padding: EdgeInsets.all(EchoSpacing.screenH),
                          child: EchoConnectListSkeleton(),
                        )
                      else if (connections.isEmpty)
                        EchoCard(
                          tone: EchoTone.mint,
                          child: Column(
                            children: [
                              const Icon(LucideIcons.users, size: 28, color: EchoColors.ink),
                              const SizedBox(height: EchoSpacing.sm),
                              const EchoText(
                                'No friends yet',
                                variant: EchoTextVariant.title,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: EchoSpacing.xs),
                              const EchoText(
                                'Meet in person and scan each other\'s QR code to see their feed here.',
                                variant: EchoTextVariant.body,
                                color: EchoColors.mute,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        ...connections.asMap().entries.map((entry) {
                          final connection = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: EchoSpacing.sm),
                            child: EchoCard(
                              tone: EchoTone.canvas,
                              child: Row(
                                children: [
                                  _FriendAvatar(avatarUrl: connection.avatarUrl),
                                  const SizedBox(width: EchoSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        EchoText(connection.displayName, variant: EchoTextVariant.title),
                                        EchoText('Feed unlocked', variant: EchoTextVariant.caption, color: EchoColors.mute),
                                      ],
                                    ),
                                  ),
                                  const Icon(LucideIcons.checkCircle2, color: EchoColors.hero, size: 20),
                                ],
                              ),
                            ).animate().fadeIn(delay: (entry.key * 60).ms),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({this.avatarUrl});

  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(EchoRadii.sm),
      child: SizedBox(
        width: 44,
        height: 44,
        child: hasAvatar
            ? Image.network(avatarUrl!, fit: BoxFit.cover)
            : const EchoMascot(variant: MascotVariant.icon, size: 44, rounded: true),
      ),
    );
  }
}

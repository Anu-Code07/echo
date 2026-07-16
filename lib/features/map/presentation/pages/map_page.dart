import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_brand_name.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_text.dart';
import '../bloc/map_bloc.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const MapLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.soft,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(EchoSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const EchoBrandName(size: BrandNameSize.compact),
                  EchoPressable(
                    onTap: () {
                      context.read<MapBloc>().add(const MapLoadRequested());
                      EchoMotion.tap();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(color: EchoColors.canvas, shape: BoxShape.circle),
                      child: const Icon(LucideIcons.refreshCw, size: 20),
                    ),
                  ),
                ],
              ).animate().fadeIn().slideY(begin: -0.1, end: 0),
              const EchoText('Map', variant: EchoTextVariant.display),
              const SizedBox(height: EchoSpacing.md),
              Expanded(
                child: BlocBuilder<MapBloc, MapState>(
                  builder: (context, state) {
                    final pins = switch (state) {
                      MapLoaded(:final pins) => pins,
                      _ => const [],
                    };
                    final center = pins.isNotEmpty
                        ? LatLng(pins.first.latitude, pins.first.longitude)
                        : const LatLng(15.548, 73.78);

                    return Container(
                      decoration: BoxDecoration(
                        color: EchoColors.mapSky,
                        borderRadius: BorderRadius.circular(EchoRadii.xl),
                      ),
                      padding: const EdgeInsets.all(EchoSpacing.md),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(EchoRadii.lg),
                        child: FlutterMap(
                          options: MapOptions(initialCenter: center, initialZoom: pins.isEmpty ? 4 : 11),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.anurag.echo',
                            ),
                            MarkerLayer(
                              markers: [
                                for (final pin in pins)
                                  Marker(
                                    point: LatLng(pin.latitude, pin.longitude),
                                    width: 48,
                                    height: 48,
                                    child: EchoPressable(
                                      onTap: () {
                                        EchoMotion.tap();
                                        if (pin.caption != null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(pin.caption!)),
                                          );
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: EchoColors.canvas,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: EchoColors.fab.withValues(alpha: 0.3), blurRadius: 12),
                                          ],
                                        ),
                                        child: const Icon(LucideIcons.mapPin, size: 18, color: EchoColors.fab),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: EchoSpacing.md),
              EchoCard(
                child: Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<MapBloc, MapState>(
                        builder: (context, state) {
                          final count = switch (state) {
                            MapLoaded(:final pins) => pins.length,
                            _ => 0,
                          };
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EchoText('$count memory pins', variant: EchoTextVariant.title),
                              const SizedBox(height: 4),
                              const EchoText(
                                'Feed posts with location show here. Allow location when prompted.',
                                variant: EchoTextVariant.body,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const Icon(LucideIcons.router, size: 22),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

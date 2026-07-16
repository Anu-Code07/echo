import 'package:equatable/equatable.dart';

class CircleEntity extends Equatable {
  const CircleEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slug,
    required this.createdAt,
    this.colorHex,
  });

  final String id;
  final String ownerId;
  final String name;
  final String slug;
  final String? colorHex;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, ownerId, name, slug, colorHex, createdAt];
}

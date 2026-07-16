import 'package:equatable/equatable.dart';

class AiContentEntity extends Equatable {
  const AiContentEntity({
    required this.id,
    required this.jobType,
    required this.title,
    required this.body,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String jobType;
  final String title;
  final String body;
  final String status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, jobType, title, body, status, createdAt];
}

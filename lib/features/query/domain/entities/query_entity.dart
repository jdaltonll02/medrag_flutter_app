import 'package:equatable/equatable.dart';

class QueryEntity extends Equatable {
  final String id;
  final String question;
  final String answer;
  final List<SourceEntity> sources;
  final DateTime createdAt;

  const QueryEntity({
    required this.id,
    required this.question,
    required this.answer,
    required this.sources,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, question, answer, sources, createdAt];
}

class SourceEntity extends Equatable {
  final String title;
  final String? url;
  final String? page;
  final double confidence;

  const SourceEntity({
    required this.title,
    this.url,
    this.page,
    required this.confidence,
  });

  @override
  List<Object?> get props => [title, url, page, confidence];
}

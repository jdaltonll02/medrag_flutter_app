import '../../domain/entities/query_entity.dart';

class QueryModel extends QueryEntity {
  const QueryModel({
    required super.id,
    required super.question,
    required super.answer,
    required super.sources,
    required super.createdAt,
  });

  factory QueryModel.fromJson(Map<String, dynamic> json) {
    return QueryModel(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
      sources: (json['sources'] as List<dynamic>)
          .map((e) => SourceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'sources': sources.map((e) => (e as SourceModel).toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class SourceModel extends SourceEntity {
  const SourceModel({
    required super.title,
    super.url,
    super.page,
    required super.confidence,
  });

  factory SourceModel.fromJson(Map<String, dynamic> json) {
    return SourceModel(
      title: json['title'] as String,
      url: json['url'] as String?,
      page: json['page'] as String?,
      confidence: (json['confidence'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'url': url,
      'page': page,
      'confidence': confidence,
    };
  }
}

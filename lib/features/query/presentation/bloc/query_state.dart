import 'package:equatable/equatable.dart';
import '../../domain/entities/query_entity.dart';

abstract class QueryState extends Equatable {
  const QueryState();

  @override
  List<Object?> get props => [];
}

class QueryInitial extends QueryState {}

class QueryLoading extends QueryState {}

class QueryLoaded extends QueryState {
  final List<Message> messages;

  const QueryLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

class QueryError extends QueryState {
  final String message;

  const QueryError(this.message);

  @override
  List<Object?> get props => [message];
}

class Message extends Equatable {
  final String text;
  final bool isUser;
  final List<SourceEntity>? sources;
  final DateTime timestamp;

  const Message({
    required this.text,
    required this.isUser,
    this.sources,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [text, isUser, sources, timestamp];
}

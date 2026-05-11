import 'package:equatable/equatable.dart';

abstract class QueryEvent extends Equatable {
  const QueryEvent();

  @override
  List<Object?> get props => [];
}

class QuerySubmitted extends QueryEvent {
  final String question;

  const QuerySubmitted(this.question);

  @override
  List<Object?> get props => [question];
}

class QueryCleared extends QueryEvent {}

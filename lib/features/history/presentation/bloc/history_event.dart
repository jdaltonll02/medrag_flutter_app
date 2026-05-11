import 'package:equatable/equatable.dart';

abstract class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

class HistoryFetched extends HistoryEvent {}

class HistorySearched extends HistoryEvent {
  final String query;

  const HistorySearched(this.query);

  @override
  List<Object?> get props => [query];
}

class QueryDeletedFromHistory extends HistoryEvent {
  final String id;

  const QueryDeletedFromHistory(this.id);

  @override
  List<Object?> get props => [id];
}

class AllHistoryCleared extends HistoryEvent {}

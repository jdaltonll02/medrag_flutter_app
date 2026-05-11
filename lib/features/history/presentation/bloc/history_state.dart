import 'package:equatable/equatable.dart';
import '../../../../features/query/domain/entities/query_entity.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<QueryEntity> queries;
  final String? searchQuery;

  const HistoryLoaded(this.queries, {this.searchQuery});

  @override
  List<Object?> get props => [queries, searchQuery];
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

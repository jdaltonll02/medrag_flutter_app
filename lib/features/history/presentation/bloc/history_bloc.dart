import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../query/domain/repositories/query_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final QueryRepository? repository;

  HistoryBloc({this.repository}) : super(HistoryInitial()) {
    on<HistoryFetched>(_onHistoryFetched);
    on<HistorySearched>(_onHistorySearched);
    on<QueryDeletedFromHistory>(_onQueryDeletedFromHistory);
    on<AllHistoryCleared>(_onAllHistoryCleared);
  }

  Future<void> _onHistoryFetched(
    HistoryFetched event,
    Emitter<HistoryState> emit,
  ) async {
    emit(HistoryLoading());
    if (repository == null) {
      emit(const HistoryError("History repository not initialized"));
      return;
    }

    final result = await repository!.getQueryHistory();
    result.fold(
      (failure) => emit(HistoryError(failure.message)),
      (queries) => emit(HistoryLoaded(queries)),
    );
  }

  Future<void> _onHistorySearched(
    HistorySearched event,
    Emitter<HistoryState> emit,
  ) async {
    if (state is HistoryLoaded) {
      final currentState = state as HistoryLoaded;
      final term = event.query.toLowerCase();
      
      // If we are searching, we usually want to filter the existing list or fetch from server
      // Here we filter the existing list for simplicity
      final filtered = currentState.queries.where((q) {
        return q.question.toLowerCase().contains(term) || 
               q.answer.toLowerCase().contains(term);
      }).toList();
      
      emit(HistoryLoaded(filtered, searchQuery: event.query));
    }
  }

  Future<void> _onQueryDeletedFromHistory(
    QueryDeletedFromHistory event,
    Emitter<HistoryState> emit,
  ) async {
    if (repository == null) return;
    
    final result = await repository!.deleteQuery(event.id);
    result.fold(
      (failure) => null, // Handle error if needed
      (_) => add(HistoryFetched()),
    );
  }

  Future<void> _onAllHistoryCleared(
    AllHistoryCleared event,
    Emitter<HistoryState> emit,
  ) async {
    if (repository == null) return;
    
    final result = await repository!.clearHistory();
    result.fold(
      (failure) => null,
      (_) => emit(const HistoryLoaded([])),
    );
  }
}

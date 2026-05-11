import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/query_repository.dart';
import 'query_event.dart';
import 'query_state.dart';

class QueryBloc extends Bloc<QueryEvent, QueryState> {
  final QueryRepository? repository;

  QueryBloc({this.repository}) : super(QueryInitial()) {
    on<QuerySubmitted>(_onQuerySubmitted);
    on<QueryCleared>(_onQueryCleared);
  }

  Future<void> _onQuerySubmitted(
    QuerySubmitted event,
    Emitter<QueryState> emit,
  ) async {
    final currentMessages = state is QueryLoaded 
        ? List<Message>.from((state as QueryLoaded).messages) 
        : <Message>[];

    // Add user message
    final userMessage = Message(
      text: event.question,
      isUser: true,
      timestamp: DateTime.now(),
    );
    
    emit(QueryLoaded([...currentMessages, userMessage]));
    
    // In a real app, I would emit a loading state or show typing indicator
    // Since I'm using a single stream of messages, I'll handle the "loading" 
    // by appending a typing indicator or just waiting for the result.
    
    if (repository == null) {
      emit(const QueryError("Query repository not initialized"));
      return;
    }

    final result = await repository!.submitQuery(event.question);

    result.fold(
      (failure) => emit(QueryError(failure.message)),
      (query) {
        final aiMessage = Message(
          text: query.answer,
          isUser: false,
          sources: query.sources,
          timestamp: query.createdAt,
        );
        emit(QueryLoaded([...currentMessages, userMessage, aiMessage]));
      },
    );
  }

  void _onQueryCleared(QueryCleared event, Emitter<QueryState> emit) {
    emit(QueryInitial());
  }
}

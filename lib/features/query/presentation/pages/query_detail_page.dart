import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';
import '../widgets/query_bubble.dart';
import '../widgets/answer_bubble.dart';

class QueryDetailPage extends StatelessWidget {
  final String queryId;

  const QueryDetailPage({super.key, required this.queryId});

  @override
  Widget build(BuildContext context) {
    // In a production app, we would fetch the specific query by ID
    // For this implementation, we'll assume it's part of the history or 
    // we fetch it from the repository.
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Query Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocBuilder<QueryBloc, QueryState>(
        builder: (context, state) {
          // Placeholder implementation: find the message in history
          // Real apps would use a dedicated FetchQueryById event
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      'Past query details for ID: $queryId',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to query page with this context
                      context.go('/query');
                    },
                    child: const Text('Ask Follow-up'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

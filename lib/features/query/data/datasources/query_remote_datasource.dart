import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/query_model.dart';

abstract class QueryRemoteDataSource {
  Future<QueryModel> submitQuery(String question);
  Future<List<QueryModel>> getQueryHistory();
  Future<void> deleteQuery(String id);
  Future<void> clearHistory();
}

class QueryRemoteDataSourceImpl implements QueryRemoteDataSource {
  final Dio dio;
  final Uuid _uuid = const Uuid();

  QueryRemoteDataSourceImpl({required this.dio});

  Map<String, dynamic> _buildRagRequest(String question) {
    // Placeholder request contract for backend RAG integration.
    // Replace/add fields based on your backend API requirements.
    return {
      'question': question,
      'sessionId': 'mobile-app-session',
      'topK': 5,
      'includeSources': true,
    };
  }

  QueryModel _parseRagResponse(Map<String, dynamic> data, String fallbackQuestion) {
    // Placeholder response parser for backend RAG integration.
    // Expected shape (example):
    // {
    //   "id": "...",
    //   "question": "...",
    //   "answer": "...",
    //   "sources": [{"title": "...", "url": "...", "page": "...", "confidence": 0.9}],
    //   "createdAt": "2026-05-12T00:00:00.000Z"
    // }
    return QueryModel.fromJson(data);
  }

  QueryModel _temporaryFallbackResponse(String question) {
    // Temporary fallback while backend is not connected yet.
    return QueryModel(
      id: _uuid.v4(),
      question: question,
      answer: 'RAG backend placeholder: connect your backend endpoint to return a generated answer for this query.',
      sources: const [
        SourceModel(
          title: 'Placeholder Source',
          url: null,
          page: null,
          confidence: 0.0,
        ),
      ],
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<QueryModel> submitQuery(String question) async {
    try {
      // Placeholder backend call: wire your RAG service here.
      final response = await dio.post(
        ApiConstants.query,
        data: _buildRagRequest(question),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          return _parseRagResponse(response.data as Map<String, dynamic>, question);
        }
        throw ServerException('Invalid response format from backend');
      } else {
        throw ServerException(response.data['message'] ?? 'Failed to get answer');
      }
    } on DioException {
      return _temporaryFallbackResponse(question);
    }
  }

  @override
  Future<List<QueryModel>> getQueryHistory() async {
    try {
      final response = await dio.get(ApiConstants.history);
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => QueryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(response.data['message'] ?? 'Failed to fetch history');
      }
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Failed to load history');
    }
  }

  @override
  Future<void> deleteQuery(String id) async {
    try {
      await dio.delete('${ApiConstants.history}/$id');
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Failed to delete query');
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      await dio.delete(ApiConstants.history);
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Failed to clear history');
    }
  }
}

import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../core/constants/firestore_collections.dart';
import '../models/ai_review_model.dart';
import '../models/answer_detail_model.dart';
import '../services/ai/llama_ai_review_service.dart';
import '../services/firebase/firestore_service.dart';

class AiReviewRepository {
  AiReviewRepository(this._firestoreService, this._llamaService);

  final FirestoreService _firestoreService;
  final LlamaAiReviewService _llamaService;

  Future<AiReviewModel?> generateAiReview({
    required String sessionId,
    required String answerId,
    AnswerDetailModel? answer,
  }) async {
    final currentAnswer =
        answer ?? await _getAnswer(sessionId: sessionId, answerId: answerId);
    if (currentAnswer == null) {
      throw const AiReviewRepositoryException('Answer not found.');
    }
    if (currentAnswer.isCorrect) {
      throw const AiReviewRepositoryException(
        'AI review is only available for wrong answers.',
      );
    }
    if (currentAnswer.aiReviewStatus == 'completed' &&
        currentAnswer.aiReview != null) {
      _log(
        'Returning cached AI review. sessionId=$sessionId, answerId=$answerId',
      );
      return currentAnswer.aiReview;
    }

    final path = _answerPath(sessionId: sessionId, answerId: answerId);
    _log('Marking AI review loading. path=$path');
    await _updateAnswer(path, {
      'ai_review_status': 'loading',
      'ai_review_error': null,
      'ai_review_updated_at': _firestoreService.serverTimestamp(),
    });

    try {
      final aiReview = await _llamaService.generateReview(currentAnswer);
      _log(
        'Saving AI review completed. path=$path, '
        'hasContent=${aiReview.hasContent}, '
        'errorLabels=${aiReview.errorLabels.length}',
      );
      await _updateAnswer(path, {
        'ai_review_status': 'completed',
        'ai_review': aiReview.toMap(),
        'ai_review_error': null,
        'ai_review_updated_at': _firestoreService.serverTimestamp(),
      });
      return aiReview;
    } catch (error) {
      final message = _shortError(error);
      _log('Saving AI review failed. path=$path, error=$message', error: error);
      await _updateAnswer(path, {
        'ai_review_status': 'failed',
        'ai_review_error': message,
        'ai_review_updated_at': _firestoreService.serverTimestamp(),
      });
      throw AiReviewRepositoryException(message, error);
    }
  }

  Future<AnswerDetailModel?> _getAnswer({
    required String sessionId,
    required String answerId,
  }) async {
    final data = await _firestoreService.getDocumentByPath(
      _answerPath(sessionId: sessionId, answerId: answerId),
    );
    if (data == null) return null;
    return AnswerDetailModel.fromFirestore(id: answerId, data: data);
  }

  Future<void> _updateAnswer(String path, Map<String, dynamic> data) {
    return _firestoreService.updateDocumentByPath(path: path, data: data);
  }

  String _answerPath({required String sessionId, required String answerId}) {
    return '${FirestoreCollections.sessions}/$sessionId/answers/$answerId';
  }

  String _shortError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    if (message.isEmpty) return 'Could not generate AI insight.';
    return message.length > 180 ? message.substring(0, 180) : message;
  }

  void _log(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: 'AiReviewRepository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

class AiReviewRepositoryException implements Exception {
  const AiReviewRepositoryException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

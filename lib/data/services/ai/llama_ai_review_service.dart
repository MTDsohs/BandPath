import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/dev_ai_config.dart';
import '../../models/ai_review_model.dart';
import '../../models/answer_detail_model.dart';

class LlamaAiReviewService {
  LlamaAiReviewService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<AiReviewModel> generateReview(AnswerDetailModel answer) async {
    final apiKey = DevAiConfig.groqApiKey.trim();
    _log(
      'Generating Llama review. '
      'model=${DevAiConfig.llamaModel}, '
      'apiKey=${_redactApiKey(apiKey)}, '
      'questionId=${answer.questionId}',
    );
    if (apiKey.isEmpty) {
      throw const LlamaAiReviewServiceException('Missing Groq API key.');
    }

    return _postLlama(_buildPrompt(answer), apiKey, useJsonMode: true);
  }

  Future<AiReviewModel> _postLlama(
    String prompt,
    String apiKey, {
    required bool useJsonMode,
  }) async {
    final uri = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final body = {
      'model': DevAiConfig.llamaModel,
      'messages': [
        {
          'role': 'system',
          'content':
              'You are an IELTS tutor inside the BandPath app. Return valid JSON only.',
        },
        {'role': 'user', 'content': prompt},
      ],
      'temperature': 0.2,
      if (useJsonMode) 'response_format': {'type': 'json_object'},
    };

    final response = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
    _log('Llama response status=${response.statusCode}.');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (useJsonMode && _looksLikeJsonModeError(response.body)) {
        _log(
          'Llama provider rejected JSON mode. Retrying without response_format. '
          'body=${_truncate(response.body)}',
        );
        return _postLlama(prompt, apiKey, useJsonMode: false);
      }
      _log(
        'Llama request failed. '
        'status=${response.statusCode}, body=${_truncate(response.body)}',
      );
      throw LlamaAiReviewServiceException(
        'Llama request failed (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final cleaned =
        _extractText(decoded)
            .replaceAll('```json', '')
            .replaceAll('```JSON', '')
            .replaceAll('```', '')
            .trim();

    try {
      return AiReviewModel.fromMap(jsonDecode(cleaned) as Map<String, dynamic>);
    } catch (error, stackTrace) {
      _log(
        'Llama returned invalid JSON. body=${_truncate(cleaned)}',
        error: error,
        stackTrace: stackTrace,
      );
      throw const LlamaAiReviewServiceException('Llama returned invalid JSON');
    }
  }

  String _buildPrompt(AnswerDetailModel answer) {
    final passageContext =
        (answer.passageContent?.trim().isNotEmpty ?? false)
            ? answer.passageContent!
            : answer.passageExcerpt ?? '';

    return '''You are an IELTS tutor inside the BandPath app.

Your job is to explain why the learner's answer is wrong.
Do not decide whether the answer is correct. The system already provides correctness.
Use only the provided passage, transcript, question, answer key, explanation, and clue mapping.
Do not invent facts outside the provided context.
Return valid JSON only.

Input:
- Skill: ${answer.skill ?? ''}
- Task type: ${answer.taskTypeId ?? ''}
- Question: ${answer.questionText}
- User answer: ${answer.userAnswer}
- Correct answer: ${answer.correctAnswer}
- Official explanation: ${answer.explanation}
- Existing clue mapping: ${answer.clueMapping}
- Passage title: ${answer.passageTitle ?? ''}
- Passage context: $passageContext
- Transcript excerpt: ${answer.transcriptExcerpt ?? ''}

Output JSON schema:
{
  "summary": string,
  "whyWrong": string,
  "errorLabels": [{"id": string, "name": string}],
  "clueMapping": {
    "questionPhrase": string,
    "passageEvidence": string,
    "explanation": string
  },
  "recommendedLessonIds": [string],
  "nextPracticeSuggestion": string
}''';
  }

  String _extractText(Map<String, dynamic> response) {
    final choices = response['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const LlamaAiReviewServiceException('Llama returned no content.');
    }
    final first = choices.first;
    final message = first is Map ? first['message'] : null;
    final text = message is Map ? message['content']?.toString() : null;
    if (text == null || text.trim().isEmpty) {
      throw const LlamaAiReviewServiceException(
        'Llama returned empty content.',
      );
    }
    return text;
  }

  bool _looksLikeJsonModeError(String body) {
    final normalized = body.toLowerCase();
    return normalized.contains('response_format') ||
        normalized.contains('json mode') ||
        normalized.contains('json_object');
  }

  void _log(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) {
      return;
    }
    developer.log(
      message,
      name: 'LlamaAiReviewService',
      error: error,
      stackTrace: stackTrace,
    );
  }

  String _redactApiKey(String apiKey) {
    if (apiKey.isEmpty) {
      return 'missing';
    }
    if (apiKey.length <= 8) {
      return 'configured(length=${apiKey.length})';
    }
    return '${apiKey.substring(0, 4)}...${apiKey.substring(apiKey.length - 4)}'
        '(length=${apiKey.length})';
  }

  String _truncate(String value, [int maxLength = 1200]) {
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength)}...<truncated>';
  }
}

class LlamaAiReviewServiceException implements Exception {
  const LlamaAiReviewServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

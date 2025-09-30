import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:notesmedia/features/course/models/topic_model.dart';
import 'package:notesmedia/utils/constants/api_constants.dart';
import 'package:flutter/foundation.dart';

class CourseService {
  static const String _baseUrl = APIConstants.tSecretAPIKey;


  Future<List<Topic>> fetchTopics(int courseId) async {
    final uri = Uri.parse('$_baseUrl/get_course_topics?course_id=$courseId');
    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final List<dynamic> topicData = data['data'];
          return topicData.map((json) => Topic.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load topics');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Could not connect to the server. Please check your connection.');
    }
  }

  Future<TopicDetails> fetchTopicDetails({
    required int courseId,
    required String topicNameId,
  }) async {
    final uri = Uri.parse(
        '$_baseUrl/get_topic_details?course_id=$courseId&topic_name_id=$topicNameId');
    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          return TopicDetails.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Failed to load topic details.');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Could not connect to the server. Please check your connection.');
    }
  }

  Future<String> getAiInsight({
    required String prompt,
    required String context,
    List<Map<String, String>> history = const [],
  }) async {
    final uri = Uri.parse('$_baseUrl/v1-ai');
    final headers = {'Content-Type': 'application/json'};

    // Limit context to prevent API overload
    final limitedContext = context.length > 4000
        ? context.substring(0, 4000) + '\n\n[Content truncated for better performance...]'
        : context;

    final fullPrompt = """
Based on the following context, please provide a helpful answer to the user's question.

--- CONTEXT ---
$limitedContext
--- END CONTEXT ---

User's Question: "$prompt"

Please provide a clear, concise, and helpful response.
""";

    final body = jsonEncode({
      'prompt': fullPrompt,
      'history': history,
    });

    if (kDebugMode) {
      print('=== AI API CALL ===');
      print('URL: $uri');
      print('Prompt Length: ${fullPrompt.length}');
      print('History Count: ${history.length}');
    }

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: body,
      ).timeout(
        const Duration(seconds: 25),
        onTimeout: () => throw Exception('Request timeout'),
      );

      if (kDebugMode) {
        print('=== AI API RESPONSE ===');
        print('Status: ${response.statusCode}');
        print('Response Length: ${response.body.length}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Handle different response formats
        if (data['response'] != null) {
          final responseText = data['response'].toString().trim();
          if (responseText.isNotEmpty) {
            return responseText;
          }
        } else if (data['message'] != null && data['status'] == 'success') {
          return data['message'].toString();
        } else if (data['data'] != null) {
          return data['data'].toString();
        }

        throw Exception('Empty response from AI service');
      } else {
        throw Exception('AI server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw Exception('Network error: Unable to connect to AI service');
    } on FormatException {
      throw Exception('Invalid response format from AI service');
    } catch (e) {
      if (kDebugMode) {
        print('=== AI API ERROR ===');
        print('Error: $e');
      }
      rethrow;
    }
  }
}
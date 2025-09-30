import 'package:flutter/foundation.dart';
import 'package:notesmedia/features/ai/models/chat_message.dart';
import 'package:notesmedia/features/course/services/course_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isThinking = false;
  final CourseService _courseService = CourseService();

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isThinking => _isThinking;

  /// IMPORTANT: Call this method whenever you start a chat for a new topic.
  /// This ensures that the chat history from a previous topic is cleared
  /// and a new session is started.
  void addWelcomeMessage() {
    // Clear previous messages to start a fresh session
    _messages.clear();
    _messages.add(const ChatMessage.ai(
      message: "Hello! How can I help you understand this topic better?",
    ));
    notifyListeners();
  }

  Future<void> sendMessage({
    required String text,
    required String context,
  }) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage.user(message: text);
    _messages.add(userMessage);
    _isThinking = true;
    notifyListeners();

    try {
      // Debug logging
      if (kDebugMode) {
        print('=== AI CHAT REQUEST ===');
        print('User Query: $text');
        print('Context Length: ${context.length}');
      }

      // The previous logic for creating a `history` object was causing an error
      // because the API likely doesn't expect that format.
      // Reverting to the old behavior of sending an empty history list.
      final aiResponse = await _courseService.getAiInsight(
        prompt: text,
        context: context.isEmpty ? 'No topic content available' : context,
        history: [], // Pass an empty list for history
      );

      if (kDebugMode) {
        print('=== AI CHAT SUCCESS ===');
        print('Response Length: ${aiResponse.length}');
      }

      _messages.add(ChatMessage.ai(message: aiResponse));
    } catch (e) {
      if (kDebugMode) {
        print('=== AI CHAT ERROR ===');
        print('Error: $e');
        print('Error Type: ${e.runtimeType}');
      }

      _messages.add(ChatMessage.ai(
        message: _getUserFriendlyError(e.toString()),
      ));
    } finally {
      _isThinking = false;
      notifyListeners();
    }
  }

  String _getUserFriendlyError(String error) {
    if (error.contains('timeout')) {
      return 'The AI is taking too long to respond. Please try again in a moment.';
    } else if (error.contains('500') || error.contains('server error')) {
      return 'AI service is temporarily unavailable. Please try again later.';
    } else if (error.contains('connection') || error.contains('network')) {
      return 'Please check your internet connection and try again.';
    } else {
      return 'Sorry, I couldn\'t process your request right now. Please try again.';
    }
  }

  void toggleLike(int index) {
    final msg = _messages[index];
    if (msg is AiChatMessage) {
      _messages[index] = msg.copyWith(
        liked: !msg.liked,
        disliked: false,
      );
      notifyListeners();
    }
  }

  void toggleDislike(int index) {
    final msg = _messages[index];
    if (msg is AiChatMessage) {
      _messages[index] = msg.copyWith(
        disliked: !msg.disliked,
        liked: false,
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    // When the provider is disposed (e.g., when the topic screen is closed),
    // clear the history to ensure no data leaks.
    _messages.clear();
    super.dispose();
  }
}
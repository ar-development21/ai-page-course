import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:notesmedia/features/ai/models/chat_message.dart';
import 'package:notesmedia/features/ai/providers/ai_provider.dart';
import 'package:notesmedia/features/ai/widgets/ai_app_bar.dart';
import 'package:notesmedia/features/ai/widgets/chat_bubble.dart';
import 'package:notesmedia/features/ai/widgets/chat_input_field.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';

class AIScreen extends StatelessWidget {
  const AIScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AiProvider(),
      child: const _AiScreenView(),
    );
  }
}

class _AiScreenView extends StatefulWidget {
  const _AiScreenView();

  @override
  State<_AiScreenView> createState() => _AiScreenViewState();
}

class _AiScreenViewState extends State<_AiScreenView> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final InAppReview _inAppReview = InAppReview.instance;

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _requestReview() async {
    // Add a small delay to prevent the review dialog from appearing too abruptly.
    await Future.delayed(const Duration(milliseconds: 500));
    if (await _inAppReview.isAvailable()) {
      _inAppReview.requestReview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);

    return Consumer<AiProvider>(
      builder: (context, provider, child) {
        if (provider.chatHistory.isNotEmpty) {
          _scrollToBottom();
        }
        if (provider.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
            provider.clearError();
          });
        }
        return Scaffold(
          backgroundColor: isDarkMode ? TColors.primaryBackground : TColors.white,
          extendBodyBehindAppBar: true,
          appBar: AIAppBar(
            saveChat: provider.saveHistory,
            onToggleSaveChat: provider.toggleSaveHistory,
          ),
          body: SafeArea( // Add SafeArea to avoid overlap with status bar
            child: Column(
              children: [
                Expanded(
                  child: provider.chatHistory.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(
                      top: 15,
                      bottom: 12,
                      left: 4,
                      right: 4,
                    ),
                    itemCount: provider.chatHistory.length,
                    itemBuilder: (context, index) {
                      final chatMessage = provider.chatHistory[index];
                      return ChatBubble(
                        chat: chatMessage,
                        index: index,
                        provider: provider,
                        useMarkdown: chatMessage is AiChatMessage,
                      );
                    },
                  ),
                ),
                ChatInputField(
                  controller: _chatController,
                  selectedImagePath: provider.selectedImagePath,
                  isWaitingForResponse: provider.isThinking,
                  onSendMessage: () {
                    if (_chatController.text.trim().isEmpty && provider.selectedImagePath == null) return;

                    // *** IN-APP REVIEW TRIGGER ***
                    // Check the number of user messages BEFORE sending the new one.
                    // We'll trigger the review after the user has sent their 3rd message.
                    final userMessageCount = provider.chatHistory.whereType<UserChatMessage>().length;
                    if (userMessageCount == 2) {
                      _requestReview();
                    }

                    provider.sendMessage(_chatController.text);
                    _chatController.clear();
                  },
                  onPickImage: (source) => provider.pickImage(source),
                  onClearImage: () => provider.setSelectedImage(null),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final isDarkMode = THelperFunctions.isDarkMode(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, size: 40, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              "Start a conversation with NotesMedia AI",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? TColors.textPrimary : TColors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Ask questions, get summaries, or upload an image to start.",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDarkMode ? TColors.textSecondary : TColors.textSubtle,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

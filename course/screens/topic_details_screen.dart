import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/features/ai/providers/chat_provider.dart';
import 'package:notesmedia/features/ai/screens/ai_chat_bottom_sheet.dart';
import 'package:notesmedia/features/course/models/topic_model.dart';
import 'package:notesmedia/features/course/services/course_service.dart';
import 'package:notesmedia/features/course/widgets/topic_details_content.dart';
import 'package:notesmedia/features/course/widgets/topic_details_header.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';

class TopicDetailsScreen extends StatefulWidget {
  final int courseId;
  final String topicNameId;
  final String topicName;

  const TopicDetailsScreen({
    super.key,
    required this.courseId,
    required this.topicNameId,
    required this.topicName,
  });

  @override
  State<TopicDetailsScreen> createState() => _TopicDetailsScreenState();
}

class _TopicDetailsScreenState extends State<TopicDetailsScreen> {
  late Future<TopicDetails> _topicDetailsFuture;
  final CourseService _apiService = CourseService();
  bool _isFullScreen = false;
  bool _isWelcomeMessageAdded = false;

  @override
  void initState() {
    super.initState();
    _fetchTopicDetails();
  }

  @override
  void dispose() {
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void _fetchTopicDetails() {
    setState(() {
      _topicDetailsFuture = _apiService.fetchTopicDetails(
        courseId: widget.courseId,
        topicNameId: widget.topicNameId,
      );
    });
  }

  /// FIXED: Single _showAiChat method with proper parameter handling
  void _showAiChat(String topicContent, BuildContext providerContext) {
    showModalBottomSheet(
      context: providerContext,
      isScrollControlled: true,
      backgroundColor: THelperFunctions.isDarkMode(providerContext)
          ? TColors.cardBackground
          : TColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return Consumer<ChatProvider>(
          builder: (context, chatProvider, _) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.8,
              child: AiChatBottomSheet(
                messages: chatProvider.messages,
                isThinking: chatProvider.isThinking,
                onSendMessage: (query) => chatProvider.sendMessage(
                  text: query,
                  context: topicContent, // FIXED: Pass topicContent directly
                ),
                context: topicContent, // FIXED: Pass the actual content
              ),
            );
          },
        );
      },
    );
  }

  void _toggleFullScreen() {
    setState(() => _isFullScreen = !_isFullScreen);
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final title = widget.topicName.isNotEmpty ? widget.topicName : 'Topic Details';

    return ChangeNotifierProvider(
      create: (_) {
        final chatProvider = ChatProvider();
        if (!_isWelcomeMessageAdded) {
          // FIXED: Don't call sendMessage here, just add welcome message directly
          chatProvider.addWelcomeMessage();
          _isWelcomeMessageAdded = true;
        }
        return chatProvider;
      },
      child: Builder(
        builder: (providerContext) {
          return Scaffold(
            backgroundColor: isDarkMode ? TColors.primaryBackground : TColors.white,
            body: FutureBuilder<TopicDetails>(
              future: _topicDetailsFuture,
              builder: (context, snapshot) {
                // FIXED: Extract content properly based on your model
                final String topicContent = snapshot.hasData
                    ? (snapshot.data!.currentTopic.textData?.isNotEmpty == true
                    ? snapshot.data!.currentTopic.textData!
                    : snapshot.data!.currentTopic.topic) // Fallback to topic name
                    : 'No content available';

                return Stack(
                  children: [
                    Column(
                      children: [
                        if (!_isFullScreen) TopicDetailsHeader(title: title),
                        Expanded(
                          child: RefreshIndicator(
                            color: TColors.primary,
                            backgroundColor: isDarkMode ? TColors.darkGrey : TColors.white,
                            onRefresh: () async => _fetchTopicDetails(),
                            child: _buildBody(snapshot, topicContent),
                          ),
                        ),
                      ],
                    ),
                    // FIXED: Only show FAB when data is loaded
                    if (snapshot.connectionState == ConnectionState.done &&
                        !snapshot.hasError &&
                        snapshot.data != null &&
                        !_isFullScreen)
                      Positioned(
                        bottom: 24,
                        right: 24,
                        child: FloatingActionButton(
                          backgroundColor: TColors.accent,
                          elevation: 6,
                          shape: const CircleBorder(),
                          onPressed: () => _showAiChat(topicContent, providerContext),
                          tooltip: 'Ask AI',
                          child: Icon(
                            Icons.auto_awesome,
                            color: TColors.textPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// FIXED: Updated _buildBody method with proper content extraction
  Widget _buildBody(AsyncSnapshot<TopicDetails> snapshot, String topicContent) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator(color: TColors.primary));
    }
    if (snapshot.hasError) {
      return _ErrorState(
        message: snapshot.error.toString(),
        onRetry: _fetchTopicDetails,
      );
    }
    if (!snapshot.hasData) {
      return const _EmptyState();
    }

    return TopicDetailsContent(
      topicDetails: snapshot.data!,
      isFullScreen: _isFullScreen,
      onToggleFullScreen: _toggleFullScreen,
      courseId: widget.courseId,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return Center(
      child: Text(
        'No content available.',
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: isDarkMode ? TColors.textSecondary : TColors.textSubtle,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: isDarkMode ? TColors.error : TColors.errorDark,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDarkMode ? TColors.error : TColors.errorDark,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: Icon(Icons.refresh, color: TColors.textPrimary),
              label: Text(
                'Retry',
                style: GoogleFonts.poppins(
                  color: TColors.textPrimary,
                  fontSize: 14,
                ),
              ),
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode ? TColors.error : TColors.errorDark,
                foregroundColor: TColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
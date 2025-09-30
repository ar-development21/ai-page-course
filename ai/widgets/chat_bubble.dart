import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:notesmedia/features/ai/models/chat_message.dart';
import 'package:notesmedia/features/ai/providers/ai_provider.dart';
import 'package:notesmedia/features/ai/widgets/thinking_dots.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage chat;
  final int index;
  final AiProvider provider;
  final bool useMarkdown;

  const ChatBubble({
    super.key,
    required this.chat,
    required this.index,
    required this.provider,
    this.useMarkdown = true,
  });

  Widget _renderMessage(String text, BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final textColor = isDarkMode ? TColors.textPrimary : TColors.black;

    final baseTextStyle = GoogleFonts.poppins(
      color: textColor,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

    if (useMarkdown) {
      return MarkdownBody(
        data: text,
        selectable: true,
        styleSheet: MarkdownStyleSheet(
          p: baseTextStyle,
          h1: baseTextStyle.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
          h2: baseTextStyle.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
          h3: baseTextStyle.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
          a: baseTextStyle.copyWith(
            color: TColors.primary,
            decoration: TextDecoration.underline,
          ),
        ),
        extensionSet: md.ExtensionSet.gitHubWeb,
        builders: {'latex': LatexElementBuilder(textStyle: baseTextStyle)},
        blockSyntaxes: [LatexBlockSyntax()],
        inlineSyntaxes: [LatexInlineSyntax()],
        onTapLink: (text, href, title) async {
          if (href != null) {
            await _handleUrlLaunch(context, href);
          }
        },
      );
    }
    return Text(text, style: baseTextStyle);
  }

  /// Handle URL launch with app-specific intent and fallback
  Future<void> _handleUrlLaunch(BuildContext context, String url) async {
    final uri = Uri.parse(url);

    // Define social media patterns
    const instagramPattern = 'instagram.com';
    const facebookPattern = 'facebook.com';

    try {
      bool launched = false;

      // Try launching with a chooser for social media apps
      if (uri.host.contains(instagramPattern) ||
          uri.host.contains(facebookPattern)) {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // For general websites, use platform default with chooser
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }

      if (!launched) {
        _showWebViewDialog(context, url);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening $url. Falling back to WebView.')),
      );
      _showWebViewDialog(context, url);
    }
  }

  /// Show WebView in a dialog as fallback
  void _showWebViewDialog(BuildContext context, String url) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.8,
              child: WebViewWidget(
                controller:
                    WebViewController()
                      ..setJavaScriptMode(JavaScriptMode.unrestricted)
                      ..loadRequest(Uri.parse(url))
                      ..setBackgroundColor(
                        THelperFunctions.isDarkMode(context)
                            ? TColors.cardBackground
                            : TColors.white,
                      ),
              ),
            ),
          ),
    );
  }

  /// Feedback popup for dislike
  Future<String?> _showFeedbackDialog(BuildContext context) async {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final TextEditingController controller = TextEditingController();
    final FocusNode focusNode = FocusNode();

    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            bool isButtonEnabled = controller.text.trim().isNotEmpty;

            void updateButtonState() {
              setState(() {
                isButtonEnabled = controller.text.trim().isNotEmpty;
              });
            }

            // Request focus when dialog opens
            WidgetsBinding.instance.addPostFrameCallback((_) {
              FocusScope.of(context).requestFocus(focusNode);
            });

            return AlertDialog(
              backgroundColor: isDarkMode ? TColors.cardBackground : TColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Provide Feedback',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? TColors.textPrimary : TColors.black,
                ),
              ),
              content: TextField(
                controller: controller,
                focusNode: focusNode,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDarkMode ? TColors.textPrimary : TColors.black,
                ),
                decoration: InputDecoration(
                  hintText: 'Why did you dislike this response?',
                  hintStyle: GoogleFonts.poppins(
                    color: isDarkMode ? TColors.textSecondary : TColors.textSubtle,
                    fontSize: 14,
                  ),
                ),
                maxLines: 3,
                onChanged: (value) {
                  updateButtonState();
                },
                buildCounter: (
                    context, {
                      int? currentLength,
                      int? maxLength,
                      bool? isFocused,
                    }) {
                  return null;
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, null),
                  style: TextButton.styleFrom(
                    foregroundColor: isDarkMode ? TColors.textPrimary : TColors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: ElevatedButton(
                    onPressed: isButtonEnabled
                        ? () => Navigator.pop(dialogContext, controller.text.trim())
                        : null, // Disable button if isButtonEnabled is false
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isButtonEnabled
                          ? TColors.primary // Active button color
                          : Colors.grey, // Disabled button color
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      'Submit',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isButtonEnabled
                            ? TColors.textPrimary // Active button color
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final isUser = chat is UserChatMessage;

    final aiBubbleColor = isDarkMode ? TColors.cardBackground : TColors.white;
    final userBubbleColor = TColors.primary;
    final shadowColor =
        isDarkMode
            ? TColors.grey.withOpacity(0.3)
            : Colors.black.withOpacity(0.1);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color:
              isUser
                  ? userBubbleColor
                  : useMarkdown
                  ? aiBubbleColor
                  : TColors.grey,
          borderRadius: BorderRadius.circular(18).copyWith(
            topLeft:
                isUser ? const Radius.circular(18) : const Radius.circular(4),
            topRight:
                isUser ? const Radius.circular(4) : const Radius.circular(18),
          ),
          boxShadow:
              useMarkdown
                  ? [
                    BoxShadow(
                      color: shadowColor,
                      spreadRadius: 1,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        child: chat.when(
          user:
              (message, imagePath) => Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (imagePath != null) ...[
                    GestureDetector(
                      onTap: () {
                        // Handle image tap if needed
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(imagePath),
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Container(
                                height: 150,
                                color:
                                    isDarkMode
                                        ? TColors.grey
                                        : TColors.greyLight,
                                child: Icon(
                                  Icons.image_not_supported,
                                  color:
                                      isDarkMode
                                          ? TColors.textSecondary
                                          : TColors.grey,
                                  size: 40,
                                ),
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      message,
                      style: GoogleFonts.poppins(
                        color: TColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),
                ],
              ),
          ai:
              (message, isThinking, liked, disliked) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isThinking)
                    useMarkdown
                        ? const ThinkingDots()
                        : LinearProgressIndicator(
                          backgroundColor:
                              isDarkMode ? TColors.grey : TColors.greyLight,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            TColors.primary,
                          ),
                        )
                  else
                    _renderMessage(message, context),
                  if (!isThinking)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              liked
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_alt_outlined,
                              size: 16,
                              color:
                                  liked
                                      ? TColors.success
                                      : TColors.textSecondary,
                            ),
                            onPressed:
                                (liked || disliked)
                                    ? null
                                    : () => provider.toggleLike(index),
                          ),
                          IconButton(
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              disliked
                                  ? Icons.thumb_down
                                  : Icons.thumb_down_alt_outlined,
                              size: 16,
                              color:
                                  disliked
                                      ? TColors.error
                                      : TColors.textSecondary,
                            ),
                            onPressed:
                                (liked || disliked)
                                    ? null
                                    : () async {
                                      final feedback =
                                          await _showFeedbackDialog(context);
                                      if (feedback != null &&
                                          feedback.trim().isNotEmpty) {
                                        provider.toggleDislike(
                                          index,
                                          feedbackText: feedback,
                                        );
                                      }
                                    },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
        ),
      ),
    );
  }
}

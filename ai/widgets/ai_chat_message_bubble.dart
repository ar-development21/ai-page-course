import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/features/ai/models/chat_message.dart';
import 'package:notesmedia/features/ai/providers/chat_provider.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';

class AiChatMessageBubble extends StatelessWidget {
  const AiChatMessageBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final isUser = message is UserChatMessage;
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? TColors.primary
              : isDarkMode
              ? TColors.cardBackground
              : TColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            isUser
                ? Text(
              message.message,
              style: GoogleFonts.poppins(
                color: TColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            )
                : MarkdownBody(
              data: message.message,
              extensionSet: md.ExtensionSet(
                md.ExtensionSet.gitHubFlavored.blockSyntaxes,
                [
                  md.EmojiSyntax(),
                  ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
                ],
              ),
              styleSheet: MarkdownStyleSheet(
                p: GoogleFonts.poppins(
                  color: isDarkMode ? TColors.textSecondary : TColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (message is AiChatMessage) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      (message as AiChatMessage).liked
                          ? Icons.thumb_up
                          : Icons.thumb_up_outlined,
                      color: (message as AiChatMessage).liked
                          ? TColors.accent
                          : TColors.grey,
                      size: 20,
                    ),
                    onPressed: () {
                      final index = chatProvider.messages.indexOf(message);
                      chatProvider.toggleLike(index);
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      (message as AiChatMessage).disliked
                          ? Icons.thumb_down
                          : Icons.thumb_down_outlined,
                      color: (message as AiChatMessage).disliked
                          ? TColors.accent
                          : TColors.grey,
                      size: 20,
                    ),
                    onPressed: () {
                      final index = chatProvider.messages.indexOf(message);
                      chatProvider.toggleDislike(index);
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
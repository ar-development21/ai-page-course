import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for SystemUiOverlayStyle
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';

class AIAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool saveChat;
  final VoidCallback onToggleSaveChat;

  const AIAppBar({
    super.key,
    required this.saveChat,
    required this.onToggleSaveChat,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final bubbleColor = isDarkMode
        ? TColors.textPrimary.withOpacity(0.1)
        : TColors.black.withOpacity(0.05);
    final borderColor = isDarkMode
        ? TColors.textPrimary.withOpacity(0.2)
        : TColors.black.withOpacity(0.1);
    final iconColor = isDarkMode ? TColors.textPrimary : TColors.black;

    // FIXED: Status bar icons/text always black for visibility on translucent background
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Dark icons/text (black)
        statusBarBrightness: Brightness.light, // Hint for light content (dark text/icons)
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode
                  ? TColors.primaryBackground.withOpacity(0.7)
                  : TColors.white.withOpacity(0.7),
              border: Border(
                bottom: BorderSide(
                  color: isDarkMode
                      ? TColors.borderPrimary.withOpacity(0.5)
                      : TColors.greyLight.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: Navigator.canPop(context)
                  ? Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 4, bottom: 4),
                child: BackButton(color: iconColor),
              )
                  : null,
              title: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFFFEDA75),
                          Color(0xFFFA7E1E),
                          Color(0xFFD62976),
                          Color(0xFF962FBF),
                          Color(0xFF4F5BD5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: const Icon(Icons.auto_awesome, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "NotesMedia Ai",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: iconColor,
                      ),
                    ),
                  ],
                ),
              ),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0, top: 4, bottom: 4),
                  child: Center(
                    child: GestureDetector(
                      onTap: onToggleSaveChat,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Icon(
                          saveChat ? Icons.bookmark_added : Icons.bookmark_add_outlined,
                          color: saveChat ? TColors.accent : iconColor,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
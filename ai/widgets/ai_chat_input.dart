import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';

class AiChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isThinking;

  const AiChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.isThinking,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: TextField(
        controller: controller,
        onSubmitted: (_) => onSend(),
        textInputAction: TextInputAction.send,
        style: GoogleFonts.poppins(
          color: isDarkMode ? TColors.textPrimary : TColors.black,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Ask a question...',
          hintStyle: GoogleFonts.poppins(
            color: isDarkMode ? TColors.white : TColors.textSubtle,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: isDarkMode ? TColors.darkGrey : TColors.light,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          suffixIcon: IconButton(
            icon: Icon(Icons.send, color: TColors.accent),
            onPressed: isThinking ? null : onSend,
          ),
        ),
      ),
    );
  }
}
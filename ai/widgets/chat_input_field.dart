import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';

class ChatInputField extends StatefulWidget {
  final TextEditingController controller;
  final String? selectedImagePath;
  final bool isWaitingForResponse;
  final VoidCallback onSendMessage;
  final Function(ImageSource) onPickImage;
  final VoidCallback onClearImage;

  const ChatInputField({
    super.key,
    required this.controller,
    this.selectedImagePath,
    required this.isWaitingForResponse,
    required this.onSendMessage,
    required this.onPickImage,
    required this.onClearImage,
  });

  @override
  _ChatInputFieldState createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  int? _maxLines; // Dynamic maxLines, initially null

  @override
  void initState() {
    super.initState();
    _maxLines = null; // Start with no line limit
    // Add listener to TextEditingController to monitor text changes
    widget.controller.addListener(_updateMaxLines);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateMaxLines);
    super.dispose();
  }

  void _updateMaxLines() {
    final text = widget.controller.text;
    // Count the number of lines by splitting on newline characters
    final lineCount = '\n'.allMatches(text).length + 1;
    // Define thresholds
    const maxLineLimit = 5; // Maximum lines before scrolling
    const maxCharLimit = 100; // Optional: character limit to trigger scrolling

    setState(() {
      if (lineCount > maxLineLimit || text.length > maxCharLimit) {
        _maxLines = maxLineLimit; // Set to fixed lines to enable scrolling
      } else {
        _maxLines = null; // Allow dynamic growth
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        8 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? TColors.cardBackground : TColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: TColors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.selectedImagePath != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8, right: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(widget.selectedImagePath!),
                      height: 50,
                      width: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: TColors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.image_not_supported,
                            color: TColors.grey,
                            size: 24,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Image attached',
                          style: GoogleFonts.poppins(
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color:
                                isDarkMode
                                    ? TColors.textSecondary.withOpacity(0.7)
                                    : TColors.textSubtle.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.selectedImagePath!.split('/').last,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color:
                                isDarkMode
                                    ? TColors.textSecondary.withOpacity(0.5)
                                    : TColors.textSubtle.withOpacity(0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.cancel, color: TColors.error, size: 20),
                    onPressed:
                        widget.isWaitingForResponse
                            ? null
                            : widget.onClearImage,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center, // Ensure vertical centering
            children: [
              IconButton(
                icon: Icon(
                  Icons.attach_file,
                  color: widget.isWaitingForResponse ? TColors.grey : TColors.accent,
                  size: 30,
                ),
                constraints: const BoxConstraints(), // Remove default constraints for tighter alignment
                padding: const EdgeInsets.all(8), // Consistent padding with send button
                onPressed: widget.isWaitingForResponse
                    ? null
                    : () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: THelperFunctions.isDarkMode(context)
                        ? TColors.cardBackground
                        : TColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    builder: (context) => Container(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.photo_library,
                              color: TColors.primary,
                            ),
                            title: Text(
                              'Gallery',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: THelperFunctions.isDarkMode(context)
                                    ? TColors.textPrimary
                                    : TColors.black,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickImage(ImageSource.gallery);
                            },
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.camera_alt,
                              color: TColors.primary,
                            ),
                            title: Text(
                              'Camera',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: THelperFunctions.isDarkMode(context)
                                    ? TColors.textPrimary
                                    : TColors.black,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              widget.onPickImage(ImageSource.camera);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: SingleChildScrollView(
                    reverse: true,
                    child: TextField(
                      controller: widget.controller,
                      enabled: !widget.isWaitingForResponse,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: THelperFunctions.isDarkMode(context)
                            ? TColors.textPrimary
                            : TColors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.isWaitingForResponse
                            ? 'Waiting for response...'
                            : 'Type a message...',
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          color: THelperFunctions.isDarkMode(context)
                              ? TColors.textSecondary.withOpacity(0.7)
                              : TColors.textSubtle.withOpacity(0.7),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                      maxLines: _maxLines,
                      textInputAction: TextInputAction.newline,
                      onSubmitted:
                      widget.isWaitingForResponse ? null : (_) => widget.onSendMessage(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                decoration: BoxDecoration(
                  color: TColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: Icon(
                    widget.isWaitingForResponse ? Icons.hourglass_empty : Icons.send,
                    color: TColors.textPrimary,
                    size: 20,
                  ),
                  onPressed: widget.isWaitingForResponse ? null : widget.onSendMessage,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                  style: IconButton.styleFrom(
                    backgroundColor: TColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

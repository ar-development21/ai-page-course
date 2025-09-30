import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/features/course/models/topic_model.dart';
import 'package:notesmedia/features/course/screens/topic_details_screen.dart';
import 'package:notesmedia/features/course/widgets/action_button.dart';
import 'package:notesmedia/features/course/widgets/nav_button.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';
import 'package:notesmedia/features/library/providers/library_provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TopicDetailsContent extends StatelessWidget {
  final TopicDetails topicDetails;
  final bool isFullScreen;
  final VoidCallback onToggleFullScreen;
  final int courseId;

  const TopicDetailsContent({
    super.key,
    required this.topicDetails,
    required this.isFullScreen,
    required this.onToggleFullScreen,
    required this.courseId,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final currentTopic = topicDetails.currentTopic;
    final topicContent = currentTopic.textData?.trim() ?? '';
    final topicName = currentTopic.topic;
    final previousTopics = topicDetails.previousTopics;
    final nextTopics = topicDetails.nextTopics;

    if (topicContent.isEmpty) {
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

    return GestureDetector(
      onDoubleTap: onToggleFullScreen,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: isFullScreen
                ? EdgeInsets.zero
                : const EdgeInsets.fromLTRB(16, 16, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isFullScreen)
                  Row(
                    children: [
                      Expanded(
                        child: ActionButton(
                          icon: Icons.download_for_offline_outlined,
                          label: 'Save Offline',
                          onTap: () =>
                              _saveToCache(context, topicContent, topicName),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ActionButton(
                          icon: Icons.check_circle_outline,
                          label: 'Mark Done',
                          onTap: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Marked as Completed',
                                    style: TextStyle(
                                      color: isDarkMode
                                          ? TColors.textPrimary
                                          : TColors.black,
                                    ),
                                  ),
                                  backgroundColor:
                                  isDarkMode ? TColors.darkGrey : TColors.white,
                                ),
                              ),
                          isPrimary: false,
                        ),
                      ),
                    ],
                  ),
                if (!isFullScreen) const SizedBox(height: 20),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: isFullScreen
                      ? const EdgeInsets.symmetric(
                      vertical: 40, horizontal: 16)
                      : const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: isDarkMode ? TColors.cardBackground : TColors.white,
                    borderRadius: BorderRadius.circular(isFullScreen ? 0 : 12),
                    border: isFullScreen
                        ? null
                        : Border.all(
                      color: TColors.borderPrimary.withOpacity(0.3),
                    ),
                  ),
                  child: Stack(
                    children: [
                      HtmlWidget(
                        _styledHtml(topicContent, isDarkMode),
                        textStyle: GoogleFonts.poppins(
                          fontSize: 15,
                          height: 1.7,
                          color: isDarkMode
                              ? TColors.textSecondary
                              : TColors.textSubtle,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton(
                          icon: Icon(
                            isFullScreen
                                ? Icons.fullscreen_exit
                                : Icons.fullscreen,
                            color: TColors.primary,
                          ),
                          onPressed: onToggleFullScreen,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isFullScreen) const SizedBox(height: 24),
                if (!isFullScreen)
                  Row(
                    children: [
                      if (previousTopics.isNotEmpty)
                        Expanded(
                          child: NavButton(
                            label: 'Previous',
                            icon: Icons.arrow_back,
                            onTap: () =>
                                _navigateTo(context, previousTopics.first),
                          ),
                        ),
                      if (previousTopics.isNotEmpty && nextTopics.isNotEmpty)
                        const SizedBox(width: 12),
                      if (nextTopics.isNotEmpty)
                        Expanded(
                          child: NavButton(
                            label: 'Next',
                            icon: Icons.arrow_forward,
                            primary: true,
                            onTap: () => _navigateTo(context, nextTopics.first),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, TopicInfo topic) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TopicDetailsScreen(
          courseId: courseId,
          topicNameId: topic.topicNameId,
          topicName: topic.topic,
        ),
      ),
    );
  }


  Future<void> _saveToCache(
      BuildContext context, String html, String topicName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'cached_topic_${topicDetails.currentTopic.topicNameId}';
      final data = {
        'topicName': topicName,
        'topicNameId': topicDetails.currentTopic.topicNameId,
        'courseId': courseId,
        'htmlContent': _styledHtml(html, THelperFunctions.isDarkMode(context)),
        'savedAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(key, jsonEncode(data));

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '"$topicName" saved for offline access',
            style: TextStyle(
              color: THelperFunctions.isDarkMode(context)
                  ? TColors.textPrimary
                  : TColors.black,
            ),
          ),
          backgroundColor: THelperFunctions.isDarkMode(context)
              ? TColors.darkGrey
              : TColors.white,
        ),
      );
      Provider.of<LibraryProvider>(context, listen: false).triggerRefresh();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save content: $e',
            style: TextStyle(
              color: THelperFunctions.isDarkMode(context)
                  ? TColors.textPrimary
                  : TColors.black,
            ),
          ),
          backgroundColor: THelperFunctions.isDarkMode(context)
              ? TColors.darkGrey
              : TColors.white,
        ),
      );
    }
  }

  String _styledHtml(String rawHtml, bool isDarkMode) {
    final textColor = _colorToHex(isDarkMode ? TColors.textPrimary : TColors.black);
    final bgColor = _colorToHex(isDarkMode ? TColors.cardBackground : TColors.white);
    final tableHeaderBg = _colorToHex(isDarkMode ? TColors.darkGrey : TColors.greyLight);
    final tableHeaderText = _colorToHex(isDarkMode ? TColors.textPrimary : TColors.black);
    final codeBg = _colorToHex(isDarkMode ? TColors.darkGrey : TColors.greyLight);
    final borderColor = _colorToHex(isDarkMode ? TColors.borderPrimary : TColors.grey);
    final tableCellBg = _colorToHex(isDarkMode ? TColors.cardBackground : TColors.white);

    final customCss = '''
    <style>
      body, html, div, p, span, li, td, th, h1, h2, h3 {
        background-color: $bgColor !important;
        color: $textColor !important;
        font-family: 'Roboto', 'Noto Sans Devanagari', sans-serif !important;
        line-height: 1.4 !important;
        word-break: break-word;
      }
      p { margin: 0.3em 0 !important; }
      span { display: inline-block; line-height: 1.4 !important; }
      ul, ol { margin: 0.3em 0 !important; padding-left: 1.2em !important; }
      li { margin-bottom: 0.2em !important; }
      h1, h2, h3 { margin: 0.6em 0 0.3em !important; font-weight: 600; }
      
      /* Table specific styles */
      table.MsoNormalTable {
        border-collapse: collapse !important;
        width: 100% !important;
        margin: 1em 0 !important;
        border: none !important;
        background-color: $tableCellBg !important;
      }
      
      table.MsoNormalTable td, 
      table.MsoNormalTable th {
        border: 2px solid $borderColor !important;
        padding: 12px 16px !important;
        vertical-align: middle !important;
        background-color: $tableCellBg !important;
        text-align: center !important;
        height: 45px !important;
        font-size: 14px !important;
        line-height: 1.3 !important;
      }
      
      /* Header row specific styling */
      table.MsoNormalTable tr:first-child td,
      table.MsoNormalTable tr:first-child th {
        background: $tableHeaderBg !important;
        color: $tableHeaderText !important;
        font-weight: 700 !important;
        font-size: 15px !important;
        border: 2px solid $borderColor !important;
      }
      
      /* Regular data cells */
      table.MsoNormalTable tr:not(:first-child) td {
        background: $tableCellBg !important;
        color: $textColor !important;
        font-weight: 500 !important;
        border: 2px solid $borderColor !important;
      }
      
      /* Remove any existing inline styles that might interfere */
      table.MsoNormalTable td[style*="background"],
      table.MsoNormalTable th[style*="background"] {
        background: inherit !important;
      }
      
      /* Ensure consistent spacing and borders */
      table.MsoNormalTable tr {
        border: none !important;
      }
      
      table.MsoNormalTable td:first-child {
        border-left: 2px solid $borderColor !important;
      }
      
      table.MsoNormalTable td:last-child {
        border-right: 2px solid $borderColor !important;
      }
      
      img { max-width: 100%; height: auto; border-radius: 6px; }
      code, pre { 
        background: $codeBg !important; 
        color: $textColor !important; 
        padding: 6px 10px; 
        border-radius: 5px; 
        white-space: pre-wrap; 
        word-break: break-word; 
        font-family: 'Courier New', Courier, monospace; 
      }
      a { color: ${isDarkMode ? '#4DA6FF' : '#0066CC'} !important; text-decoration: underline; }
      
      /* Clean up font and color inline styles */
      span[lang="HI"], span[style*="font-family"] {
        font-family: 'Noto Sans Devanagari', 'Roboto', sans-serif !important;
        color: $textColor !important;
      }
    </style>
  ''';

    // Enhanced HTML cleaning for better table rendering
    rawHtml = rawHtml
        .replaceAll(RegExp(r'line-height\s*:\s*\d+px;?'), '') // Remove line-height
        .replaceAll(RegExp(r'color\s*:\s*rgb\([^)]+\);?'), '') // Remove rgb colors
        .replaceAll(RegExp(r'color\s*=\s*\"?#?[a-zA-Z0-9]+\"?'), '') // Remove color attributes
        .replaceAll(RegExp(r'<font[^>]*>', caseSensitive: false), '<span>') // Convert font to span
        .replaceAll(RegExp(r'</font>', caseSensitive: false), '</span>')
        .replaceAll(RegExp(r'mso-.*?:.*?!important;?', multiLine: true), '') // Remove MS Office styles
        .replaceAll(RegExp(r'border-left:none', multiLine: true), '')
        .replaceAll(RegExp(r'border-top:none', multiLine: true), '')
        .replaceAll(RegExp(r'height:\s*\d+\.?\d*pt', multiLine: true), 'height: 45px')
        .replaceAll(RegExp(r'padding:\s*1\.5pt\s*2\.25pt', multiLine: true), 'padding: 12px 16px')
        .replaceAll(RegExp(r'width:\s*512', multiLine: true), 'width: 100%')
        .replaceAll(RegExp(r'cellspacing="0"', multiLine: true), 'cellspacing="0" cellpadding="0"')
        .replaceAll(RegExp(r'background:#D9D9D9', multiLine: true), '') // Remove old background
        .replaceAll(RegExp(r'align="center"', multiLine: true), 'style="text-align: center;"');

    if (rawHtml.contains("<html") && rawHtml.contains("<head")) {
      return rawHtml.replaceFirstMapped(
        RegExp(r"<head[^>]*>"),
            (match) => "${match.group(0)}$customCss",
      );
    }

    return "$customCss$rawHtml";
  }

  /// Helper to convert Flutter Color to Hex
  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2)}';
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/common/widgets_login_signup/app_bar/app_bar.dart';
import 'package:notesmedia/features/course/providers/course_topics_provider.dart';
import 'package:notesmedia/features/course/widgets/topic_list_item.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';

class CourseTopicsScreen extends StatefulWidget {
  final int courseId;
  final String courseName;

  const CourseTopicsScreen({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  State<CourseTopicsScreen> createState() => _CourseTopicsScreenState();
}

class _CourseTopicsScreenState extends State<CourseTopicsScreen> {
  @override
  void initState() {
    super.initState();
    // Remove Provider.of call from initState to avoid accessing provider too early
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return ChangeNotifierProvider(
      create: (_) => CourseTopicsProvider()..fetchTopics(widget.courseId),
      child: Scaffold(
        appBar: TAppBar(title: widget.courseName,),
        backgroundColor: isDarkMode ? TColors.primaryBackground : TColors.white,
        body: Column(
          children: [
            Expanded(
              child: Consumer<CourseTopicsProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return Center(
                      child: CircularProgressIndicator(color: TColors.accent),
                    );
                  }
                  if (provider.errorMessage != null) {
                    return _buildErrorState(provider);
                  }
                  if (provider.topics.isEmpty) {
                    return _buildEmptyState();
                  }
                  return RefreshIndicator(
                    onRefresh: () => provider.fetchTopics(widget.courseId),
                    color: TColors.accent,
                    backgroundColor: isDarkMode ? TColors.cardBackground : TColors.white,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      itemCount: provider.topics.length,
                      itemBuilder: (context, index) {
                        final topic = provider.topics[index];
                        return TopicListItem(
                          topic: topic,
                          courseId: widget.courseId,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(CourseTopicsProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: TColors.error, size: 48),
          const SizedBox(height: 10),
          Text(
            'Unable to load topics.\nPlease check your connection.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: TColors.error,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => provider.fetchTopics(widget.courseId),
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.buttonPrimary,
              foregroundColor: TColors.textPrimary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                color: TColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.topic_outlined,
            size: 50,
            color: isDarkMode ? TColors.textSecondary : TColors.textSubtle,
          ),
          const SizedBox(height: 10),
          Text(
            'No topics available for this course.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? TColors.textSecondary : TColors.textSubtle,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
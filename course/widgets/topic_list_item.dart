import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:notesmedia/features/course/models/topic_model.dart';
import 'package:notesmedia/features/course/providers/course_topics_provider.dart';
import 'package:notesmedia/features/course/screens/topic_details_screen.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';
import 'package:provider/provider.dart';

class TopicListItem extends StatelessWidget {
  final Topic topic;
  final int courseId;

  const TopicListItem({
    super.key,
    required this.topic,
    required this.courseId,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final provider = Provider.of<CourseTopicsProvider>(context, listen: false);

    final topicName = topic.topic;
    final topicDescription = (topic.descriptionSeo?.trim().isNotEmpty ?? false)
        ? topic.descriptionSeo
        : 'Explore this topic to enhance your knowledge!';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TopicDetailsScreen(
              courseId: courseId,
              topicNameId: topic.topicNameId,
              topicName: topicName,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? TColors.cardBackground : TColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: TColors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          border: isDarkMode ? Border.all(color: TColors.borderPrimary) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: TColors.linearGradient,
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: isDarkMode ? TColors.darkGrey : TColors.white,
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 26,
                      color: TColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    topicName,
                    style: TextStyle(
                      fontSize: 18, // Equivalent to titleMedium
                      fontWeight: FontWeight.w700,
                      color: isDarkMode ? TColors.textPrimary : TColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    topicDescription!,
                    style: TextStyle(
                      fontSize: 14, // Equivalent to bodyMedium
                      color: isDarkMode
                          ? TColors.textSecondary.withOpacity(0.8)
                          : TColors.textSubtle.withOpacity(0.8),
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    Icons.download_rounded,
                    size: 24,
                    color: isDarkMode ? TColors.success : TColors.accent,
                  ),
                  onPressed: () async {
                    final message = await provider.saveToCache(
                        courseId, topicName, topic.topicNameId);
                    if (context.mounted && message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            message,
                            style: TextStyle(
                              color: isDarkMode
                                  ? TColors.textPrimary
                                  : TColors.black,
                            ),
                          ),
                          backgroundColor:
                          isDarkMode ? TColors.darkGrey : TColors.white,
                        ),
                      );
                      // *** IN-APP REVIEW TRIGGER ***
                      // After a successful download, request a review.
                      final InAppReview inAppReview = InAppReview.instance;
                      if (await inAppReview.isAvailable()) {
                        inAppReview.requestReview();
                      }
                    }
                  },
                  tooltip: 'Save Offline',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

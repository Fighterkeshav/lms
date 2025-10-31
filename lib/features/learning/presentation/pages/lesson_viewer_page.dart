import 'package:flutter/material.dart';

class LessonViewerPage extends StatelessWidget {

  const LessonViewerPage({
    super.key,
    required this.courseId,
    required this.lessonId,
  });
  final String courseId;
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson Viewer'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Course ID: $courseId'),
            Text('Lesson ID: $lessonId'),
            const SizedBox(height: 16),
            const Text('TODO: Implement lesson viewer'),
          ],
        ),
      ),
    );
  }
}

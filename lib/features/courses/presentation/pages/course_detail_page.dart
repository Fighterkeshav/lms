import 'package:flutter/material.dart';

class CourseDetailPage extends StatelessWidget {

  const CourseDetailPage({
    super.key,
    required this.courseId,
  });
  final String courseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Details'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Course ID: $courseId'),
            const SizedBox(height: 16),
            const Text('TODO: Implement course details'),
          ],
        ),
      ),
    );
  }
}

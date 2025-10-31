import 'package:flutter/material.dart';

class GradeManagementPage extends StatelessWidget {
  const GradeManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and actual Grade data
    return Scaffold(
      appBar: AppBar(title: const Text('Grade Management')),
      body: const Center(
        child: Text('Grade records will be managed here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add Grade dialog TBD
        },
        child: const Icon(Icons.star),
      ),
    );
  }
}

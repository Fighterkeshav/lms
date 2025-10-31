import 'package:flutter/material.dart';

class TeacherManagementPage extends StatelessWidget {
  const TeacherManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and Teacher data
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Management')),
      body: const Center(
        child: Text('Teacher list and actions will appear here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add/Edit Teacher dialog TBD
        },
        child: const Icon(Icons.person_add_alt),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class StudentManagementPage extends StatelessWidget {
  const StudentManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and Student data
    return Scaffold(
      appBar: AppBar(title: const Text('Student Management')),
      body: const Center(
        child: Text('Student list and actions will appear here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add/Edit Student dialog TBD
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

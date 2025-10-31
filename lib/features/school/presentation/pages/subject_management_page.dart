import 'package:flutter/material.dart';

class SubjectManagementPage extends StatelessWidget {
  const SubjectManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and actual Subject data
    return Scaffold(
      appBar: AppBar(title: const Text('Subject Management')),
      body: const Center(
        child: Text('Subjects will be listed here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add Subject dialog TBD
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

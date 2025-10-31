import 'package:flutter/material.dart';

class ClassManagementPage extends StatelessWidget {
  const ClassManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and actual Class data
    return Scaffold(
      appBar: AppBar(title: const Text('Class Management')),
      body: const Center(
        child: Text('Classes will be listed here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add Class dialog TBD
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

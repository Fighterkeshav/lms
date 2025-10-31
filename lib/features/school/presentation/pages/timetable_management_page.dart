import 'package:flutter/material.dart';

class TimetableManagementPage extends StatelessWidget {
  const TimetableManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and actual Timetable data
    return Scaffold(
      appBar: AppBar(title: const Text('Timetable Management')),
      body: const Center(
        child: Text('Timetable will be managed here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add/Edit Timetable dialog TBD
        },
        child: const Icon(Icons.schedule),
      ),
    );
  }
}

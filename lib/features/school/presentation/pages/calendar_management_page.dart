import 'package:flutter/material.dart';

class CalendarManagementPage extends StatelessWidget {
  const CalendarManagementPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Connect BLoC and actual Calendar data
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar Management')),
      body: const Center(
        child: Text('Calendar events will be listed here.'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add Event dialog TBD
        },
        child: const Icon(Icons.calendar_today),
      ),
    );
  }
}

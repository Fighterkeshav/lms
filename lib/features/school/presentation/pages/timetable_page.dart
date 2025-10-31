import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  String _selectedClass = 'Grade 10 - A';
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  final List<String> _timeSlots = [
    '09:00 - 09:45',
    '10:00 - 10:45',
    '11:00 - 11:45',
    '12:00 - 12:45',
    '13:00 - 13:45',
    '14:00 - 14:45',
  ];

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final user = authState.maybeWhen(
              authenticated: (user) => user,
              orElse: () => null,
            );
            NavigationHelper.navigateBack(context, user);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit mode coming soon')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: DropdownButtonFormField<String>(
              value: _selectedClass,
              decoration: const InputDecoration(
                labelText: 'Select Class',
                prefixIcon: Icon(Icons.class_),
              ),
              items: const [
                DropdownMenuItem(value: 'Grade 10 - A', child: Text('Grade 10 - A')),
                DropdownMenuItem(value: 'Grade 10 - B', child: Text('Grade 10 - B')),
                DropdownMenuItem(value: 'Grade 9 - A', child: Text('Grade 9 - A')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedClass = value!;
                });
              },
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(
                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  ),
                  columns: [
                    const DataColumn(label: Text('Time', style: TextStyle(fontWeight: FontWeight.bold))),
                    ..._days.map((day) => DataColumn(
                          label: Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                        )),
                  ],
                  rows: _timeSlots.map((time) {
                    return DataRow(
                      cells: [
                        DataCell(Text(time)),
                        ..._days.map((day) {
                          final subject = _getSubject(time, day);
                          return DataCell(
                            InkWell(
                              onTap: () => _showClassDetails(context, subject, time, day),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _getSubjectColor(subject).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      subject,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      'Room ${101 + _days.indexOf(day)}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Export Timetable'),
              content: const Text('Export timetable as PDF or share with teachers?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Exporting as PDF...')),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sharing timetable...')),
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.download),
        label: const Text('Export'),
      ),
    );
  }

  String _getSubject(String time, String day) {
    final subjects = ['Mathematics', 'Physics', 'Chemistry', 'English', 'History', 'Biology'];
    final index = (_timeSlots.indexOf(time) + _days.indexOf(day)) % subjects.length;
    
    if (time == '12:00 - 12:45') {
      return 'Lunch Break';
    }
    
    return subjects[index];
  }

  Color _getSubjectColor(String subject) {
    switch (subject) {
      case 'Mathematics':
        return Colors.blue;
      case 'Physics':
        return Colors.green;
      case 'Chemistry':
        return Colors.purple;
      case 'English':
        return Colors.orange;
      case 'History':
        return Colors.teal;
      case 'Biology':
        return Colors.pink;
      case 'Lunch Break':
        return Colors.grey;
      default:
        return Colors.indigo;
    }
  }

  void _showClassDetails(BuildContext context, String subject, String time, String day) {
    if (subject == 'Lunch Break') return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(subject),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Day', day),
            _buildDetailRow('Time', time),
            _buildDetailRow('Class', _selectedClass),
            _buildDetailRow('Room', 'Room ${101 + _days.indexOf(day)}'),
            _buildDetailRow('Teacher', 'Teacher ${_days.indexOf(day) + 1}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit class coming soon')),
              );
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

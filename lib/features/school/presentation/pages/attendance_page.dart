import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final Map<int, bool> _attendance = {};
  String _selectedClass = 'Grade 10 - A';

  @override
  void initState() {
    super.initState();
    // Initialize all as present
    for (int i = 0; i < 30; i++) {
      _attendance[i] = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            authState.maybeWhen(
              authenticated: (user) {
                if (user.isAdmin) {
                  context.go('/admin');
                } else if (user.isInstructor) {
                  context.go('/teacher');
                } else {
                  context.go('/student');
                }
              },
              orElse: () => context.go('/'),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveAttendance,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Row(
              children: [
                Expanded(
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
                const SizedBox(width: 16),
                Column(
                  children: [
                    Text(
                      DateTime.now().toString().split(' ')[0],
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'Today',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryCard(
                  'Present',
                  _attendance.values.where((v) => v).length.toString(),
                  Colors.green,
                ),
                _buildSummaryCard(
                  'Absent',
                  _attendance.values.where((v) => !v).length.toString(),
                  Colors.red,
                ),
                _buildSummaryCard(
                  'Total',
                  _attendance.length.toString(),
                  Colors.blue,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _attendance.length,
              itemBuilder: (context, index) {
                final isPresent = _attendance[index] ?? true;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPresent ? Colors.green : Colors.red,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text('Student ${index + 1}'),
                    subtitle: Text('Roll No: ${index + 1}'),
                    trailing: Switch(
                      value: isPresent,
                      onChanged: (value) {
                        setState(() {
                          _attendance[index] = value;
                        });
                      },
                      activeColor: Colors.green,
                    ),
                    onTap: () {
                      setState(() {
                        _attendance[index] = !isPresent;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveAttendance,
        icon: const Icon(Icons.save),
        label: const Text('Save Attendance'),
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _saveAttendance() {
    final present = _attendance.values.where((v) => v).length;
    final absent = _attendance.values.where((v) => !v).length;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Attendance'),
        content: Text(
          'Save attendance for $_selectedClass?\n\n'
          'Present: $present\n'
          'Absent: $absent',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Attendance saved successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

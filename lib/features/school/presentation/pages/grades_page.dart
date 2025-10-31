import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';

class GradesPage extends StatefulWidget {
  const GradesPage({super.key});

  @override
  State<GradesPage> createState() => _GradesPageState();
}

class _GradesPageState extends State<GradesPage> {
  String _selectedClass = 'Grade 10 - A';
  String _selectedSubject = 'Mathematics';
  String _selectedExam = 'Midterm';

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grades'),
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
            icon: const Icon(Icons.save),
            onPressed: _saveGrades,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedClass,
                  decoration: const InputDecoration(
                    labelText: 'Class',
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          prefixIcon: Icon(Icons.book),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Mathematics', child: Text('Mathematics')),
                          DropdownMenuItem(value: 'Physics', child: Text('Physics')),
                          DropdownMenuItem(value: 'Chemistry', child: Text('Chemistry')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedSubject = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedExam,
                        decoration: const InputDecoration(
                          labelText: 'Exam',
                          prefixIcon: Icon(Icons.assignment),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Midterm', child: Text('Midterm')),
                          DropdownMenuItem(value: 'Final', child: Text('Final')),
                          DropdownMenuItem(value: 'Quiz', child: Text('Quiz')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedExam = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 25,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getGradeColor(85 + index % 15),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text('Student ${index + 1}'),
                    subtitle: Text('Roll No: ${index + 1}'),
                    trailing: SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 60,
                            child: TextFormField(
                              initialValue: '${85 + index % 15}',
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                suffixText: '/100',
                                isDense: true,
                              ),
                              onChanged: (value) {
                                // Handle grade change
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getLetterGrade(85 + index % 15),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _getGradeColor(85 + index % 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveGrades,
        icon: const Icon(Icons.save),
        label: const Text('Save Grades'),
      ),
    );
  }

  Color _getGradeColor(int score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return Colors.blue;
    if (score >= 70) return Colors.orange;
    return Colors.red;
  }

  String _getLetterGrade(int score) {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  void _saveGrades() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Grades'),
        content: Text(
          'Save grades for:\n\n'
          'Class: $_selectedClass\n'
          'Subject: $_selectedSubject\n'
          'Exam: $_selectedExam',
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
                  content: Text('Grades saved successfully'),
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

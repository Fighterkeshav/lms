import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});
  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String _search = '';
  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students'),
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
            icon: const Icon(Icons.add),
            onPressed: () => showAddStudentDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by name, email or grade...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('students').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final raw = snapshot.data?.docs ?? [];
                final students = _search.isEmpty
                  ? raw
                  : raw.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return (data['name']?.toString().toLowerCase().contains(_search) ?? false) ||
                             (data['email']?.toString().toLowerCase().contains(_search) ?? false) ||
                             (data['grade']?.toString().toLowerCase().contains(_search) ?? false);
                    }).toList();
                if (students.isEmpty) {
                  return const Center(child: Text('No students found.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final doc = students[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(data['name']?[0]?.toUpperCase() ?? '?'),
                        ),
                        title: Text(data['name'] ?? ''),
                        subtitle: Text('Grade ${data['grade'] ?? '-'} - Roll No: ${data['rollNumber'] ?? '-'}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => showAddStudentDialog(context, doc: doc),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await doc.reference.delete();
                              },
                            ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StudentProfilePage(studentDoc: doc),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class StudentProfilePage extends StatelessWidget {
  final DocumentSnapshot studentDoc;
  const StudentProfilePage({super.key, required this.studentDoc});

  @override
  Widget build(BuildContext context) {
    final data = studentDoc.data() as Map<String, dynamic>;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              showAddStudentDialog(context, doc: studentDoc);
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: theme.colorScheme.error),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (cx) => AlertDialog(
                  title: const Text('Delete Student'),
                  content: const Text('Are you sure you want to delete this student?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(cx, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: theme.colorScheme.onError,
                      ),
                      onPressed: () => Navigator.pop(cx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await studentDoc.reference.delete();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Student deleted')),
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.green,
                      child: Text(
                        data['name']?[0]?.toUpperCase() ?? '?',
                        style: theme.textTheme.headlineLarge?.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['name'] ?? '',
                            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            data['email'] ?? '',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _profileDetail(theme, 'Grade', data['grade'].toString()),
                const SizedBox(height: 8),
                _profileDetail(theme, 'Roll Number', data['rollNumber'].toString()),
                const SizedBox(height: 8),
                // Add more fields if available
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileDetail(ThemeData theme, String title, String value) {
    return Row(
      children: [
        Text(
          title + ':',
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}

/// Top-level so it can be called from anywhere in this file.
void showAddStudentDialog(BuildContext context, {DocumentSnapshot? doc}) {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: doc?.get('name'));
  final emailController = TextEditingController(text: doc?.get('email'));
  final gradeController = TextEditingController(text: doc?.get('grade'));
  final rollController = TextEditingController(text: (doc?.get('rollNumber')?.toString() ?? ''));
  bool isLoading = false;
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(doc == null ? 'Add New Student' : 'Edit Student'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter name';
                  if (value.trim().length < 2) return 'Enter a longer name';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter email';
                  final emailRegex = RegExp(r'^.+@.+\\..+');
                  if (!emailRegex.hasMatch(value)) return 'Please enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: gradeController,
                decoration: const InputDecoration(
                  labelText: 'Grade',
                  prefixIcon: Icon(Icons.grade),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'Please enter grade' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: rollController,
                decoration: const InputDecoration(
                  labelText: 'Roll Number',
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter roll number';
                  final number = int.tryParse(value);
                  if (number == null || number <= 0) return 'Enter a positive integer';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
                    if (!formKey.currentState!.validate()) return;
                    setState(() => isLoading = true);
                    try {
                      if (doc == null) {
                        await FirebaseFirestore.instance.collection('students').add({
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'grade': gradeController.text.trim(),
                          'rollNumber': int.tryParse(rollController.text.trim()),
                          'createdAt': FieldValue.serverTimestamp(),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                      } else {
                        await doc.reference.update({
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'grade': gradeController.text.trim(),
                          'rollNumber': int.tryParse(rollController.text.trim()),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                      }
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(doc == null ? 'Student added.' : 'Student updated.')),
                      );
                    } catch (e) {
                      setState(() => isLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Operation failed: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
            child: isLoading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(doc == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    ),
  );
}

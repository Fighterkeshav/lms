import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class TeachersPage extends StatefulWidget {
  const TeachersPage({super.key});
  @override
  State<TeachersPage> createState() => _TeachersPageState();
}

class _TeachersPageState extends State<TeachersPage> {
  String _search = '';
  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teachers'),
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
            onPressed: () => showAddTeacherDialog(context),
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
                hintText: 'Search by name, email or subject...',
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
              stream: FirebaseFirestore.instance.collection('teachers').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final raw = snapshot.data?.docs ?? [];
                final teachers = _search.isEmpty
                  ? raw
                  : raw.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return (data['name']?.toString().toLowerCase().contains(_search) ?? false) ||
                             (data['email']?.toString().toLowerCase().contains(_search) ?? false) ||
                             (data['subject']?.toString().toLowerCase().contains(_search) ?? false);
                    }).toList();
                if (teachers.isEmpty) {
                  return const Center(child: Text('No teachers found.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: teachers.length,
                  itemBuilder: (context, index) {
                    final doc = teachers[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(data['name']?[0]?.toUpperCase() ?? '?'),
                        ),
                        title: Text(data['name'] ?? ''),
                        subtitle: Text('${data['subject'] ?? 'No subject'} | Experience: ${data['experience'] ?? '-'} yrs'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => showAddTeacherDialog(context, doc: doc),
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
                            builder: (_) => TeacherProfilePage(teacherDoc: doc),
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

class TeacherProfilePage extends StatelessWidget {
  final DocumentSnapshot teacherDoc;
  const TeacherProfilePage({super.key, required this.teacherDoc});

  @override
  Widget build(BuildContext context) {
    final data = teacherDoc.data() as Map<String, dynamic>;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              showAddTeacherDialog(context, doc: teacherDoc);
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: theme.colorScheme.error),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (cx) => AlertDialog(
                  title: const Text('Delete Teacher'),
                  content: const Text('Are you sure you want to delete this teacher?'),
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
                await teacherDoc.reference.delete();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Teacher deleted')),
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
                      backgroundColor: Colors.blue,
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
                _profileDetail(theme, 'Subject', data['subject']?.toString() ?? ''),
                const SizedBox(height: 8),
                _profileDetail(theme, 'Experience', (data['experience']?.toString() ?? '') + ' years'),
                const SizedBox(height: 8),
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
void showAddTeacherDialog(BuildContext context, {DocumentSnapshot? doc}) {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: doc?.get('name'));
  final emailController = TextEditingController(text: doc?.get('email'));
  final subjectController = TextEditingController(text: doc?.get('subject'));
  final expController = TextEditingController(text: (doc?.get('experience')?.toString() ?? ''));
  bool isLoading = false;
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(doc == null ? 'Add New Teacher' : 'Edit Teacher'),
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
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter subject';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: expController,
                decoration: const InputDecoration(
                  labelText: 'Experience (years)',
                  prefixIcon: Icon(Icons.school),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter experience';
                  final number = int.tryParse(value);
                  if (number == null || number < 0) return 'Enter a positive number';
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
                        await FirebaseFirestore.instance.collection('teachers').add({
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'subject': subjectController.text.trim(),
                          'experience': int.tryParse(expController.text.trim()),
                          'createdAt': FieldValue.serverTimestamp(),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                      } else {
                        await doc.reference.update({
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'subject': subjectController.text.trim(),
                          'experience': int.tryParse(expController.text.trim()),
                          'updatedAt': FieldValue.serverTimestamp(),
                        });
                      }
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(doc == null ? 'Teacher added.' : 'Teacher updated.')),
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

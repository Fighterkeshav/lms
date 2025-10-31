import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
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
            onPressed: () => _showAddSubjectDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: _subjects.length,
          itemBuilder: (context, index) {
            final subject = _subjects[index];
            return _buildSubjectCard(context, subject);
          },
        ),
      ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, Map<String, dynamic> subject) {
    return Card(
      child: InkWell(
        onTap: () => _showSubjectDetails(context, subject),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: subject['colors'] as List<Color>,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  subject['icon'] as IconData,
                  size: 40,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    subject['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${subject['teachers']} Teachers',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSubjectDetails(BuildContext context, Map<String, dynamic> subject) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: subject['colors'] as List<Color>,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      subject['icon'] as IconData,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject['name'] as String,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          subject['code'] as String,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildInfoRow('Teachers', '${subject['teachers']}'),
              _buildInfoRow('Students', '${subject['students']}'),
              _buildInfoRow('Classes per Week', '${subject['classesPerWeek']}'),
              const SizedBox(height: 24),
              const Text(
                'Assigned Teachers',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...List.generate(
                subject['teachers'] as int,
                (index) => ListTile(
                  leading: CircleAvatar(
                    child: Text('T${index + 1}'),
                  ),
                  title: Text('Teacher ${index + 1}'),
                  subtitle: const Text('Senior Teacher'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.people),
                      label: const Text('View Students'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context) {
    final nameController = TextEditingController();
    final codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Subject Name',
                hintText: 'e.g., Mathematics',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Subject Code',
                hintText: 'e.g., MATH101',
              ),
            ),
          ],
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
                SnackBar(
                  content: Text('Subject ${nameController.text} added'),
                ),
              );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  static final List<Map<String, dynamic>> _subjects = [
    {
      'name': 'Mathematics',
      'code': 'MATH101',
      'icon': Icons.calculate,
      'colors': [Color(0xFF667eea), Color(0xFF764ba2)],
      'teachers': 3,
      'students': 120,
      'classesPerWeek': 5,
    },
    {
      'name': 'Physics',
      'code': 'PHY101',
      'icon': Icons.science,
      'colors': [Color(0xFF11998e), Color(0xFF38ef7d)],
      'teachers': 2,
      'students': 100,
      'classesPerWeek': 4,
    },
    {
      'name': 'Chemistry',
      'code': 'CHEM101',
      'icon': Icons.biotech,
      'colors': [Color(0xFFf093fb), Color(0xFFF5576c)],
      'teachers': 2,
      'students': 95,
      'classesPerWeek': 4,
    },
    {
      'name': 'English',
      'code': 'ENG101',
      'icon': Icons.book,
      'colors': [Color(0xFF4facfe), Color(0xFF00f2fe)],
      'teachers': 4,
      'students': 150,
      'classesPerWeek': 5,
    },
    {
      'name': 'History',
      'code': 'HIST101',
      'icon': Icons.history_edu,
      'colors': [Color(0xFF43e97b), Color(0xFF38f9d7)],
      'teachers': 2,
      'students': 80,
      'classesPerWeek': 3,
    },
    {
      'name': 'Biology',
      'code': 'BIO101',
      'icon': Icons.eco,
      'colors': [Color(0xFFfa709a), Color(0xFFfee140)],
      'teachers': 2,
      'students': 90,
      'classesPerWeek': 4,
    },
  ];
}

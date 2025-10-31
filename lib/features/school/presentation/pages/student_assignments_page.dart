import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class StudentAssignmentsPage extends StatefulWidget {
  const StudentAssignmentsPage({super.key});

  @override
  State<StudentAssignmentsPage> createState() => _StudentAssignmentsPageState();
}

class _StudentAssignmentsPageState extends State<StudentAssignmentsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignments'),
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
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Submitted'),
            Tab(text: 'Graded'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingTab(),
          _buildSubmittedTab(),
          _buildGradedTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Assignments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/student');
              break;
            case 1:
              context.go('/courses');
              break;
            case 2:
              // Already on assignments
              break;
            case 3:
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile page coming soon')),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildPendingTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAssignmentCard(
          context,
          title: 'Math Assignment 5',
          subject: 'Mathematics',
          dueDate: 'Tomorrow',
          priority: 'high',
          description: 'Complete exercises 1-20 from Chapter 5',
          status: 'pending',
        ),
        _buildAssignmentCard(
          context,
          title: 'Physics Lab Report',
          subject: 'Physics',
          dueDate: 'In 3 days',
          priority: 'medium',
          description: 'Write a detailed report on the pendulum experiment',
          status: 'pending',
        ),
        _buildAssignmentCard(
          context,
          title: 'English Essay',
          subject: 'English',
          dueDate: 'In 5 days',
          priority: 'low',
          description: 'Write a 500-word essay on Shakespeare',
          status: 'pending',
        ),
      ],
    );
  }

  Widget _buildSubmittedTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAssignmentCard(
          context,
          title: 'Chemistry Quiz',
          subject: 'Chemistry',
          dueDate: 'Submitted 2 days ago',
          priority: 'medium',
          description: 'Multiple choice questions on organic chemistry',
          status: 'submitted',
        ),
        _buildAssignmentCard(
          context,
          title: 'History Project',
          subject: 'History',
          dueDate: 'Submitted 5 days ago',
          priority: 'high',
          description: 'Research project on World War II',
          status: 'submitted',
        ),
      ],
    );
  }

  Widget _buildGradedTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAssignmentCard(
          context,
          title: 'Math Quiz 3',
          subject: 'Mathematics',
          dueDate: 'Graded',
          priority: 'medium',
          description: 'Algebra and geometry problems',
          status: 'graded',
          grade: 92,
        ),
        _buildAssignmentCard(
          context,
          title: 'Physics Midterm',
          subject: 'Physics',
          dueDate: 'Graded',
          priority: 'high',
          description: 'Comprehensive midterm examination',
          status: 'graded',
          grade: 85,
        ),
        _buildAssignmentCard(
          context,
          title: 'English Presentation',
          subject: 'English',
          dueDate: 'Graded',
          priority: 'medium',
          description: 'Oral presentation on modern literature',
          status: 'graded',
          grade: 88,
        ),
      ],
    );
  }

  Widget _buildAssignmentCard(
    BuildContext context, {
    required String title,
    required String subject,
    required String dueDate,
    required String priority,
    required String description,
    required String status,
    int? grade,
  }) {
    Color priorityColor;
    IconData subjectIcon;

    switch (priority) {
      case 'high':
        priorityColor = Colors.red;
        break;
      case 'medium':
        priorityColor = Colors.orange;
        break;
      default:
        priorityColor = Colors.blue;
    }

    switch (subject) {
      case 'Mathematics':
        subjectIcon = Icons.calculate;
        break;
      case 'Physics':
        subjectIcon = Icons.science;
        break;
      case 'Chemistry':
        subjectIcon = Icons.biotech;
        break;
      case 'English':
        subjectIcon = Icons.book;
        break;
      default:
        subjectIcon = Icons.assignment;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showAssignmentDetails(
          context,
          title,
          subject,
          description,
          dueDate,
          status,
          grade,
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: priorityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(subjectIcon, color: priorityColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          subject,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (grade != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getGradeColor(grade).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$grade%',
                        style: TextStyle(
                          color: _getGradeColor(grade),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    dueDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  if (status == 'pending')
                    TextButton.icon(
                      onPressed: () => _submitAssignment(context, title),
                      icon: const Icon(Icons.upload, size: 16),
                      label: const Text('Submit'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getGradeColor(int grade) {
    if (grade >= 90) return Colors.green;
    if (grade >= 80) return Colors.blue;
    if (grade >= 70) return Colors.orange;
    return Colors.red;
  }

  void _showAssignmentDetails(
    BuildContext context,
    String title,
    String subject,
    String description,
    String dueDate,
    String status,
    int? grade,
  ) {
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
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                subject,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Description',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(description),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 20),
                  const SizedBox(width: 8),
                  Text('Due: $dueDate'),
                ],
              ),
              if (grade != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.grade, size: 20),
                    const SizedBox(width: 8),
                    Text('Grade: $grade%'),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              if (status == 'pending')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _submitAssignment(context, title);
                    },
                    icon: const Icon(Icons.upload),
                    label: const Text('Submit Assignment'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitAssignment(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Assignment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Submit "$title"?'),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.attach_file),
              label: const Text('Attach File'),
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
                const SnackBar(
                  content: Text('Assignment submitted successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

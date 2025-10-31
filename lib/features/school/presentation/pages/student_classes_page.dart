import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class StudentClassesPage extends StatelessWidget {
  const StudentClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Classes'),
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDaySchedule(context, 'Today', [
            _ClassItem(
              subject: 'Mathematics',
              time: '09:00 - 09:45',
              room: 'Room 101',
              teacher: 'Mr. Smith',
              status: 'ongoing',
            ),
            _ClassItem(
              subject: 'Physics',
              time: '10:00 - 10:45',
              room: 'Lab 1',
              teacher: 'Dr. Johnson',
              status: 'upcoming',
            ),
            _ClassItem(
              subject: 'English',
              time: '11:00 - 11:45',
              room: 'Room 102',
              teacher: 'Ms. Davis',
              status: 'upcoming',
            ),
            _ClassItem(
              subject: 'Chemistry',
              time: '13:00 - 13:45',
              room: 'Lab 2',
              teacher: 'Dr. Wilson',
              status: 'upcoming',
            ),
          ]),
          const SizedBox(height: 24),
          _buildDaySchedule(context, 'Tomorrow', [
            _ClassItem(
              subject: 'Biology',
              time: '09:00 - 09:45',
              room: 'Lab 3',
              teacher: 'Dr. Brown',
              status: 'scheduled',
            ),
            _ClassItem(
              subject: 'History',
              time: '10:00 - 10:45',
              room: 'Room 201',
              teacher: 'Mr. Taylor',
              status: 'scheduled',
            ),
          ]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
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
              context.go('/student/assignments');
              break;
            case 3:
              context.go('/profile');
              break;
          }
        },
      ),
    );
  }

  Widget _buildDaySchedule(BuildContext context, String day, List<_ClassItem> classes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            day,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...classes.map((classItem) => _buildClassCard(context, classItem)),
      ],
    );
  }

  Widget _buildClassCard(BuildContext context, _ClassItem classItem) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (classItem.status) {
      case 'ongoing':
        statusColor = Colors.green;
        statusText = 'Ongoing';
        statusIcon = Icons.play_circle;
        break;
      case 'upcoming':
        statusColor = Colors.orange;
        statusText = 'Upcoming';
        statusIcon = Icons.schedule;
        break;
      default:
        statusColor = Colors.blue;
        statusText = 'Scheduled';
        statusIcon = Icons.event;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          _showClassDetails(context, classItem);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusIcon, color: statusColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classItem.subject,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${classItem.time} • ${classItem.room}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      classItem.teacher,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClassDetails(BuildContext context, _ClassItem classItem) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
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
                classItem.subject,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 24),
              _buildDetailRow(context, Icons.access_time, 'Time', classItem.time),
              _buildDetailRow(context, Icons.room, 'Room', classItem.room),
              _buildDetailRow(context, Icons.person, 'Teacher', classItem.teacher),
              const SizedBox(height: 24),
              const Text(
                'Class Materials',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildMaterialItem('Chapter 5: Algebra', Icons.book),
              _buildMaterialItem('Practice Problems.pdf', Icons.picture_as_pdf),
              _buildMaterialItem('Video Lecture', Icons.play_circle),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Joining class...')),
                    );
                  },
                  icon: const Icon(Icons.video_call),
                  label: const Text('Join Class'),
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

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialItem(String title, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.download, size: 20),
        onTap: () {},
      ),
    );
  }
}

class _ClassItem {
  final String subject;
  final String time;
  final String room;
  final String teacher;
  final String status;

  _ClassItem({
    required this.subject,
    required this.time,
    required this.room,
    required this.teacher,
    required this.status,
  });
}

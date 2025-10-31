import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_lms/core/di/injection_container.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/courses/presentation/bloc/course_bloc.dart';
import 'package:flutter_lms/features/courses/presentation/widgets/course_card.dart';

class CourseListPage extends StatelessWidget {
  const CourseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CourseBloc>()..add(const CourseEvent.loadCourses()),
      child: const CourseListView(),
    );
  }
}

class CourseListView extends StatelessWidget {
  const CourseListView({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Navigate back to appropriate dashboard based on role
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
          authState.maybeWhen(
            authenticated: (user) {
              if (user.isInstructor || user.isAdmin) {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => context.go('/courses/create'),
                  tooltip: 'Create Course',
                );
              }
              return const SizedBox.shrink();
            },
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthEvent.signOutRequested());
            },
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: BlocBuilder<CourseBloc, CourseState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('No courses loaded')),
            loading: () => const Center(child: CircularProgressIndicator()),
            loaded: (courses) {
              if (courses.isEmpty) {
                return const Center(
                  child: Text('No courses available'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<CourseBloc>().add(
                        const CourseEvent.loadCourses(),
                      );
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 1200
                        ? 4
                        : constraints.maxWidth > 800
                            ? 3
                            : constraints.maxWidth > 600
                                ? 2
                                : 1;

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: courses.length,
                      itemBuilder: (context, index) {
                        return CourseCard(course: courses[index]);
                      },
                    );
                  },
                ),
              );
            },
            error: (message) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: $message'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CourseBloc>().add(
                            const CourseEvent.loadCourses(),
                          );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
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
          if (index == 0) {
            // Navigate back to dashboard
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
              orElse: () {},
            );
          }
        },
      ),
    );
  }
}

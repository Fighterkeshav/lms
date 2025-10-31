import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';

class CreateServerDialog extends StatefulWidget {
  const CreateServerDialog({super.key});

  @override
  State<CreateServerDialog> createState() => _CreateServerDialogState();
}

class _CreateServerDialogState extends State<CreateServerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isPublic = true;
  bool _allowStudentChannelCreation = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _createServer() {
    if (!_formKey.currentState!.validate()) return;

    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => null,
    );

    if (currentUserId == null) return;

    final server = Server(
      id: '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      schoolId: 'default-school',
      createdAt: DateTime.now(),
      admins: [currentUserId],
      moderators: [],
      members: [currentUserId],
      privilegedMembers: [],
      settings: ServerSettings(
        allowStudentChannelCreation: _allowStudentChannelCreation,
        requireInvitation: !_isPublic,
        moderationEnabled: false,
        autoModeration: false,
        allowedRoles: [],
        maxChannels: 50,
        maxMembersPerChannel: 100,
      ),
      channelIds: [],
      isPublic: _isPublic,
    );

    context.read<ChatBloc>().add(CreateServer(server));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Server'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Server Name',
                  hintText: 'e.g., School Community',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a server name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'What is this server about?',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Public Server'),
                subtitle: const Text('Anyone can join'),
                value: _isPublic,
                onChanged: (value) => setState(() => _isPublic = value),
              ),
              SwitchListTile(
                title: const Text('Allow Student Channel Creation'),
                subtitle: const Text('Students can create their own channels'),
                value: _allowStudentChannelCreation,
                onChanged: (value) =>
                    setState(() => _allowStudentChannelCreation = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _createServer,
          child: const Text('Create'),
        ),
      ],
    );
  }
}

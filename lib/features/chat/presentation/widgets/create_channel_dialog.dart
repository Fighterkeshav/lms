import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';

class CreateChannelDialog extends StatefulWidget {
  final String serverId;

  const CreateChannelDialog({
    super.key,
    required this.serverId,
  });

  @override
  State<CreateChannelDialog> createState() => _CreateChannelDialogState();
}

class _CreateChannelDialogState extends State<CreateChannelDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  ChannelType _selectedType = ChannelType.text;
  bool _isPrivate = false;
  bool _allowStudentMessages = true;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createChannel() async {
    if (!_formKey.currentState!.validate()) return;

    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => null,
    );

    if (currentUserId == null) return;

    // Get all server members to add to channel
    List<String> channelMembers = [currentUserId];
    try {
      final serverDoc = await FirebaseFirestore.instance
          .collection('servers')
          .doc(widget.serverId)
          .get();
      
      if (serverDoc.exists) {
        final serverMembers = List<String>.from(serverDoc.data()?['members'] ?? []);
        channelMembers = serverMembers;
      }
    } catch (e) {
      print('Error loading server members: $e');
    }

    final channel = Channel(
      id: '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      serverId: widget.serverId,
      createdBy: currentUserId,
      createdAt: DateTime.now(),
      members: channelMembers,
      moderators: [],
      privilegedMembers: [],
      settings: ChannelSettings(
        allowStudentMessages: _allowStudentMessages,
        allowFileSharing: true,
        allowReactions: true,
        requireApproval: false,
        bannedWords: [],
        allowThreads: true,
      ),
      isPrivate: _isPrivate,
      messageCount: 0,
    );

    context.read<ChatBloc>().add(CreateChannel(channel));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Channel'),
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
                  labelText: 'Channel Name',
                  hintText: 'e.g., general',
                  border: OutlineInputBorder(),
                  prefixText: '# ',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a channel name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'What is this channel for?',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ChannelType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Channel Type',
                  border: OutlineInputBorder(),
                ),
                items: ChannelType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Row(
                      children: [
                        Icon(_getChannelIcon(type), size: 20),
                        const SizedBox(width: 8),
                        Text(_getChannelTypeName(type)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Private Channel'),
                subtitle: const Text('Only invited members can see this'),
                value: _isPrivate,
                onChanged: (value) => setState(() => _isPrivate = value),
              ),
              SwitchListTile(
                title: const Text('Allow Student Messages'),
                subtitle: const Text('Students can send messages'),
                value: _allowStudentMessages,
                onChanged: (value) =>
                    setState(() => _allowStudentMessages = value),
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
          onPressed: _createChannel,
          child: const Text('Create'),
        ),
      ],
    );
  }

  IconData _getChannelIcon(ChannelType type) {
    switch (type) {
      case ChannelType.text:
        return Icons.tag;
      case ChannelType.announcement:
        return Icons.campaign;
      case ChannelType.general:
        return Icons.forum;
      case ChannelType.study:
        return Icons.school;
      case ChannelType.project:
        return Icons.work;
      case ChannelType.social:
        return Icons.people;
    }
  }

  String _getChannelTypeName(ChannelType type) {
    switch (type) {
      case ChannelType.text:
        return 'Text';
      case ChannelType.announcement:
        return 'Announcement';
      case ChannelType.general:
        return 'General';
      case ChannelType.study:
        return 'Study';
      case ChannelType.project:
        return 'Project';
      case ChannelType.social:
        return 'Social';
    }
  }
}

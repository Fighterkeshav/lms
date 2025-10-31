import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';

class ChannelSettingsDialog extends StatefulWidget {
  final Channel channel;

  const ChannelSettingsDialog({
    super.key,
    required this.channel,
  });

  @override
  State<ChannelSettingsDialog> createState() => _ChannelSettingsDialogState();
}

class _ChannelSettingsDialogState extends State<ChannelSettingsDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late bool _isPrivate;
  late bool _allowStudentMessages;
  late bool _allowFileSharing;
  late bool _allowReactions;
  late bool _requireApproval;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.channel.name);
    _descriptionController =
        TextEditingController(text: widget.channel.description);
    _isPrivate = widget.channel.isPrivate;
    _allowStudentMessages = widget.channel.settings.allowStudentMessages;
    _allowFileSharing = widget.channel.settings.allowFileSharing;
    _allowReactions = widget.channel.settings.allowReactions;
    _requireApproval = widget.channel.settings.requireApproval;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final updatedChannel = widget.channel.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      isPrivate: _isPrivate,
      settings: widget.channel.settings.copyWith(
        allowStudentMessages: _allowStudentMessages,
        allowFileSharing: _allowFileSharing,
        allowReactions: _allowReactions,
        requireApproval: _requireApproval,
      ),
    );

    context.read<ChatBloc>().add(UpdateChannel(updatedChannel));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Channel settings updated')),
    );
  }

  void _deleteChannel() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Channel'),
        content: const Text(
          'Are you sure you want to delete this channel? All messages will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ChatBloc>().add(DeleteChannel(widget.channel.id));
              Navigator.pop(context); // Close confirmation
              Navigator.pop(context); // Close settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Channel deleted')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Channel Settings'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Channel Name',
                  border: OutlineInputBorder(),
                  prefixText: '# ',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              Text(
                'Privacy',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Private Channel'),
                subtitle: const Text('Only invited members can see this'),
                value: _isPrivate,
                onChanged: (value) => setState(() => _isPrivate = value),
              ),
              const SizedBox(height: 24),
              Text(
                'Permissions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Allow Student Messages'),
                subtitle: const Text('Students can send messages'),
                value: _allowStudentMessages,
                onChanged: (value) =>
                    setState(() => _allowStudentMessages = value),
              ),
              SwitchListTile(
                title: const Text('Allow File Sharing'),
                subtitle: const Text('Users can upload files'),
                value: _allowFileSharing,
                onChanged: (value) => setState(() => _allowFileSharing = value),
              ),
              SwitchListTile(
                title: const Text('Allow Reactions'),
                subtitle: const Text('Users can react to messages'),
                value: _allowReactions,
                onChanged: (value) => setState(() => _allowReactions = value),
              ),
              SwitchListTile(
                title: const Text('Require Approval'),
                subtitle: const Text('Messages need moderator approval'),
                value: _requireApproval,
                onChanged: (value) => setState(() => _requireApproval = value),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _deleteChannel,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text(
                    'Delete Channel',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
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
          onPressed: _saveSettings,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/create_channel_dialog.dart';

class ServerSettingsDialog extends StatefulWidget {
  final Server server;

  const ServerSettingsDialog({
    super.key,
    required this.server,
  });

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late bool _isPublic;
  late bool _allowStudentChannelCreation;
  late bool _moderationEnabled;
  late bool _autoModeration;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.server.name);
    _descriptionController =
        TextEditingController(text: widget.server.description);
    _isPublic = widget.server.isPublic;
    _allowStudentChannelCreation =
        widget.server.settings.allowStudentChannelCreation;
    _moderationEnabled = widget.server.settings.moderationEnabled;
    _autoModeration = widget.server.settings.autoModeration;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final updatedServer = widget.server.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      isPublic: _isPublic,
      settings: widget.server.settings.copyWith(
        allowStudentChannelCreation: _allowStudentChannelCreation,
        moderationEnabled: _moderationEnabled,
        autoModeration: _autoModeration,
        requireInvitation: !_isPublic,
      ),
    );

    context.read<ChatBloc>().add(UpdateServer(updatedServer));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Server settings updated')),
    );
  }

  void _deleteServer() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Server'),
        content: const Text(
          'Are you sure you want to delete this server? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ChatBloc>().add(DeleteServer(widget.server.id));
              Navigator.pop(context); // Close confirmation
              Navigator.pop(context); // Close settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Server deleted')),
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
    return DefaultTabController(
      length: 2,
      child: AlertDialog(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Server Settings'),
            const SizedBox(height: 16),
            TabBar(
              tabs: const [
                Tab(text: 'General'),
                Tab(text: 'Channels'),
              ],
            ),
          ],
        ),
        content: SizedBox(
          width: 600,
          height: 500,
          child: TabBarView(
            children: [
              _buildGeneralTab(),
              _buildChannelsTab(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralTab() {
    return SingleChildScrollView(
      child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Server Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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
                title: const Text('Public Server'),
                subtitle: const Text('Anyone can join without invitation'),
                value: _isPublic,
                onChanged: (value) => setState(() => _isPublic = value),
              ),
              SwitchListTile(
                title: const Text('Allow Student Channel Creation'),
                subtitle: const Text('Privileged students can create channels'),
                value: _allowStudentChannelCreation,
                onChanged: (value) =>
                    setState(() => _allowStudentChannelCreation = value),
              ),
              const SizedBox(height: 24),
              Text(
                'Moderation',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Enable Moderation'),
                subtitle: const Text('Require approval for messages'),
                value: _moderationEnabled,
                onChanged: (value) =>
                    setState(() => _moderationEnabled = value),
              ),
              SwitchListTile(
                title: const Text('Auto-Moderation'),
                subtitle: const Text('Automatically filter banned words'),
                value: _autoModeration,
                onChanged: (value) => setState(() => _autoModeration = value),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _deleteServer,
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text(
                        'Delete Server',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saveSettings,
                      child: const Text('Save Settings'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
  }

  Widget _buildChannelsTab() {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final channels = state.channels
            .where((c) => c.serverId == widget.server.id)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Create Channel Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => _showCreateChannelDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Create New Channel'),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            // Channels List
            Text(
              'Channels (${channels.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: channels.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.tag,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No channels yet',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: channels.length,
                      itemBuilder: (context, index) {
                        final channel = channels[index];
                        return Card(
                          child: ListTile(
                            leading: Icon(_getChannelIcon(channel.type)),
                            title: Text(channel.name),
                            subtitle: Text(
                              '${channel.members.length} members • ${channel.messageCount} messages',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _deleteChannel(context, channel.id);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text(
                                        'Delete Channel',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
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

  void _showCreateChannelDialog(BuildContext context) {
    Navigator.pop(context); // Close settings
    showDialog(
      context: context,
      builder: (context) => CreateChannelDialog(serverId: widget.server.id),
    );
  }

  void _deleteChannel(BuildContext context, String channelId) {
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
              context.read<ChatBloc>().add(DeleteChannel(channelId));
              Navigator.pop(context);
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
}

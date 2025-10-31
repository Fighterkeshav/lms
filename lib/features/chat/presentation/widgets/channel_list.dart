import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';

class ChannelList extends StatelessWidget {
  const ChannelList({super.key});

  IconData _getChannelIcon(ChannelType type) {
    switch (type) {
      case ChannelType.announcement:
        return Icons.campaign;
      case ChannelType.general:
        return Icons.tag;
      case ChannelType.study:
        return Icons.school;
      case ChannelType.project:
        return Icons.work;
      case ChannelType.social:
        return Icons.people;
      default:
        return Icons.tag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final channelListWidth = screenWidth < 600 ? screenWidth * 0.65 : 260.0;
    
    return Container(
      width: channelListWidth,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          final server = state.selectedServer;
          
          return Column(
            children: [
              // Server Header
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                      Theme.of(context).colorScheme.surface,
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        server?.name ?? '',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.expand_more, size: 20),
                      onPressed: () {
                        // Show server menu
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Create Channel Button (Admin/Privileged only)
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, authState) {
                  final currentUserId = authState.maybeWhen(
                    authenticated: (user) => user.id,
                    orElse: () => null,
                  );

                  if (currentUserId == null || server == null) {
                    return const SizedBox.shrink();
                  }

                  // Check if user can create channels
                  final isAdmin = server.admins.contains(currentUserId);
                  final isPrivileged = server.privilegedMembers.contains(currentUserId);
                  final canCreate = isAdmin || 
                      (isPrivileged && server.settings.allowStudentChannelCreation);

                  if (!canCreate) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: FilledButton.tonalIcon(
                      onPressed: () => _showCreateChannelDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New Channel'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              // Channels List
              Expanded(
                child: state.channels.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(height: 40),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.tag_rounded,
                                size: 40,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No channels yet',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Create your first channel',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: state.channels.length,
                        itemBuilder: (context, index) {
                          final channel = state.channels[index];
                          final isSelected =
                              state.selectedChannel?.id == channel.id;
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Material(
                              color: isSelected
                                  ? Theme.of(context)
                                      .colorScheme
                                      .primaryContainer
                                      .withValues(alpha: 0.5)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                onTap: () {
                                  context
                                      .read<ChatBloc>()
                                      .add(SelectChannel(channel.id));
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _getChannelIcon(channel.type),
                                        size: 20,
                                        color: isSelected
                                            ? Theme.of(context).colorScheme.primary
                                            : Colors.grey[600],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          channel.name,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                : Colors.grey[700],
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}


void _showCreateChannelDialog(BuildContext context) {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  ChannelType selectedType = ChannelType.general;
  
  // Capture the outer context that has access to ChatBloc
  final chatBloc = context.read<ChatBloc>();
  final authBloc = context.read<AuthBloc>();
  
  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (builderContext, setState) => AlertDialog(
        title: const Text('Create Channel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Channel Name',
                hintText: 'e.g., general',
                prefixText: '# ',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What is this channel about?',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ChannelType>(
              initialValue: selectedType,
              decoration: const InputDecoration(
                labelText: 'Channel Type',
              ),
              items: ChannelType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedType = value);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Please enter a channel name')),
                );
                return;
              }
              
              final authState = authBloc.state;
              final user = authState.maybeWhen(
                authenticated: (user) => user,
                orElse: () => null,
              );
              
              if (user == null || chatBloc.state.selectedServer == null) return;
              
              // Get all server members to add to channel
              final serverMembers = chatBloc.state.selectedServer!.members;
              
              final channel = Channel(
                id: '',
                name: nameController.text.trim(),
                description: descriptionController.text.trim(),
                type: selectedType,
                serverId: chatBloc.state.selectedServer!.id,
                createdBy: user.id,
                createdAt: DateTime.now(),
                members: serverMembers, // Add all server members
                moderators: [],
                privilegedMembers: [],
                settings: const ChannelSettings(),
                isPrivate: false,
              );
              
              chatBloc.add(CreateChannel(channel));
              Navigator.pop(dialogContext);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Channel created!')),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    ),
  );
}

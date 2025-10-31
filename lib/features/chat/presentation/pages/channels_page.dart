import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';

class ChannelsPage extends StatelessWidget {
  const ChannelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    
    return authState.maybeWhen(
      authenticated: (user) => Scaffold(
        appBar: AppBar(
          title: const Text('Channels'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            if (user.isAdmin)
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showCreateChannelDialog(context),
              ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                if (user.isAdmin) {
                  context.go('/channels/manage');
                }
              },
            ),
          ],
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('channels')
              .where('isActive', isEqualTo: true)
              .where('memberIds', arrayContains: user.id)
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final channels = snapshot.data?.docs ?? [];

            if (channels.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.forum, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No channels yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                    if (user.isAdmin) ...[
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showCreateChannelDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Create Channel'),
                      ),
                    ],
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: channels.length,
              itemBuilder: (context, index) {
                final channel = channels[index];
                final data = channel.data() as Map<String, dynamic>;
                final isModerator = (data['moderatorIds'] as List?)?.contains(user.id) ?? false;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        data['name']?[0]?.toUpperCase() ?? '#',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          '# ${data['name'] ?? 'Unknown'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (isModerator && !user.isAdmin)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.shield,
                              size: 16,
                              color: Colors.orange[700],
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      data['description'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (user.isAdmin || isModerator)
                          IconButton(
                            icon: const Icon(Icons.settings, size: 20),
                            onPressed: () => _showChannelSettings(context, channel.id, data),
                          ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () {
                      context.go('/channels/${channel.id}');
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      orElse: () => const Scaffold(
        body: Center(child: Text('Not authenticated')),
      ),
    );
  }

  void _showCreateChannelDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Channel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Channel Name',
                hintText: 'general-chat',
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What is this channel about?',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;

              final authState = context.read<AuthBloc>().state;
              authState.maybeWhen(
                authenticated: (user) async {
                  await FirebaseFirestore.instance.collection('channels').add({
                    'name': nameController.text.trim(),
                    'description': descController.text.trim(),
                    'classId': 'all',
                    'memberIds': [],
                    'moderatorIds': [],
                    'createdAt': FieldValue.serverTimestamp(),
                    'createdBy': user.id,
                    'isActive': true,
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Channel created successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                orElse: () {},
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showChannelSettings(BuildContext context, String channelId, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '# ${data['name']}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              data['description'] ?? '',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Manage Members'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                context.go('/channels/$channelId/members');
              },
            ),
            ListTile(
              leading: const Icon(Icons.shield),
              title: const Text('Manage Moderators'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                context.go('/channels/$channelId/moderators');
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Channel'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement edit
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Channel', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Channel'),
                    content: const Text('Are you sure? This cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await FirebaseFirestore.instance
                      .collection('channels')
                      .doc(channelId)
                      .update({'isActive': false});
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Channel deleted')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

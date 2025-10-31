import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/user_search_dialog.dart';

class MemberManagementDialog extends StatefulWidget {
  final Server server;
  final ChatBloc chatBloc;

  const MemberManagementDialog({
    super.key,
    required this.server,
    required this.chatBloc,
  });

  @override
  State<MemberManagementDialog> createState() => _MemberManagementDialogState();
}

class _MemberManagementDialogState extends State<MemberManagementDialog> {
  Map<String, String> _userNames = {}; // Cache user names

  @override
  void initState() {
    super.initState();
    _loadUserNames();
  }

  Future<void> _loadUserNames() async {
    final firestore = FirebaseFirestore.instance;
    final names = <String, String>{};

    for (var userId in widget.server.members) {
      try {
        final doc = await firestore.collection('users').doc(userId).get();
        if (doc.exists) {
          names[userId] = doc.data()?['displayName'] ?? userId;
        } else {
          names[userId] = userId;
        }
      } catch (e) {
        names[userId] = userId;
      }
    }

    if (mounted) {
      setState(() {
        _userNames = names;
      });
    }
  }

  void _showUserSearch() {
    showDialog(
      context: context,
      builder: (context) => UserSearchDialog(
        onUserSelected: (userId, userName) {
          _addMember(userId, userName);
        },
      ),
    );
  }

  Future<void> _addMember(String userId, String userName) async {
    // Check if user already exists
    if (widget.server.members.contains(userId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User is already a member')),
      );
      return;
    }

    // Update server with new member
    final updatedServer = widget.server.copyWith(
      members: [...widget.server.members, userId],
    );

    widget.chatBloc.add(UpdateServer(updatedServer));
    
    // Add member to all channels in this server
    try {
      final firestore = FirebaseFirestore.instance;
      final channelsSnapshot = await firestore
          .collection('channels')
          .where('serverId', isEqualTo: widget.server.id)
          .get();

      // Add user to each channel's members array
      for (var doc in channelsSnapshot.docs) {
        await doc.reference.update({
          'members': FieldValue.arrayUnion([userId]),
        });
      }
    } catch (e) {
      print('Error adding member to channels: $e');
    }
    
    setState(() {
      _userNames[userId] = userName;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$userName added to server and all channels')),
      );
    }
  }

  Future<void> _removeMember(String userId) async {
    final updatedServer = widget.server.copyWith(
      members: widget.server.members.where((id) => id != userId).toList(),
      privilegedMembers: widget.server.privilegedMembers.where((id) => id != userId).toList(),
    );

    widget.chatBloc.add(UpdateServer(updatedServer));
    
    // Remove member from all channels in this server
    try {
      final firestore = FirebaseFirestore.instance;
      final channelsSnapshot = await firestore
          .collection('channels')
          .where('serverId', isEqualTo: widget.server.id)
          .get();

      // Remove user from each channel's members array
      for (var doc in channelsSnapshot.docs) {
        await doc.reference.update({
          'members': FieldValue.arrayRemove([userId]),
        });
      }
    } catch (e) {
      print('Error removing member from channels: $e');
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member removed from server and all channels')),
      );
    }
  }

  void _togglePrivileged(String userId) {
    final isPrivileged = widget.server.privilegedMembers.contains(userId);
    final updatedServer = widget.server.copyWith(
      privilegedMembers: isPrivileged
          ? widget.server.privilegedMembers.where((id) => id != userId).toList()
          : [...widget.server.privilegedMembers, userId],
    );

    widget.chatBloc.add(UpdateServer(updatedServer));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isPrivileged
              ? 'Privilege revoked'
              : 'Privilege granted - can create channels',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Manage Members'),
      content: SizedBox(
        width: 500,
        height: 500,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add Member Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _showUserSearch,
                icon: const Icon(Icons.person_add),
                label: const Text('Search & Add Member'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Members List
            Text(
              'Members (${widget.server.members.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: widget.server.members.length,
                itemBuilder: (context, index) {
                  final userId = widget.server.members[index];
                  final isAdmin = widget.server.admins.contains(userId);
                  final isPrivileged =
                      widget.server.privilegedMembers.contains(userId);

                  final userName = _userNames[userId] ?? userId;
                  
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(userName.substring(0, 1).toUpperCase()),
                      ),
                      title: Text(
                        userName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (userName != userId)
                            Text(
                              userId,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Chip(
                            label: Text(
                              isAdmin
                                  ? 'Admin'
                                  : isPrivileged
                                      ? 'Privileged'
                                      : 'Member',
                              style: const TextStyle(fontSize: 11),
                            ),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                      trailing: isAdmin
                          ? const Chip(
                              label: Text('Admin'),
                              backgroundColor: Colors.blue,
                            )
                          : PopupMenuButton<String>(
                              onSelected: (value) {
                                switch (value) {
                                  case 'privilege':
                                    _togglePrivileged(userId);
                                    break;
                                  case 'remove':
                                    _removeMember(userId);
                                    break;
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'privilege',
                                  child: Row(
                                    children: [
                                      Icon(
                                        isPrivileged
                                            ? Icons.remove_circle_outline
                                            : Icons.add_circle_outline,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        isPrivileged
                                            ? 'Revoke Privilege'
                                            : 'Grant Privilege',
                                      ),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text(
                                        'Remove Member',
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
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

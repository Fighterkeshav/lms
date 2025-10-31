import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';

class DebugChatButton extends StatelessWidget {
  const DebugChatButton({super.key});

  Future<void> _runDiagnostics(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    final chatState = context.read<ChatBloc>().state;
    final userId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => 'unknown',
    );

    print('\n========== CHAT DIAGNOSTICS ==========');
    print('Current User ID: $userId');
    print('Selected Server: ${chatState.selectedServer?.id}');
    print('Selected Channel: ${chatState.selectedChannel?.id}');
    print('Loaded Servers: ${chatState.servers.length}');
    print('Loaded Channels: ${chatState.channels.length}');

    try {
      final firestore = FirebaseFirestore.instance;

      // Check servers
      print('\n--- Checking Servers ---');
      final serversSnapshot = await firestore.collection('servers').get();
      print('Total servers in Firestore: ${serversSnapshot.docs.length}');

      for (var doc in serversSnapshot.docs) {
        final data = doc.data();
        final members = List<String>.from(data['members'] ?? []);
        print('Server: ${data['name']} (${doc.id})');
        print('  Members: ${members.length} - $members');
        print('  User is member: ${members.contains(userId)}');
      }

      // Check channels
      print('\n--- Checking Channels ---');
      final channelsSnapshot = await firestore.collection('channels').get();
      print('Total channels in Firestore: ${channelsSnapshot.docs.length}');

      for (var doc in channelsSnapshot.docs) {
        final data = doc.data();
        final members = List<String>.from(data['members'] ?? []);
        print('Channel: ${data['name']} (${doc.id})');
        print('  Server ID: ${data['serverId']}');
        print('  Members: ${members.length} - $members');
        print('  User is member: ${members.contains(userId)}');
        print('  Created At: ${data['createdAt']}');
      }

      // Check messages
      print('\n--- Checking Messages ---');
      final messagesSnapshot = await firestore.collection('messages').get();
      print('Total messages in Firestore: ${messagesSnapshot.docs.length}');

      print('\n========== END DIAGNOSTICS ==========\n');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Diagnostics printed to console'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error running diagnostics: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _runDiagnostics(context),
      icon: const Icon(Icons.bug_report),
      label: const Text('Debug Chat'),
      backgroundColor: Colors.orange,
    );
  }
}

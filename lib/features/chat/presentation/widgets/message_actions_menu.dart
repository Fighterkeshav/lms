import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/emoji_picker_widget.dart';

class MessageActionsMenu extends StatelessWidget {
  final Message message;
  final Function(String)? onEdit;

  const MessageActionsMenu({
    super.key,
    required this.message,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => null,
    );

    final isOwnMessage = currentUserId == message.senderId;

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, size: 18),
      onSelected: (value) async {
        switch (value) {
          case 'react':
            _showEmojiPicker(context);
            break;
          case 'edit':
            if (onEdit != null) {
              onEdit!(message.content);
            }
            break;
          case 'delete':
            _showDeleteConfirmation(context);
            break;
          case 'copy':
            // TODO: Implement copy to clipboard
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'react',
          child: Row(
            children: [
              Icon(Icons.emoji_emotions_outlined),
              SizedBox(width: 12),
              Text('Add Reaction'),
            ],
          ),
        ),
        if (isOwnMessage && !message.isDeleted) ...[
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined),
                SizedBox(width: 12),
                Text('Edit Message'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, color: Colors.red),
                SizedBox(width: 12),
                Text('Delete Message', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        if (!message.isDeleted)
          const PopupMenuItem(
            value: 'copy',
            child: Row(
              children: [
                Icon(Icons.copy_outlined),
                SizedBox(width: 12),
                Text('Copy Text'),
              ],
            ),
          ),
      ],
    );
  }

  void _showEmojiPicker(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => null,
    );

    if (currentUserId == null) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => EmojiPickerWidget(
        onEmojiSelected: (emoji) {
          context.read<ChatBloc>().add(
                AddReaction(message.id, emoji, currentUserId),
              );
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ChatBloc>().add(DeleteMessage(message.id));
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

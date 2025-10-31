import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';

class EditMessageDialog extends StatefulWidget {
  final Message message;

  const EditMessageDialog({
    super.key,
    required this.message,
  });

  @override
  State<EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<EditMessageDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.message.content);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveEdit() {
    if (_controller.text.trim().isEmpty) return;
    if (_controller.text.trim() == widget.message.content) {
      Navigator.pop(context);
      return;
    }

    final updatedMessage = widget.message.copyWith(
      content: _controller.text.trim(),
      isEdited: true,
      editedAt: DateTime.now(),
    );

    context.read<ChatBloc>().add(UpdateMessage(updatedMessage));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Message'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: null,
        decoration: const InputDecoration(
          hintText: 'Enter your message',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saveEdit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

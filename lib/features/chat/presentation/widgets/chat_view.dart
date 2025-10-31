import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/message_input.dart';

class ChatView extends StatelessWidget {
  final VoidCallback onToggleChannelList;
  final bool isChannelListCollapsed;

  const ChatView({
    super.key,
    required this.onToggleChannelList,
    required this.isChannelListCollapsed,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final channel = state.selectedChannel;
        
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
          ),
          child: Column(
            children: [
              // Channel Header
              Container(
                height: 64,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Back button for mobile or collapse button for desktop
                    IconButton(
                      icon: Icon(
                        isMobile 
                            ? Icons.arrow_back_rounded 
                            : (isChannelListCollapsed 
                                ? Icons.chevron_right_rounded 
                                : Icons.chevron_left_rounded),
                        size: 22,
                      ),
                      onPressed: () {
                        if (isMobile) {
                          // On mobile, go back to channel list
                          context.read<ChatBloc>().add(
                            const SelectChannel(''), // Deselect channel
                          );
                        } else {
                          onToggleChannelList();
                        }
                      },
                      tooltip: isMobile 
                          ? 'Back' 
                          : (isChannelListCollapsed ? 'Show channels' : 'Hide channels'),
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    SizedBox(width: isMobile ? 4 : 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.tag,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            channel?.name ?? '',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          if (channel?.description.isNotEmpty ?? false)
                            Text(
                              channel!.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search_rounded, size: 22),
                      onPressed: () {
                        // Implement search
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.more_vert_rounded, size: 22),
                      onPressed: () {
                        // Show channel menu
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
              
              // Messages List
              Expanded(
                child: state.messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer
                                    .withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 64,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No messages yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Be the first to send a message!',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final message = state.messages[index];
                          final authState = context.read<AuthBloc>().state;
                          final currentUserId = authState.maybeWhen(
                            authenticated: (user) => user.id,
                            orElse: () => '',
                          );
                          
                          return MessageBubble(
                            message: message,
                            isCurrentUser: message.senderId == currentUserId,
                          );
                        },
                      ),
              ),
              
              // Message Input
              const MessageInput(),
            ],
          ),
        );
      },
    );
  }
}

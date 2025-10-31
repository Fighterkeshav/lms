import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/core/di/injection_container.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/server_list.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/channel_list.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/chat_view.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/member_list.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/admin_panel.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/create_server_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/create_channel_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/server_settings_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/channel_settings_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/member_management_dialog.dart';
import 'package:flutter_lms/core/utils/navigation_helper.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final authState = context.read<AuthBloc>().state;
        final userId = authState.maybeWhen(
          authenticated: (user) => user.id,
          orElse: () => '',
        );
        
        return getIt<ChatBloc>()..add(LoadUserServers(userId));
      },
      child: const ChatPageView(),
    );
  }
}

class ChatPageView extends StatefulWidget {
  const ChatPageView({super.key});

  @override
  State<ChatPageView> createState() => _ChatPageViewState();
}

class _ChatPageViewState extends State<ChatPageView> {
  bool _isChannelListCollapsed = false;

  void _toggleChannelList() {
    setState(() {
      _isChannelListCollapsed = !_isChannelListCollapsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, chatState) {
        // Show channel name in AppBar on mobile when channel is selected
        final appBarTitle = isMobile && chatState.selectedChannel != null
            ? '# ${chatState.selectedChannel!.name}'
            : 'Chat';
        
        return Scaffold(
          appBar: AppBar(
            title: Text(appBarTitle),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                // On mobile, if channel is selected, go back to channel list
                if (isMobile && chatState.selectedChannel != null) {
                  context.read<ChatBloc>().add(const SelectChannel(''));
                } else {
                  final user = authState.maybeWhen(
                    authenticated: (user) => user,
                    orElse: () => null,
                  );
                  NavigationHelper.navigateBack(context, user);
                }
              },
            ),
            actions: [
              // Show create server button only for admins
              if (authState.maybeWhen(
                authenticated: (user) => user.isAdmin,
                orElse: () => false,
              ))
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Create Server',
                  onPressed: () => _showCreateServerDialog(context),
                ),
            ],
          ),
          floatingActionButton: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
          final authState = context.read<AuthBloc>().state;
          final currentUserId = authState.maybeWhen(
            authenticated: (user) => user.id,
            orElse: () => null,
          );
          final isAdmin = state.selectedServer?.admins.contains(currentUserId) ?? false;
          final screenWidth = MediaQuery.of(context).size.width;

          // Show admin menu button on smaller screens
          if (isAdmin && state.selectedServer != null && screenWidth <= 1400) {
            return FloatingActionButton(
              onPressed: () => _showAdminMenu(context, state),
              tooltip: 'Admin Menu',
              child: const Icon(Icons.admin_panel_settings),
            );
          }

          // Show create server button if no server exists
          if (authState.maybeWhen(
            authenticated: (user) => user.isAdmin,
            orElse: () => false,
          ) && state.servers.isEmpty) {
            return FloatingActionButton(
              onPressed: () => _showCreateServerDialog(context),
              tooltip: 'Create Server',
              child: const Icon(Icons.add),
            );
          }

              return const SizedBox.shrink();
            },
          ),
          body: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, bodyState) {
            if (bodyState.isLoading && bodyState.servers.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (bodyState.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      bodyState.error!,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            if (bodyState.servers.isEmpty) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primaryContainer
                              .withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.groups_rounded,
                          size: 80,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'No servers available',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ask your admin to create a server',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final authState = context.read<AuthBloc>().state;
            final currentUserId = authState.maybeWhen(
              authenticated: (user) => user.id,
              orElse: () => null,
            );
            final isAdmin = bodyState.selectedServer?.admins.contains(currentUserId) ?? false;
            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 600;

            // Mobile layout - show one view at a time
            if (isMobile) {
              // Show chat view if channel is selected
              if (bodyState.selectedChannel != null) {
                return ChatView(
                  onToggleChannelList: _toggleChannelList,
                  isChannelListCollapsed: _isChannelListCollapsed,
                );
              }
              
              // Show channel list if server is selected
              if (bodyState.selectedServer != null) {
                return Row(
                  children: const [
                    ServerList(),
                    Expanded(child: ChannelList()),
                  ],
                );
              }
              
              // Show only server list
              return const ServerList();
            }

            // Desktop layout - show multiple panels
            return Row(
              children: [
                // Server List (Left Sidebar) - Always visible
                const ServerList(),
                
                // Channel List (Middle Sidebar) - Show if server selected
                if (bodyState.selectedServer != null && !_isChannelListCollapsed) 
                  const ChannelList(),
                
                // Chat View (Main Area) - Only show if channel is selected
                if (bodyState.selectedChannel != null)
                  Expanded(
                    child: ChatView(
                      onToggleChannelList: _toggleChannelList,
                      isChannelListCollapsed: _isChannelListCollapsed,
                    ),
                  )
                else if (bodyState.selectedServer != null && bodyState.channels.isNotEmpty)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer
                                    .withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.forum_rounded,
                                size: 80,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Select a channel to start chatting',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Choose a channel from the list',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                
                // Admin Panel (Right Sidebar) - Only on large screens for admins
                if (isAdmin && 
                    bodyState.selectedServer != null && 
                    screenWidth > 1400)
                  const AdminPanel()
                // Member List (Right Sidebar) - Only on very large screens for non-admins
                else if (!isAdmin &&
                    bodyState.selectedChannel != null &&
                    screenWidth > 1600)
                  const MemberList(),
              ],
            );
          },
        ),
      );
    },
  );
}
}


void _showCreateServerDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const CreateServerDialog(),
  );
}

void _showAdminMenu(BuildContext context, ChatState state) {
  // Capture ChatBloc before showing bottom sheet
  final chatBloc = context.read<ChatBloc>();
  
  showModalBottomSheet(
    context: context,
    builder: (bottomSheetContext) => Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Admin Menu',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Create Server'),
            onTap: () {
              Navigator.pop(bottomSheetContext);
              showDialog(
                context: context,
                builder: (context) => const CreateServerDialog(),
              );
            },
          ),
          if (state.selectedServer != null) ...[
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Server Settings'),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                showDialog(
                  context: context,
                  builder: (context) =>
                      ServerSettingsDialog(server: state.selectedServer!),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Manage Members'),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                showDialog(
                  context: context,
                  builder: (context) => MemberManagementDialog(
                    server: state.selectedServer!,
                    chatBloc: chatBloc,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Create Channel'),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                showDialog(
                  context: context,
                  builder: (context) =>
                      CreateChannelDialog(serverId: state.selectedServer!.id),
                );
              },
            ),
            if (state.selectedChannel != null)
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Channel Settings'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  showDialog(
                    context: context,
                    builder: (context) =>
                        ChannelSettingsDialog(channel: state.selectedChannel!),
                  );
                },
              ),
          ],
        ],
      ),
    ),
  );
}

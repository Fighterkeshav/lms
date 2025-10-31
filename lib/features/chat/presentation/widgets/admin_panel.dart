import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/create_channel_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/create_server_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/member_management_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/server_settings_dialog.dart';
import 'package:flutter_lms/features/chat/presentation/widgets/channel_settings_dialog.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final authState = context.read<AuthBloc>().state;
        final currentUserId = authState.maybeWhen(
          authenticated: (user) => user.id,
          orElse: () => null,
        );

        if (currentUserId == null) {
          return const SizedBox.shrink();
        }

        final isAdmin = state.selectedServer?.admins.contains(currentUserId) ?? false;

        if (!isAdmin) {
          return const SizedBox.shrink();
        }

        return Container(
          width: 320,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              left: BorderSide(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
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
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.admin_panel_settings_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Admin Panel',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),

              // Server Management
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Server Management',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 12),
                    _AdminButton(
                      icon: Icons.add,
                      label: 'Create Server',
                      onTap: () => _showCreateServerDialog(context),
                    ),
                    if (state.selectedServer != null) ...[
                      _AdminButton(
                        icon: Icons.settings,
                        label: 'Server Settings',
                        onTap: () => _showServerSettingsDialog(context, state),
                      ),
                      _AdminButton(
                        icon: Icons.people,
                        label: 'Manage Members',
                        onTap: () => _showMemberManagementDialog(context, state),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Channel Management
                    Text(
                      'Channel Management',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 12),
                    if (state.selectedServer != null) ...[
                      _AdminButton(
                        icon: Icons.add_circle_outline,
                        label: 'Create Channel',
                        onTap: () => _showCreateChannelDialog(context, state),
                      ),
                      if (state.selectedChannel != null)
                        _AdminButton(
                          icon: Icons.settings_outlined,
                          label: 'Channel Settings',
                          onTap: () => _showChannelSettingsDialog(context, state),
                        ),
                    ],
                    const SizedBox(height: 24),

                    // Statistics
                    if (state.selectedServer != null) ...[
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 12),
                      _StatCard(
                        icon: Icons.people_outline,
                        label: 'Members',
                        value: '${state.selectedServer!.members.length}',
                      ),
                      _StatCard(
                        icon: Icons.tag,
                        label: 'Channels',
                        value: '${state.channels.length}',
                      ),
                      if (state.selectedChannel != null)
                        _StatCard(
                          icon: Icons.message_outlined,
                          label: 'Messages',
                          value: '${state.selectedChannel!.messageCount}',
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateServerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateServerDialog(),
    );
  }

  void _showServerSettingsDialog(BuildContext context, ChatState state) {
    showDialog(
      context: context,
      builder: (context) => ServerSettingsDialog(server: state.selectedServer!),
    );
  }

  void _showMemberManagementDialog(BuildContext context, ChatState state) {
    final chatBloc = context.read<ChatBloc>();
    showDialog(
      context: context,
      builder: (context) => MemberManagementDialog(
        server: state.selectedServer!,
        chatBloc: chatBloc,
      ),
    );
  }

  void _showCreateChannelDialog(BuildContext context, ChatState state) {
    showDialog(
      context: context,
      builder: (context) => CreateChannelDialog(serverId: state.selectedServer!.id),
    );
  }

  void _showChannelSettingsDialog(BuildContext context, ChatState state) {
    showDialog(
      context: context,
      builder: (context) => ChannelSettingsDialog(channel: state.selectedChannel!),
    );
  }
}

class _AdminButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AdminButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
            Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 22,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

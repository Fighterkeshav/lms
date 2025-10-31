class ServerEntity {
  final String id;
  final String name;
  final String description;
  final String? icon;
  final String schoolId;
  final DateTime createdAt;
  final List<String> admins;
  final List<String> moderators; // Teachers
  final List<String> members; // Students
  final List<String> privilegedMembers; // Can create channels
  final ServerSettings settings;
  final List<String> channelIds;
  final bool isPublic; // All students auto-join vs invitation only

  const ServerEntity({
    required this.id,
    required this.name,
    required this.description,
    this.icon,
    required this.schoolId,
    required this.createdAt,
    required this.admins,
    required this.moderators,
    required this.members,
    required this.privilegedMembers,
    required this.settings,
    required this.channelIds,
    this.isPublic = false,
  });
}

class ServerSettings {
  final bool allowStudentChannelCreation;
  final bool requireInvitation;
  final bool moderationEnabled;
  final bool autoModeration; // AI-based content filtering
  final List<String> allowedRoles; // Which roles can join
  final int maxChannels;
  final int maxMembersPerChannel;

  const ServerSettings({
    this.allowStudentChannelCreation = false,
    this.requireInvitation = true,
    this.moderationEnabled = true,
    this.autoModeration = true,
    this.allowedRoles = const ['learner'],
    this.maxChannels = 50,
    this.maxMembersPerChannel = 500,
  });

  Map<String, dynamic> toJson() => {
        'allowStudentChannelCreation': allowStudentChannelCreation,
        'requireInvitation': requireInvitation,
        'moderationEnabled': moderationEnabled,
        'autoModeration': autoModeration,
        'allowedRoles': allowedRoles,
        'maxChannels': maxChannels,
        'maxMembersPerChannel': maxMembersPerChannel,
      };

  factory ServerSettings.fromJson(Map<String, dynamic> json) =>
      ServerSettings(
        allowStudentChannelCreation:
            json['allowStudentChannelCreation'] ?? false,
        requireInvitation: json['requireInvitation'] ?? true,
        moderationEnabled: json['moderationEnabled'] ?? true,
        autoModeration: json['autoModeration'] ?? true,
        allowedRoles: List<String>.from(json['allowedRoles'] ?? ['learner']),
        maxChannels: json['maxChannels'] ?? 50,
        maxMembersPerChannel: json['maxMembersPerChannel'] ?? 500,
      );
}

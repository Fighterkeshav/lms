class ChannelEntity {
  final String id;
  final String name;
  final String description;
  final String? icon;
  final ChannelType type;
  final String serverId; // Like Discord servers
  final String createdBy;
  final DateTime createdAt;
  final List<String> members;
  final List<String> moderators; // Teachers (hidden from students)
  final List<String> privilegedMembers; // Can create sub-channels
  final ChannelSettings settings;
  final bool isPrivate;
  final int messageCount;
  final DateTime? lastMessageAt;

  const ChannelEntity({
    required this.id,
    required this.name,
    required this.description,
    this.icon,
    required this.type,
    required this.serverId,
    required this.createdBy,
    required this.createdAt,
    required this.members,
    required this.moderators,
    required this.privilegedMembers,
    required this.settings,
    required this.isPrivate,
    this.messageCount = 0,
    this.lastMessageAt,
  });
}

enum ChannelType {
  text,
  announcement, // Only admins/teachers can post
  general, // Everyone can post
  study, // Study groups
  project, // Project collaboration
  social, // Social/casual chat
}

class ChannelSettings {
  final bool allowStudentMessages;
  final bool allowFileSharing;
  final bool allowReactions;
  final bool requireApproval; // Messages need approval
  final int? messageRateLimit; // Messages per minute
  final List<String> bannedWords;
  final bool allowThreads;

  const ChannelSettings({
    this.allowStudentMessages = true,
    this.allowFileSharing = true,
    this.allowReactions = true,
    this.requireApproval = false,
    this.messageRateLimit,
    this.bannedWords = const [],
    this.allowThreads = true,
  });

  Map<String, dynamic> toJson() => {
        'allowStudentMessages': allowStudentMessages,
        'allowFileSharing': allowFileSharing,
        'allowReactions': allowReactions,
        'requireApproval': requireApproval,
        'messageRateLimit': messageRateLimit,
        'bannedWords': bannedWords,
        'allowThreads': allowThreads,
      };

  factory ChannelSettings.fromJson(Map<String, dynamic> json) =>
      ChannelSettings(
        allowStudentMessages: json['allowStudentMessages'] ?? true,
        allowFileSharing: json['allowFileSharing'] ?? true,
        allowReactions: json['allowReactions'] ?? true,
        requireApproval: json['requireApproval'] ?? false,
        messageRateLimit: json['messageRateLimit'],
        bannedWords: List<String>.from(json['bannedWords'] ?? []),
        allowThreads: json['allowThreads'] ?? true,
      );
}

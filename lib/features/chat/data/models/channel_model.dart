import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';

class ChannelModel {
  static Channel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Channel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      icon: data['icon'],
      type: ChannelType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => ChannelType.text,
      ),
      serverId: data['serverId'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      members: List<String>.from(data['members'] ?? []),
      moderators: List<String>.from(data['moderators'] ?? []),
      privilegedMembers: List<String>.from(data['privilegedMembers'] ?? []),
      settings: ChannelSettings(
        allowStudentMessages: data['settings']?['allowStudentMessages'] ?? true,
        allowFileSharing: data['settings']?['allowFileSharing'] ?? true,
        allowReactions: data['settings']?['allowReactions'] ?? true,
        requireApproval: data['settings']?['requireApproval'] ?? false,
        messageRateLimit: data['settings']?['messageRateLimit'],
        bannedWords: List<String>.from(data['settings']?['bannedWords'] ?? []),
        allowThreads: data['settings']?['allowThreads'] ?? true,
      ),
      isPrivate: data['isPrivate'] ?? false,
      messageCount: data['messageCount'] ?? 0,
      lastMessageAt: data['lastMessageAt'] != null
          ? (data['lastMessageAt'] as Timestamp).toDate()
          : null,
    );
  }

  static Map<String, dynamic> toFirestore(Channel channel) {
    return {
      'name': channel.name,
      'description': channel.description,
      'icon': channel.icon,
      'type': channel.type.name,
      'serverId': channel.serverId,
      'createdBy': channel.createdBy,
      'createdAt': Timestamp.fromDate(channel.createdAt),
      'members': channel.members,
      'moderators': channel.moderators,
      'privilegedMembers': channel.privilegedMembers,
      'settings': {
        'allowStudentMessages': channel.settings.allowStudentMessages,
        'allowFileSharing': channel.settings.allowFileSharing,
        'allowReactions': channel.settings.allowReactions,
        'requireApproval': channel.settings.requireApproval,
        'messageRateLimit': channel.settings.messageRateLimit,
        'bannedWords': channel.settings.bannedWords,
        'allowThreads': channel.settings.allowThreads,
      },
      'isPrivate': channel.isPrivate,
      'messageCount': channel.messageCount,
      'lastMessageAt': channel.lastMessageAt != null
          ? Timestamp.fromDate(channel.lastMessageAt!)
          : null,
    };
  }
}

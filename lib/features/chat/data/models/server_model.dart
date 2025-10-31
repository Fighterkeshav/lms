import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';

class ServerModel {
  static Server fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Server(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      icon: data['icon'],
      schoolId: data['schoolId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      admins: List<String>.from(data['admins'] ?? []),
      moderators: List<String>.from(data['moderators'] ?? []),
      members: List<String>.from(data['members'] ?? []),
      privilegedMembers: List<String>.from(data['privilegedMembers'] ?? []),
      settings: ServerSettings(
        allowStudentChannelCreation: data['settings']?['allowStudentChannelCreation'] ?? false,
        requireInvitation: data['settings']?['requireInvitation'] ?? false,
        moderationEnabled: data['settings']?['moderationEnabled'] ?? true,
        autoModeration: data['settings']?['autoModeration'] ?? true,
        allowedRoles: List<String>.from(data['settings']?['allowedRoles'] ?? []),
        maxChannels: data['settings']?['maxChannels'] ?? 50,
        maxMembersPerChannel: data['settings']?['maxMembersPerChannel'] ?? 100,
      ),
      channelIds: List<String>.from(data['channelIds'] ?? []),
      isPublic: data['isPublic'] ?? false,
    );
  }

  static Map<String, dynamic> toFirestore(Server server) {
    return {
      'name': server.name,
      'description': server.description,
      'icon': server.icon,
      'schoolId': server.schoolId,
      'createdAt': Timestamp.fromDate(server.createdAt),
      'admins': server.admins,
      'moderators': server.moderators,
      'members': server.members,
      'privilegedMembers': server.privilegedMembers,
      'settings': {
        'allowStudentChannelCreation': server.settings.allowStudentChannelCreation,
        'requireInvitation': server.settings.requireInvitation,
        'moderationEnabled': server.settings.moderationEnabled,
        'autoModeration': server.settings.autoModeration,
        'allowedRoles': server.settings.allowedRoles,
        'maxChannels': server.settings.maxChannels,
        'maxMembersPerChannel': server.settings.maxMembersPerChannel,
      },
      'channelIds': server.channelIds,
      'isPublic': server.isPublic,
    };
  }
}

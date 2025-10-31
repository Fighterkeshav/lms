import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/chat/data/models/channel_model.dart';
import 'package:flutter_lms/features/chat/data/models/message_model.dart';
import 'package:flutter_lms/features/chat/data/models/server_model.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';
import 'package:flutter_lms/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepositoryImpl(this._firestore);

  @override
  Future<Either<Failure, Server>> createServer(Server server) async {
    try {
      final docRef = await _firestore.collection('servers').add(
            ServerModel.toFirestore(server),
          );
      
      final doc = await docRef.get();
      return Right(ServerModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Server>>> getUserServers(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('servers')
          .where('members', arrayContains: userId)
          .get();
      
      final servers = snapshot.docs
          .map((doc) => ServerModel.fromFirestore(doc))
          .toList();
      
      return Right(servers);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Server>> getServer(String serverId) async {
    try {
      final doc = await _firestore.collection('servers').doc(serverId).get();
      
      if (!doc.exists) {
        return Left(ServerFailure('Server not found'));
      }
      
      return Right(ServerModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateServer(Server server) async {
    try {
      await _firestore
          .collection('servers')
          .doc(server.id)
          .update(ServerModel.toFirestore(server));
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteServer(String serverId) async {
    try {
      await _firestore.collection('servers').doc(serverId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMemberToServer(
    String serverId,
    String userId,
  ) async {
    try {
      await _firestore.collection('servers').doc(serverId).update({
        'members': FieldValue.arrayUnion([userId]),
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeMemberFromServer(
    String serverId,
    String userId,
  ) async {
    try {
      await _firestore.collection('servers').doc(serverId).update({
        'members': FieldValue.arrayRemove([userId]),
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Channel>> createChannel(Channel channel) async {
    try {
      final docRef = await _firestore.collection('channels').add(
            ChannelModel.toFirestore(channel),
          );
      
      // Add channel ID to server
      await _firestore.collection('servers').doc(channel.serverId).update({
        'channelIds': FieldValue.arrayUnion([docRef.id]),
      });
      
      final doc = await docRef.get();
      return Right(ChannelModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Channel>>> getServerChannels(
    String serverId,
  ) async {
    try {
      QuerySnapshot snapshot;
      
      try {
        // Try with orderBy first (requires composite index)
        snapshot = await _firestore
            .collection('channels')
            .where('serverId', isEqualTo: serverId)
            .orderBy('createdAt')
            .get();
      } catch (indexError) {
        // Fallback: query without orderBy if index doesn't exist
        print('Firestore index not found, using fallback query: $indexError');
        snapshot = await _firestore
            .collection('channels')
            .where('serverId', isEqualTo: serverId)
            .get();
      }
      
      final channels = snapshot.docs
          .map((doc) {
            try {
              return ChannelModel.fromFirestore(doc);
            } catch (e) {
              print('Error parsing channel ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Channel>()
          .toList();
      
      print('Found ${channels.length} channels for server $serverId');
      for (var channel in channels) {
        print('  - ${channel.name} (${channel.members.length} members)');
      }
      
      // Sort in memory if we couldn't use orderBy
      channels.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      return Right(channels);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Channel>> getServerChannelsStream(String serverId) {
    return _firestore
        .collection('channels')
        .where('serverId', isEqualTo: serverId)
        .snapshots()
        .map((snapshot) {
      final channels = snapshot.docs
          .map((doc) {
            try {
              return ChannelModel.fromFirestore(doc);
            } catch (e) {
              print('Error parsing channel ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Channel>()
          .toList();
      
      // Sort by creation date
      channels.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return channels;
    });
  }

  @override
  Future<Either<Failure, Channel>> getChannel(String channelId) async {
    try {
      final doc = await _firestore.collection('channels').doc(channelId).get();
      
      if (!doc.exists) {
        return Left(ServerFailure('Channel not found'));
      }
      
      return Right(ChannelModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateChannel(Channel channel) async {
    try {
      await _firestore
          .collection('channels')
          .doc(channel.id)
          .update(ChannelModel.toFirestore(channel));
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteChannel(String channelId) async {
    try {
      final channel = await _firestore.collection('channels').doc(channelId).get();
      final serverId = channel.data()?['serverId'];
      
      await _firestore.collection('channels').doc(channelId).delete();
      
      if (serverId != null) {
        await _firestore.collection('servers').doc(serverId).update({
          'channelIds': FieldValue.arrayRemove([channelId]),
        });
      }
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addMemberToChannel(
    String channelId,
    String userId,
  ) async {
    try {
      await _firestore.collection('channels').doc(channelId).update({
        'members': FieldValue.arrayUnion([userId]),
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Message>> sendMessage(Message message) async {
    try {
      final docRef = await _firestore.collection('messages').add(
            MessageModel.toFirestore(message),
          );
      
      // Update channel message count and last message time
      await _firestore.collection('channels').doc(message.channelId).update({
        'messageCount': FieldValue.increment(1),
        'lastMessageAt': Timestamp.fromDate(message.timestamp),
      });
      
      final doc = await docRef.get();
      return Right(MessageModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Message>> getChannelMessages(String channelId) {
    return _firestore
        .collection('messages')
        .where('channelId', isEqualTo: channelId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<Either<Failure, void>> updateMessage(Message message) async {
    try {
      await _firestore
          .collection('messages')
          .doc(message.id)
          .update(MessageModel.toFirestore(message));
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'isDeleted': true,
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addReaction(
    String messageId,
    String emoji,
    String userId,
  ) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'reactions.$emoji': FieldValue.arrayUnion([userId]),
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeReaction(
    String messageId,
    String emoji,
    String userId,
  ) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'reactions.$emoji': FieldValue.arrayRemove([userId]),
      });
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> canCreateChannel(
    String userId,
    String serverId,
  ) async {
    try {
      final serverDoc = await _firestore.collection('servers').doc(serverId).get();
      final server = ServerModel.fromFirestore(serverDoc);
      
      // Admins can always create
      if (server.admins.contains(userId)) {
        return const Right(true);
      }
      
      // Check if student channel creation is allowed
      if (!server.settings.allowStudentChannelCreation) {
        return const Right(false);
      }
      
      // Check if user is privileged
      return Right(server.privilegedMembers.contains(userId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> canSendMessage(
    String userId,
    String channelId,
  ) async {
    try {
      final channelDoc = await _firestore.collection('channels').doc(channelId).get();
      final channel = ChannelModel.fromFirestore(channelDoc);
      
      // Check if user is a member
      if (!channel.members.contains(userId)) {
        return const Right(false);
      }
      
      // Check channel settings
      return Right(channel.settings.allowStudentMessages);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isModerator(
    String userId,
    String serverId,
  ) async {
    try {
      final serverDoc = await _firestore.collection('servers').doc(serverId).get();
      final server = ServerModel.fromFirestore(serverDoc);
      
      return Right(
        server.admins.contains(userId) || server.moderators.contains(userId),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

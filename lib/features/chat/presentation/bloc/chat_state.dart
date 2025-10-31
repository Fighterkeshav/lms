import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';

part 'chat_state.freezed.dart';

@freezed
class ChatState with _$ChatState {
  const factory ChatState({
    @Default([]) List<Server> servers,
    Server? selectedServer,
    @Default([]) List<Channel> channels,
    Channel? selectedChannel,
    @Default([]) List<Message> messages,
    @Default(false) bool isLoading,
    String? error,
  }) = _ChatState;
}

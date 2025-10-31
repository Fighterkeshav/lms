import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_event.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _repository;
  StreamSubscription? _messagesSubscription;
  StreamSubscription? _channelsSubscription;

  ChatBloc(this._repository) : super(const ChatState()) {
    on<LoadUserServers>(_onLoadUserServers);
    on<SelectServer>(_onSelectServer);
    on<CreateServer>(_onCreateServer);
    on<UpdateServer>(_onUpdateServer);
    on<DeleteServer>(_onDeleteServer);
    on<LoadServerChannels>(_onLoadServerChannels);
    on<SubscribeToChannels>(_onSubscribeToChannels);
    on<ChannelsUpdated>(_onChannelsUpdated);
    on<SelectChannel>(_onSelectChannel);
    on<CreateChannel>(_onCreateChannel);
    on<UpdateChannel>(_onUpdateChannel);
    on<DeleteChannel>(_onDeleteChannel);
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<UpdateMessage>(_onUpdateMessage);
    on<DeleteMessage>(_onDeleteMessage);
    on<AddReaction>(_onAddReaction);
    on<RemoveReaction>(_onRemoveReaction);
  }

  Future<void> _onLoadUserServers(
    LoadUserServers event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.getUserServers(event.userId);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (servers) {
        emit(state.copyWith(
          isLoading: false,
          servers: servers,
          selectedServer: servers.isNotEmpty ? servers.first : null,
        ));
        
        // Subscribe to channels for the first server
        if (servers.isNotEmpty) {
          add(SubscribeToChannels(servers.first.id));
        }
      },
    );
  }

  Future<void> _onSelectServer(
    SelectServer event,
    Emitter<ChatState> emit,
  ) async {
    final result = await _repository.getServer(event.serverId);
    
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (server) {
        emit(state.copyWith(selectedServer: server));
        add(SubscribeToChannels(event.serverId));
      },
    );
  }

  Future<void> _onCreateServer(
    CreateServer event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.createServer(event.server);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (server) {
        final updatedServers = [...state.servers, server];
        emit(state.copyWith(
          isLoading: false,
          servers: updatedServers,
          selectedServer: server,
        ));
      },
    );
  }

  Future<void> _onLoadServerChannels(
    LoadServerChannels event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    print('Loading channels for server: ${event.serverId}');
    final result = await _repository.getServerChannels(event.serverId);
    
    result.fold(
      (failure) {
        print('Error loading channels: ${failure.message}');
        emit(state.copyWith(
          isLoading: false,
          error: failure.message,
        ));
      },
      (channels) {
        print('Loaded ${channels.length} channels');
        emit(state.copyWith(
          isLoading: false,
          channels: channels,
          selectedChannel: channels.isNotEmpty ? channels.first : null,
        ));
      },
    );
  }

  Future<void> _onSubscribeToChannels(
    SubscribeToChannels event,
    Emitter<ChatState> emit,
  ) async {
    await _channelsSubscription?.cancel();
    
    print('Subscribing to channels for server: ${event.serverId}');
    _channelsSubscription = _repository
        .getServerChannelsStream(event.serverId)
        .listen((channels) {
      print('Channels updated: ${channels.length} channels');
      add(ChannelsUpdated(channels));
    });
  }

  void _onChannelsUpdated(
    ChannelsUpdated event,
    Emitter<ChatState> emit,
  ) {
    print('Updating channels in state: ${event.channels.length} channels');
    
    // Keep the currently selected channel if it still exists
    final currentChannel = state.selectedChannel;
    Channel? selectedChannel;
    
    if (currentChannel != null) {
      final stillExists = event.channels.any((c) => c.id == currentChannel.id);
      if (stillExists) {
        selectedChannel = currentChannel;
      } else {
        selectedChannel = event.channels.isNotEmpty ? event.channels.first : null;
      }
    } else if (event.channels.isNotEmpty) {
      selectedChannel = event.channels.first;
    }
    
    emit(state.copyWith(
      channels: event.channels,
      selectedChannel: selectedChannel,
    ));
  }

  Future<void> _onSelectChannel(
    SelectChannel event,
    Emitter<ChatState> emit,
  ) async {
    // Handle deselection (empty channelId for mobile back navigation)
    if (event.channelId.isEmpty) {
      print('Deselecting channel');
      emit(state.copyWith(selectedChannel: null));
      return;
    }
    
    print('Selecting channel: ${event.channelId}');
    final result = await _repository.getChannel(event.channelId);
    
    result.fold(
      (failure) {
        print('Error selecting channel: ${failure.message}');
        emit(state.copyWith(error: failure.message));
      },
      (channel) {
        print('Channel selected: ${channel.name}, loading messages...');
        emit(state.copyWith(selectedChannel: channel));
        add(LoadMessages(event.channelId));
      },
    );
  }

  Future<void> _onCreateChannel(
    CreateChannel event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.createChannel(event.channel);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (channel) {
        final updatedChannels = [...state.channels, channel];
        emit(state.copyWith(
          isLoading: false,
          channels: updatedChannels,
          selectedChannel: channel,
        ));
      },
    );
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    await _messagesSubscription?.cancel();
    
    print('Loading messages for channel: ${event.channelId}');
    _messagesSubscription = _repository
        .getChannelMessages(event.channelId)
        .listen((messages) {
      print('Received ${messages.length} messages');
      emit(state.copyWith(messages: messages));
    });
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    print('Sending message: ${event.message.content}');
    final result = await _repository.sendMessage(event.message);
    
    result.fold(
      (failure) {
        print('Error sending message: ${failure.message}');
        emit(state.copyWith(error: failure.message));
      },
      (message) {
        print('Message sent successfully: ${message.id}');
      }, // Message will be added via stream
    );
  }

  Future<void> _onAddReaction(
    AddReaction event,
    Emitter<ChatState> emit,
  ) async {
    await _repository.addReaction(
      event.messageId,
      event.emoji,
      event.userId,
    );
  }

  Future<void> _onRemoveReaction(
    RemoveReaction event,
    Emitter<ChatState> emit,
  ) async {
    await _repository.removeReaction(
      event.messageId,
      event.emoji,
      event.userId,
    );
  }

  Future<void> _onUpdateServer(
    UpdateServer event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.updateServer(event.server);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (_) {
        final updatedServers = state.servers.map((s) {
          return s.id == event.server.id ? event.server : s;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          servers: updatedServers,
          selectedServer: event.server,
        ));
      },
    );
  }

  Future<void> _onDeleteServer(
    DeleteServer event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.deleteServer(event.serverId);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (_) {
        final updatedServers = state.servers
            .where((s) => s.id != event.serverId)
            .toList();
        emit(state.copyWith(
          isLoading: false,
          servers: updatedServers,
          selectedServer: updatedServers.isNotEmpty ? updatedServers.first : null,
        ));
      },
    );
  }

  Future<void> _onUpdateChannel(
    UpdateChannel event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.updateChannel(event.channel);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (_) {
        final updatedChannels = state.channels.map((c) {
          return c.id == event.channel.id ? event.channel : c;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          channels: updatedChannels,
          selectedChannel: event.channel,
        ));
      },
    );
  }

  Future<void> _onDeleteChannel(
    DeleteChannel event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    final result = await _repository.deleteChannel(event.channelId);
    
    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: failure.message,
      )),
      (_) {
        final updatedChannels = state.channels
            .where((c) => c.id != event.channelId)
            .toList();
        emit(state.copyWith(
          isLoading: false,
          channels: updatedChannels,
          selectedChannel: updatedChannels.isNotEmpty ? updatedChannels.first : null,
        ));
      },
    );
  }

  Future<void> _onUpdateMessage(
    UpdateMessage event,
    Emitter<ChatState> emit,
  ) async {
    final result = await _repository.updateMessage(event.message);
    
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) {}, // Message will be updated via stream
    );
  }

  Future<void> _onDeleteMessage(
    DeleteMessage event,
    Emitter<ChatState> emit,
  ) async {
    await _repository.deleteMessage(event.messageId);
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    _channelsSubscription?.cancel();
    return super.close();
  }
}

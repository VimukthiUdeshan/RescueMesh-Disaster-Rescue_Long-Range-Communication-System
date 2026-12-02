import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../services/local_storage_service.dart';

class MessageProvider extends ChangeNotifier {
  MessageProvider(this._storage);

  final LocalStorageService _storage;
  final List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => List.unmodifiable(_messages.reversed);

  void loadMessages() {
    final items = _storage.getList('chat_messages');

    _messages
      ..clear()
      ..addAll(items.map(ChatMessage.fromMap));

    notifyListeners();
  }

  Future<void> addMessage(String text, {required bool isUser}) async {
    _messages.add(
      ChatMessage(
        text: text,
        isUser: isUser,
        timestamp: DateTime.now(),
      ),
    );

    await saveMessages();
    notifyListeners();
  }

  Future<void> saveMessages() async {
    await _storage.saveList(
      'chat_messages',
      _messages.map((e) => e.toMap()).toList(),
    );
  }
}
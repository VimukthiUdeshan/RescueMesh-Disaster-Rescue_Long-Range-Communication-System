import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bluetooth_provider.dart';
import '../providers/message_provider.dart';
import '../services/sos_service.dart';
import '../widgets/empty_state.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  final TextEditingController _controller = TextEditingController();
  final SosService _packetService = SosService();

  StreamSubscription<String>? _btSubscription;

  bool _waitingForReplyText = false;
  bool _waitingForIncomingNodeText = false;
  String _incomingNodeSender = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _btSubscription ??=
        context.read<BluetoothProvider>().incomingMessages.listen((line) async {
      final messageProvider = context.read<MessageProvider>();
      final cleanLine = line.trim();

      if (cleanLine.isEmpty) return;

      debugPrint('[APP PARSER] $cleanLine');

      // Ignore separators
      if (cleanLine == "------------------------") {
        _waitingForReplyText = false;
        _waitingForIncomingNodeText = false;
        _incomingNodeSender = "";
        return;
      }

      // Ignore sent echo from node
      if (cleanLine.startsWith("Sent:")) {
        return;
      }

      // Support old single-line reply format too
      if (cleanLine.startsWith("REPLY:")) {
        final replyText = cleanLine.replaceFirst("REPLY:", "").trim();
        if (replyText.isNotEmpty) {
          await messageProvider.addMessage(replyText, isUser: false);
        }
        return;
      }

      // Tolerant reply header match
      if (cleanLine.contains("REPLY FROM RESCUE TEAM")) {
        _waitingForReplyText = true;
        _waitingForIncomingNodeText = false;
        _incomingNodeSender = "";
        return;
      }

      // Tolerant node-message header match
      if (cleanLine.contains("MESSAGE FROM")) {
        _waitingForIncomingNodeText = true;
        _waitingForReplyText = false;

        final idx = cleanLine.indexOf("MESSAGE FROM");
        var senderPart = cleanLine.substring(idx + "MESSAGE FROM".length).trim();
        senderPart = senderPart.replaceAll(":", "").trim();
        _incomingNodeSender = senderPart;
        return;
      }

      // Next line after reply header = actual reply
      if (_waitingForReplyText) {
        await messageProvider.addMessage(cleanLine, isUser: false);
        _waitingForReplyText = false;
        return;
      }

      // Next line after node header = actual incoming node message
      if (_waitingForIncomingNodeText) {
        final text = _incomingNodeSender.isNotEmpty
            ? "From $_incomingNodeSender: $cleanLine"
            : cleanLine;

        await messageProvider.addMessage(text, isUser: false);
        _waitingForIncomingNodeText = false;
        _incomingNodeSender = "";
        return;
      }
    });
  }

  @override
  void dispose() {
    _btSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final bluetoothProvider = context.read<BluetoothProvider>();
    final messageProvider = context.read<MessageProvider>();

    try {
      final packet = _packetService.buildMessagePacket(
        message: text,
      );

      await bluetoothProvider.send(packet);

      await messageProvider.addMessage(text, isUser: true);

      if (!mounted) return;
      _controller.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message sent via ESP32'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MessageProvider>();
    final bluetoothProvider = context.watch<BluetoothProvider>();
    final messages = provider.messages;

    return Column(
      children: [
        if (!bluetoothProvider.isConnected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.orange.withOpacity(0.2),
            child: const Text(
              'Bluetooth not connected. Messages cannot be sent.',
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: messages.isEmpty
              ? const EmptyState(message: 'No messages yet')
              : ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (_, index) {
                    final message = messages[index];

                    return Align(
                      alignment: message.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(message.text),
                              const SizedBox(height: 4),
                              Text(
                                message.timestamp.toString().split('.').first,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(),
                  ),
                  minLines: 1,
                  maxLines: 3,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: bluetoothProvider.isConnected ? _send : null,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
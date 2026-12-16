import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../utils/app_colors.dart';

class ChatScreen extends StatefulWidget {
  final ChatModel chat;

  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final ChatService _chatService = ChatService();

  String? chatId;
  String? errorMessage;

  bool loading = true;
  bool sending = false;

  String? replyTo;
  String? replyText;
  String? replySenderName;

  final Set<String> _readRequests = {};

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    try {
      if (widget.chat.uid.isEmpty) {
        throw Exception(
          'This contact has no Firebase UID. Add the real user UID to ChatModel.',
        );
      }

      final id = await _chatService.openChat(widget.chat.uid);

      if (!mounted) return;

      setState(() {
        chatId = id;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        loading = false;
      });
    }
  }

  Future<void> sendMessage() async {
    final value = controller.text.trim();

    if (value.isEmpty || chatId == null || sending) return;

    setState(() => sending = true);

    try {
      await _chatService.sendMessage(
        chatId: chatId!,
        text: value,
        replyTo: replyTo,
        replyText: replyText,
        replySenderName: replySenderName,
      );

      controller.clear();

      if (!mounted) return;

      setState(() {
        replyTo = null;
        replyText = null;
        replySenderName = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Message failed: $e')));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void setReply(String id, String text, bool isMine) {
    setState(() {
      replyTo = id;
      replyText = text;
      replySenderName = isMine ? 'You' : widget.chat.name;
    });
  }

  Future<void> deleteMessage(String id) async {
    try {
      await _chatService.deleteMessage(chatId: chatId!, messageId: id);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  void showMessageOptions(String id, String text, bool isMine) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(sheetContext);
                setReply(id, text, isMine);
              },
            ),
            if (isMine)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete message'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  deleteMessage(id);
                },
              ),
          ],
        ),
      ),
    );
  }

  String formatTime(dynamic timestamp) {
    if (timestamp is! Timestamp) return '';

    final date = timestamp.toDate();
    return TimeOfDay.fromDateTime(date).format(context);
  }

  Widget buildMessage(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();

    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final isMine = data['senderId'] == myUid;

    final text = data['text'] as String? ?? '';
    final isRead = data['isRead'] == true;

    final quotedText = data['replyText'] as String?;
    final quotedSender = data['replySenderName'] as String?;

    if (!isMine && !isRead && _readRequests.add(document.id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || chatId == null) return;

        _chatService
            .markMessageRead(chatId: chatId!, messageId: document.id)
            .catchError((e) {
              debugPrint('Read receipt error: $e');
              _readRequests.remove(document.id);
            });
      });
    }

    return GestureDetector(
      onLongPress: () => showMessageOptions(document.id, text, isMine),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * .76,
          ),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: isMine ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMine ? 16 : 3),
              bottomRight: Radius.circular(isMine ? 3 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (quotedText != null && quotedText.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isMine
                        ? Colors.white.withValues(alpha: .15)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quotedSender ?? 'Message',
                        style: TextStyle(
                          color: isMine ? Colors.white : AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        quotedText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isMine ? Colors.white70 : AppColors.dark,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

              Text(
                text,
                style: TextStyle(
                  color: isMine ? Colors.white : AppColors.dark,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 5),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatTime(data['createdAt']),
                    style: TextStyle(
                      color: isMine ? Colors.white70 : AppColors.grey,
                      fontSize: 9,
                    ),
                  ),
                  if (isMine) ...[
                    const SizedBox(width: 4),
                    Icon(
                      isRead ? Icons.done_all : Icons.done,
                      size: 14,
                      color: isRead ? Colors.lightBlueAccent : Colors.white70,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Text(
                widget.chat.avatar,
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.chat.online ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 11,
                    color: widget.chat.online
                        ? AppColors.green
                        : AppColors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.call_outlined)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(errorMessage!),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _chatService.messagesStream(chatId!),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Could not load messages: ${snapshot.error}',
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final messages = snapshot.data!.docs;

                      if (messages.isEmpty) {
                        return const Center(
                          child: Text('Say hello to start chatting!'),
                        );
                      }

                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return buildMessage(messages[index]);
                        },
                      );
                    },
                  ),
                ),

                if (replyTo != null)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        const Icon(Icons.reply, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Replying to $replySenderName',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                replyText ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              replyTo = null;
                              replyText = null;
                              replySenderName = null;
                            });
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),

                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (_) => sendMessage(),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            filled: true,
                            fillColor: AppColors.background,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: IconButton(
                          onPressed: sending ? null : sendMessage,
                          icon: sending
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

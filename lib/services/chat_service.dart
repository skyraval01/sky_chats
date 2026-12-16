import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please log in first.');
    }
    return user.uid;
  }

  String chatIdFor(String otherUid) {
    final ids = [uid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<String> openChat(String otherUid) async {
    if (otherUid.isEmpty || otherUid == uid) {
      throw Exception('Invalid chat user.');
    }

    final id = chatIdFor(otherUid);
    final ref = _db.collection('chats').doc(id);
    final snapshot = await ref.get();

    if (!snapshot.exists) {
      await ref.set({
        'members': [uid, otherUid]..sort(),
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> sendMessage({
    required String chatId,
    required String text,
    String? replyTo,
    String? replyText,
    String? replySenderName,
  }) async {
    final value = text.trim();
    if (value.isEmpty) return;

    final chatRef = _db.collection('chats').doc(chatId);
    final messageRef = chatRef.collection('messages').doc();

    final batch = _db.batch();

    batch.set(messageRef, {
      'senderId': uid,
      'text': value,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
      'readAt': null,
      'replyTo': replyTo,
      'replyText': replyText,
      'replySenderName': replySenderName,
    });

    batch.update(chatRef, {
      'lastMessage': value,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> markMessageRead({
    required String chatId,
    required String messageId,
  }) async {
    final ref = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) return;

      final data = snapshot.data()!;

      if (data['senderId'] != uid && data['isRead'] != true) {
        transaction.update(ref, {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}

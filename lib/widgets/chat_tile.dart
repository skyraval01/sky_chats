import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../utils/app_colors.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback onTap;

  const ChatTile({super.key, required this.chat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(chat.avatar, style: const TextStyle(
                    color: AppColors.primary, fontSize: 21,
                    fontWeight: FontWeight.bold,
                  )),
                ),
                if (chat.online)
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      height: 13, width: 13,
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.background, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chat.name, style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.dark, fontSize: 15,
                  )),
                  const SizedBox(height: 6),
                  Text(chat.message, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(chat.time, style: const TextStyle(
                  color: AppColors.grey, fontSize: 10,
                )),
                const SizedBox(height: 8),
                if (chat.unread > 0)
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: AppColors.primary,
                    child: Text('${chat.unread}', style: const TextStyle(
                      color: Colors.white, fontSize: 10,
                    )),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

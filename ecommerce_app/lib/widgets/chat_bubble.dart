import 'package:flutter/material.dart';
import 'package:ecommerce_app/main.dart'; // <-- ADDED THIS

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // 1. Align right if I'm the sender, left if I'm not
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        // 2. Different color for me vs. them
        decoration: BoxDecoration(
          // --- AESTHETIC CHANGE ---
          color: isCurrentUser ? kDeepSkyBlue : kColumbiaBlue, // Use new theme colors
          borderRadius: BorderRadius.circular(12),
          // --- END OF CHANGE ---
        ),
        child: Text(
          message,
          // --- AESTHETIC CHANGE ---
          style: TextStyle(
            color: isCurrentUser ? Colors.white : kPrimaryText, // Use new theme text colors
            fontSize: 16,
          ),
          // --- END OF CHANGE ---
        ),
      ),
    );
  }
}
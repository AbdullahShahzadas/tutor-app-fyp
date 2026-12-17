import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_user.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/empty_state.dart';
import 'chat_screen.dart';

/// All direct-message threads for the signed-in user (SRS FR-11).
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) {
      return const Scaffold(body: Center(child: Text('Please log in.')));
    }
    final conversationsAsync = ref.watch(conversationsProvider(me.uid));
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: conversationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load messages.\n$error',
        ),
        data: (conversations) {
          if (conversations.isEmpty) {
            return const EmptyState(
              icon: Icons.chat_bubble_outline,
              message:
                  'No conversations yet.\nOpen a tutor profile and tap Message.',
            );
          }
          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final otherName = me.role == UserRole.tutor
                  ? conversation.studentName
                  : conversation.tutorName;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(otherName.isEmpty
                        ? '?'
                        : otherName[0].toUpperCase()),
                  ),
                  title: Text(otherName),
                  subtitle: Text(
                    conversation.lastMessage.isEmpty
                        ? 'Say hello'
                        : conversation.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        conversationId: conversation.id,
                        otherName: otherName,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

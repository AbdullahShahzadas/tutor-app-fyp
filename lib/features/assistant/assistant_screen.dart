import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tutor_profile.dart';
import '../../providers/feature_providers.dart';
import '../../widgets/tutor_card.dart';
import '../search/tutor_detail_screen.dart';

class _AssistantMessage {
  final bool fromUser;
  final String text;
  final List<TutorProfile> tutors;

  const _AssistantMessage({
    required this.fromUser,
    required this.text,
    this.tutors = const [],
  });
}

/// AI assistant chat (SRS FR-09, FR-10).
///
/// Clearly labeled AI — never confused with a real tutor.
/// Students can ask e.g. "Physics tutor in Lahore under 2000"
/// or type a tutor code like @T1024 to jump to that tutor.
/// Recommendations come only from real approved listings.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _controller = TextEditingController();
  final List<_AssistantMessage> _messages = [
    const _AssistantMessage(
      fromUser: false,
      text:
          'Hi! I am the AI assistant (not a real tutor). Ask me things like '
          '"Mathematics tutor in Lahore under 2000", or type a tutor code '
          'like @T1024. I only recommend real, admin-approved tutors.',
    ),
  ];
  bool _thinking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _thinking) return;
    _controller.clear();
    setState(() {
      _messages.add(_AssistantMessage(fromUser: true, text: text));
      _thinking = true;
    });
    try {
      final reply = await ref.read(assistantServiceProvider).reply(text);
      setState(() {
        _messages.add(_AssistantMessage(
          fromUser: false,
          text: reply.text,
          tutors: reply.tutors,
        ));
      });
    } catch (_) {
      setState(() {
        _messages.add(const _AssistantMessage(
          fromUser: false,
          text: 'Sorry, I could not check the listings just now. '
              'Please try again.',
        ));
      });
    } finally {
      if (mounted) setState(() => _thinking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.smart_toy_outlined),
            SizedBox(width: 8),
            Text('AI Assistant'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return Column(
                  crossAxisAlignment: message.fromUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: message.fromUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.8,
                        ),
                        decoration: BoxDecoration(
                          color: message.fromUser
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          message.text,
                          style: TextStyle(
                            color: message.fromUser
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                          ),
                        ),
                      ),
                    ),
                    for (final tutor in message.tutors)
                      TutorCard(
                        tutor: tutor,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                TutorDetailScreen(tutorId: tutor.userId),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          if (_thinking)
            const Padding(
              padding: EdgeInsets.all(8),
              child: LinearProgressIndicator(),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        labelText: 'Ask the AI assistant',
                        hintText: 'Physics tutor under 2000, or @T1024',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    tooltip: 'Ask',
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

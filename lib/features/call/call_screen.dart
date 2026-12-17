import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/call_invite.dart';
import '../../models/tutor_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/feature_providers.dart';

/// In-app audio calls (SRS FR-12) without exposing phone numbers.
///
/// Signaling runs through Firestore (`calls` collection): ringing ->
/// accepted/declined -> ended. The audio transport SDK (WebRTC/Agora)
/// plugs into this screen once a provider is chosen; invite flow,
/// privacy (names only, never numbers), mute/end controls, and call
/// timer are complete here.

/// Student taps "Call" on a tutor profile.
class OutgoingCallScreen extends ConsumerStatefulWidget {
  final TutorProfile tutor;

  const OutgoingCallScreen({super.key, required this.tutor});

  @override
  ConsumerState<OutgoingCallScreen> createState() =>
      _OutgoingCallScreenState();
}

class _OutgoingCallScreenState extends ConsumerState<OutgoingCallScreen> {
  String? _callId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final me = ref.read(currentUserProvider);
    if (me == null) return;
    try {
      final id = await ref.read(callRepositoryProvider).startCall(
            callerId: me.uid,
            callerName: me.displayName,
            calleeId: widget.tutor.userId,
            calleeName: widget.tutor.displayName,
          );
      if (mounted) setState(() => _callId = id);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not start call: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _CallScaffold(
        name: widget.tutor.displayName,
        statusText: _error!,
        onEnd: () => Navigator.pop(context),
      );
    }
    if (_callId == null) {
      return _CallScaffold(
        name: widget.tutor.displayName,
        statusText: 'Connecting…',
        onEnd: () => Navigator.pop(context),
      );
    }
    final callAsync = ref.watch(callStatusProvider(_callId!));
    final call = callAsync.valueOrNull;
    final status = call?.status ?? 'ringing';
    return _CallScaffold(
      name: widget.tutor.displayName,
      statusText: switch (status) {
        'ringing' => 'Ringing…',
        'accepted' => 'Connected',
        'declined' => 'Call declined',
        'ended' => 'Call ended',
        _ => status,
      },
      connected: status == 'accepted',
      onEnd: () async {
        await ref
            .read(callRepositoryProvider)
            .setCallStatus(_callId!, 'ended');
        if (context.mounted) Navigator.pop(context);
      },
    );
  }
}

/// Shown to the callee when a call is ringing.
class IncomingCallScreen extends ConsumerWidget {
  final CallInvite call;

  const IncomingCallScreen({super.key, required this.call});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callAsync = ref.watch(callStatusProvider(call.id));
    final status = callAsync.valueOrNull?.status ?? call.status;
    if (status == 'accepted') {
      return _CallScaffold(
        name: call.callerName,
        statusText: 'Connected',
        connected: true,
        onEnd: () async {
          await ref
              .read(callRepositoryProvider)
              .setCallStatus(call.id, 'ended');
          if (context.mounted) Navigator.pop(context);
        },
      );
    }
    if (status == 'ended' || status == 'declined') {
      return _CallScaffold(
        name: call.callerName,
        statusText: 'Call ended',
        onEnd: () => Navigator.pop(context),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Incoming call')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              child: Text(
                call.callerName.isEmpty
                    ? '?'
                    : call.callerName[0].toUpperCase(),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 16),
            Text(call.callerName,
                style: Theme.of(context).textTheme.headlineSmall),
            const Text('Incoming audio call'),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.call),
                  label: const Text('Accept'),
                  onPressed: () => ref
                      .read(callRepositoryProvider)
                      .setCallStatus(call.id, 'accepted'),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.call_end),
                  label: const Text('Decline'),
                  onPressed: () async {
                    await ref
                        .read(callRepositoryProvider)
                        .setCallStatus(call.id, 'declined');
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner shown on dashboards while a call is ringing (FR-12).
class IncomingCallBanner extends ConsumerWidget {
  const IncomingCallBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final callsAsync = ref.watch(incomingCallsProvider(me.uid));
    final calls = callsAsync.valueOrNull ?? const [];
    if (calls.isEmpty) return const SizedBox.shrink();
    final call = calls.first;
    return MaterialBanner(
      leading: const Icon(Icons.call),
      content: Text('Incoming call from ${call.callerName}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IncomingCallScreen(call: call),
            ),
          ),
          child: const Text('Answer'),
        ),
        TextButton(
          onPressed: () => ref
              .read(callRepositoryProvider)
              .setCallStatus(call.id, 'declined'),
          child: const Text('Decline'),
        ),
      ],
    );
  }
}

/// Shared call UI: avatar, name, status/timer, mute + end controls.
class _CallScaffold extends StatefulWidget {
  final String name;
  final String statusText;
  final bool connected;
  final VoidCallback onEnd;

  const _CallScaffold({
    required this.name,
    required this.statusText,
    this.connected = false,
    required this.onEnd,
  });

  @override
  State<_CallScaffold> createState() => _CallScaffoldState();
}

class _CallScaffoldState extends State<_CallScaffold> {
  bool _muted = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void didUpdateWidget(_CallScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.connected && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timerLabel {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio call')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              child: Text(
                widget.name.isEmpty ? '?' : widget.name[0].toUpperCase(),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 16),
            Text(widget.name,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(widget.connected ? _timerLabel : widget.statusText),
            const SizedBox(height: 8),
            const Text(
              'Your phone number stays private.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  icon: Icon(_muted ? Icons.mic_off : Icons.mic),
                  tooltip: _muted ? 'Unmute' : 'Mute',
                  onPressed: () => setState(() => _muted = !_muted),
                ),
                const SizedBox(width: 24),
                IconButton.filled(
                  icon: const Icon(Icons.call_end),
                  tooltip: 'End call',
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: widget.onEnd,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

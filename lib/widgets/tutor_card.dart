import 'package:flutter/material.dart';
import '../models/tutor_profile.dart';
import 'verification_badge.dart';

/// One tutor in search results / assistant recommendations (FR-06).
class TutorCard extends StatelessWidget {
  final TutorProfile tutor;
  final VoidCallback? onTap;

  const TutorCard({super.key, required this.tutor, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Text(
            tutor.displayName.isEmpty
                ? '?'
                : tutor.displayName[0].toUpperCase(),
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                tutor.displayName.isEmpty ? 'Tutor' : tutor.displayName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (tutor.isVerified) ...[
              const SizedBox(width: 6),
              const VerificationBadge(),
            ],
          ],
        ),
        subtitle: Text(
          [
            tutor.subjects.join(', '),
            if (tutor.city.isNotEmpty) tutor.city,
            tutor.modeLabel,
            '${tutor.experienceYears} yrs experience',
            if (tutor.ratingCount > 0)
              '★ ${tutor.ratingAverage.toStringAsFixed(1)} (${tutor.ratingCount})',
          ].where((part) => part.isNotEmpty).join(' • '),
        ),
        trailing: Text(
          tutor.feeLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

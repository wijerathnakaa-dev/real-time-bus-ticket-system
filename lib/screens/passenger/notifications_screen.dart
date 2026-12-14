import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

/// P13 · Notifications: trip alerts and account messages.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final today = s.notices.where((n) => n.today).toList();
    final earlier = s.notices.where((n) => !n.today).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar('Notifications', action: Icons.tune, onAction: () => showToast(context, 'Alert settings are on your Profile')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                Overline('Today', trailing: GestureDetector(onTap: s.markAllRead, child: Text('Mark all as read', style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14)))),
                for (final n in today) ...[_NoticeCard(n), const SizedBox(height: 12)],
                if (earlier.isNotEmpty) const Overline('Earlier'),
                for (final n in earlier) ...[_NoticeCard(n), const SizedBox(height: 12)],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final AppNotice n;
  const _NoticeCard(this.n);

  @override
  Widget build(BuildContext context) {
    return CardBox(
      color: n.unread ? Colors.white : const Color(0xFFF7F8FB),
      shadow: n.unread,
      border: !n.unread,
      padding: const EdgeInsets.all(16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconTile(n.icon, size: 44, bg: n.soft, fg: n.color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(n.title, style: T.bodyStrong)),
              if (n.unread) ...[Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)), const SizedBox(width: 6)],
              Text(n.time, style: T.caption),
            ]),
            const SizedBox(height: 4),
            Text(n.body, style: T.body.copyWith(color: AppColors.textSecondary, fontSize: 14)),
          ]),
        ),
      ]),
    );
  }
}

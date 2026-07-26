import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'theme.dart';

/// The daily feed (Parent PRD §4.1): typed cards, reverse-chronological.
/// Phase 2+ card types (homework, grades) are additive here — no rework.
class DailyFeed extends StatelessWidget {
  final List<AttendanceEvent> events;
  final List<Announcement> announcements;
  const DailyFeed({super.key, required this.events, required this.announcements});

  @override
  Widget build(BuildContext context) {
    final items = <(DateTime, Widget)>[
      for (final e in events)
        (e.occurredAt, _AttendanceCard(event: e)),
      for (final a in announcements)
        (a.createdAt, _AnnouncementCard(announcement: a)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('لا جديد اليوم', style: TextStyle(color: ink))),
      );
    }
    return Column(children: [for (final i in items) i.$2]);
  }
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceEvent event;
  const _AttendanceCard({required this.event});
  @override
  Widget build(BuildContext context) {
    final isArrival = event.type == 'arrival';
    return Card(
      child: ListTile(
        leading: Icon(isArrival ? Icons.login : Icons.logout, color: taGreen),
        title: Text(isArrival ? 'وصل إلى المدرسة' : 'غادر المدرسة'),
        trailing: Text(DateFormat.jm('ar').format(event.occurredAt)),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  const _AnnouncementCard({required this.announcement});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.campaign_outlined, color: amber),
        title: Text(announcement.title,
          style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(announcement.body,
          maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(announcement.title),
            content: SingleChildScrollView(child: Text(announcement.body)),
          ),
        ),
      ),
    );
  }
}

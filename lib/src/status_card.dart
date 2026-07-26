import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import 'models.dart';
import 'theme.dart';

/// THE status card (Parent PRD §4.1) — one large card, one state machine.
/// Emotional design rule: pre-cutoff "not scanned yet" reads CALM;
/// alarm belongs only to the post-cutoff amber state that mirrors the SMS.
class StatusCard extends StatelessWidget {
  final Pupil pupil;
  final List<AttendanceEvent> todayEvents;
  // MVP: cutoff mirrored client-side from school settings fetch (build slice);
  // the amber state below keys off the not_scanned_in notification instead
  // once notifications are wired, so app and SMS can never disagree.
  final TimeOfDay cutoff;
  const StatusCard({
    super.key, required this.pupil, required this.todayEvents,
    this.cutoff = const TimeOfDay(hour: 9, minute: 30),
  });

  DayStatus _status(DateTime now) {
    final weekday = now.weekday; // Fri=5, Sat=6 (DateTime: Mon=1..Sun=7)
    if (weekday == DateTime.friday || weekday == DateTime.saturday) {
      return DayStatus.noSchool;
    }
    final arrival = todayEvents.where((e) => e.type == 'arrival').firstOrNull;
    final departure = todayEvents.where((e) => e.type == 'departure').firstOrNull;
    if (departure != null) return DayStatus.departed;
    if (arrival != null) return DayStatus.arrived;
    final past = now.hour > cutoff.hour ||
        (now.hour == cutoff.hour && now.minute >= cutoff.minute);
    return past ? DayStatus.notScannedIn : DayStatus.pending;
  }

  String _fmt(DateTime t) => DateFormat.jm('ar').format(t);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = _status(now);
    final arrival = todayEvents.where((e) => e.type == 'arrival').firstOrNull;
    final departure = todayEvents.where((e) => e.type == 'departure').firstOrNull;

    late final Color bg;
    late final Widget content;
    switch (status) {
      case DayStatus.noSchool:
        bg = Colors.white;
        content = const _Line(icon: Icons.weekend_outlined, text: 'لا دوام اليوم');
      case DayStatus.pending:
        bg = Colors.white;
        content = const _Line(
          icon: Icons.schedule, text: 'لم يُسجّل الوصول بعد'); // calm, neutral
      case DayStatus.arrived:
        bg = taGreenSoft;
        content = Column(children: [
          _Line(icon: Icons.check_circle, color: taGreen,
                text: 'وصل ${_fmt(arrival!.occurredAt)}', big: true),
          if (arrival.method == 'implied')
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('سُجّل عند الانصراف',
                style: TextStyle(fontSize: 12, color: ink))),
        ]);
      case DayStatus.departed:
        bg = taGreenSoft;
        content = Column(children: [
          if (arrival != null)
            _Line(icon: Icons.check_circle, color: taGreen,
                  text: 'وصل ${_fmt(arrival.occurredAt)}'),
          _Line(icon: Icons.logout, color: taGreen,
                text: 'غادر ${_fmt(departure!.occurredAt)}', big: true),
        ]);
      case DayStatus.notScannedIn:
        bg = amberSoft;
        content = Column(children: [
          _Line(icon: Icons.info_outline, color: amber,
                text: 'لم يُسجّل وصول ${pupil.fullName} اليوم', big: true),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {}, // school contact — build slice: tel: link
            icon: const Icon(Icons.phone_outlined),
            label: const Text('الاتصال بالمدرسة')),
        ]);
    }

    return Card(
      color: bg,
      child: Padding(padding: const EdgeInsets.all(20), child: content),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon; final String text; final Color? color; final bool big;
  const _Line({required this.icon, required this.text, this.color, this.big = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, color: color ?? ink, size: big ? 30 : 22),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(
        fontSize: big ? 20 : 16, fontWeight: big ? FontWeight.w700 : FontWeight.w400,
        color: ink)),
    ],
  );
}

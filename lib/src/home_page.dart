import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';
import 'status_card.dart';
import 'feed.dart';
import 'settings_page.dart';

/// Home (Parent PRD §4.1): child tabs → status card → daily feed.
/// Realtime subscription keeps the open app live within seconds of a scan.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _sb = Supabase.instance.client;
  List<Pupil> _children = [];
  bool _loading = true;
  RealtimeChannel? _channel;
  // bumped on every realtime notification; ChildDay re-queries when it changes
  int _refreshTick = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _subscribe();
  }

  Future<void> _load() async {
    // RLS scopes this to linked children only — no filter needed client-side.
    // Explicit columns: qr_token SELECT is revoked for client roles (0008).
    final rows = await _sb.from('pupils')
        .select('id, school_id, class_id, full_name, status')
        .eq('status', 'active');
    setState(() {
      _children = (rows as List).map((r) => Pupil.fromJson(r)).toList();
      _loading = false;
    });
  }

  void _subscribe() {
    final uid = _sb.auth.currentUser?.id;
    if (uid == null) return;
    _channel = _sb.channel('parent-live')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq, column: 'user_id', value: uid),
        // bumping the tick makes every ChildDay re-query (didUpdateWidget);
        // a bare setState would rebuild without re-fetching
        callback: (_) => setState(() => _refreshTick++),
      )
      ..subscribe();
  }

  @override
  void dispose() {
    if (_channel != null) _sb.removeChannel(_channel!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_children.isEmpty) {
      return Scaffold(
        appBar: _appBar(context),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('لا يوجد طلبة مرتبطون بهذا الرقم — تواصل مع المدرسة',
              textAlign: TextAlign.center),
          ),
        ),
      );
    }
    // single child: no tab strip at all (Parent PRD §4.1)
    if (_children.length == 1) {
      return Scaffold(
        appBar: _appBar(context),
        body: ChildDay(pupil: _children.first, refreshTick: _refreshTick),
      );
    }
    return DefaultTabController(
      length: _children.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تاء',
            style: TextStyle(fontWeight: FontWeight.w700)),
          actions: [_settingsButton(context)],
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final c in _children) Tab(text: c.fullName)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final c in _children)
              ChildDay(pupil: c, refreshTick: _refreshTick),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) => AppBar(
    title: const Text('تاء', style: TextStyle(fontWeight: FontWeight.w700)),
    actions: [_settingsButton(context)],
  );

  Widget _settingsButton(BuildContext context) => IconButton(
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsPage())),
  );
}

/// One child's day: status card on top, feed below, pull-to-refresh.
/// Re-queries whenever [refreshTick] changes (bumped by the parent's
/// realtime subscription).
class ChildDay extends StatefulWidget {
  final Pupil pupil;
  final int refreshTick;
  const ChildDay({super.key, required this.pupil, this.refreshTick = 0});
  @override
  State<ChildDay> createState() => _ChildDayState();
}

class _ChildDayState extends State<ChildDay> {
  final _sb = Supabase.instance.client;
  List<AttendanceEvent> _today = [];
  List<Announcement> _announcements = [];

  Future<void> _refresh() async {
    // school-local date (device tz), not UTC — matches the backend `day` column
    final now = DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final events = await _sb.from('attendance_events').select()
      .eq('pupil_id', widget.pupil.id).eq('day', day)
      .filter('voided_at', 'is', null);
    final anns = await _sb.from('announcements').select()
      .order('created_at', ascending: false).limit(20);
    if (!mounted) return;
    setState(() {
      _today = (events as List).map((e) => AttendanceEvent.fromJson(e)).toList();
      _announcements =
        (anns as List).map((a) => Announcement.fromJson(a)).toList();
    });
  }

  @override
  void initState() { super.initState(); _refresh(); }

  @override
  void didUpdateWidget(ChildDay old) {
    super.didUpdateWidget(old);
    if (old.refreshTick != widget.refreshTick) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusCard(pupil: widget.pupil, todayEvents: _today),
          const SizedBox(height: 12),
          DailyFeed(events: _today, announcements: _announcements),
        ],
      ),
    );
  }
}

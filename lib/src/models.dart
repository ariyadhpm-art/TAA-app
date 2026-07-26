/// Row shapes mirroring ta-backend 0002_schema.sql.
class Pupil {
  final String id, fullName, classId, schoolId;
  Pupil.fromJson(Map<String, dynamic> j)
      : id = j['id'], fullName = j['full_name'],
        classId = j['class_id'], schoolId = j['school_id'];
}

class AttendanceEvent {
  final String id, pupilId, type, method;
  final DateTime occurredAt;
  final String day;
  AttendanceEvent.fromJson(Map<String, dynamic> j)
      : id = j['id'], pupilId = j['pupil_id'], type = j['type'],
        method = j['method'], day = j['day'],
        occurredAt = DateTime.parse(j['occurred_at']).toLocal();
}

class Announcement {
  final String id, title, body, audience;
  final String? targetClassId, attachmentUrl;
  final DateTime createdAt;
  Announcement.fromJson(Map<String, dynamic> j)
      : id = j['id'], title = j['title'], body = j['body'],
        audience = j['audience'], targetClassId = j['target_class_id'],
        attachmentUrl = j['attachment_url'],
        createdAt = DateTime.parse(j['created_at']).toLocal();
}

/// The six-state machine behind the status card (Parent PRD §4.1).
enum DayStatus { noSchool, pending, arrived, notScannedIn, departed }

class LmsUser {
  final String id;
  final String role;
  final String name;
  final String email;
  final String password;
  final String? studentId;
  final String? classYear;
  final String? avatarPath;

  const LmsUser({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    required this.password,
    this.studentId,
    this.classYear,
    this.avatarPath,
  });

  bool get isDoctor => role == 'doctor';
  bool get isStudent => role == 'student';

  LmsUser copyWith({
    String? name,
    String? avatarPath,
  }) {
    return LmsUser(
      id: id,
      role: role,
      name: name ?? this.name,
      email: email,
      password: password,
      studentId: studentId,
      classYear: classYear,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'name': name,
        'email': email,
        'password': password,
        'studentId': studentId,
        'classYear': classYear,
        'avatarPath': avatarPath,
      };

  factory LmsUser.fromJson(Map<String, dynamic> j) => LmsUser(
        id: j['id'] as String,
        role: j['role'] as String,
        name: j['name'] as String,
        email: j['email'] as String,
        password: j['password'] as String,
        studentId: j['studentId'] as String?,
        classYear: j['classYear'] as String?,
        avatarPath: j['avatarPath'] as String?,
      );
}

class Subject {
  final String id;
  final String doctorId;
  final String title;
  final String classYear;
  final String? coverImagePath;

  const Subject({
    required this.id,
    required this.doctorId,
    required this.title,
    required this.classYear,
    this.coverImagePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorId': doctorId,
        'title': title,
        'classYear': classYear,
        'coverImagePath': coverImagePath,
      };

  factory Subject.fromJson(Map<String, dynamic> j) => Subject(
        id: j['id'] as String,
        doctorId: j['doctorId'] as String,
        title: j['title'] as String,
        classYear: j['classYear'] as String,
        coverImagePath: j['coverImagePath'] as String?,
      );
}

/// Lecture PDF/video path or sheet file stored on device.
class CourseMaterial {
  final String id;
  final String subjectId;
  final String title;
  final String filePath;
  final String kind;

  const CourseMaterial({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.filePath,
    required this.kind,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'filePath': filePath,
        'kind': kind,
      };

  factory CourseMaterial.fromJson(Map<String, dynamic> j) => CourseMaterial(
        id: j['id'] as String,
        subjectId: j['subjectId'] as String,
        title: j['title'] as String,
        filePath: j['filePath'] as String,
        kind: j['kind'] as String,
      );
}

class Assignment {
  final String id;
  final String subjectId;
  final String title;
  final String? description;
  final DateTime dueDate;

  const Assignment({
    required this.id,
    required this.subjectId,
    required this.title,
    this.description,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'description': description,
        'dueDate': dueDate.toIso8601String(),
      };

  factory Assignment.fromJson(Map<String, dynamic> j) => Assignment(
        id: j['id'] as String,
        subjectId: j['subjectId'] as String,
        title: j['title'] as String,
        description: j['description'] as String?,
        dueDate: DateTime.parse(j['dueDate'] as String),
      );
}

class ScheduleEntry {
  final String id;
  final String doctorId;
  final String subjectId;
  final String title;
  final String dayLabel;
  final String startTime;
  final String endTime;

  const ScheduleEntry({
    required this.id,
    required this.doctorId,
    required this.subjectId,
    required this.title,
    required this.dayLabel,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorId': doctorId,
        'subjectId': subjectId,
        'title': title,
        'dayLabel': dayLabel,
        'startTime': startTime,
        'endTime': endTime,
      };

  factory ScheduleEntry.fromJson(Map<String, dynamic> j) => ScheduleEntry(
        id: j['id'] as String,
        doctorId: j['doctorId'] as String,
        subjectId: j['subjectId'] as String,
        title: j['title'] as String,
        dayLabel: j['dayLabel'] as String,
        startTime: j['startTime'] as String,
        endTime: j['endTime'] as String,
      );
}

class ChatThread {
  final String id;
  final String studentId;
  final String doctorId;
  final String subjectId;
  final int unreadForDoctor;
  final int unreadForStudent;

  const ChatThread({
    required this.id,
    required this.studentId,
    required this.doctorId,
    required this.subjectId,
    this.unreadForDoctor = 0,
    this.unreadForStudent = 0,
  });

  ChatThread copyWith({
    int? unreadForDoctor,
    int? unreadForStudent,
  }) {
    return ChatThread(
      id: id,
      studentId: studentId,
      doctorId: doctorId,
      subjectId: subjectId,
      unreadForDoctor: unreadForDoctor ?? this.unreadForDoctor,
      unreadForStudent: unreadForStudent ?? this.unreadForStudent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'doctorId': doctorId,
        'subjectId': subjectId,
        'unreadForDoctor': unreadForDoctor,
        'unreadForStudent': unreadForStudent,
      };

  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String,
        studentId: j['studentId'] as String,
        doctorId: j['doctorId'] as String,
        subjectId: j['subjectId'] as String,
        unreadForDoctor: (j['unreadForDoctor'] as num?)?.toInt() ?? 0,
        unreadForStudent: (j['unreadForStudent'] as num?)?.toInt() ?? 0,
      );
}

class ChatMessage {
  final String id;
  final String threadId;
  final String senderId;
  final String text;
  final DateTime sentAt;

  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'threadId': threadId,
        'senderId': senderId,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        threadId: j['threadId'] as String,
        senderId: j['senderId'] as String,
        text: j['text'] as String,
        sentAt: DateTime.parse(j['sentAt'] as String),
      );
}

import 'dart:convert';
import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/lms_models.dart';

/// Local-first LMS persistence (demo backend). Passwords stored in plain text for offline prototype only.
class LmsStore {
  LmsStore._();
  static final LmsStore instance = LmsStore._();

  final GetStorage _box = GetStorage();
  final _uuid = const Uuid();

  static const _kUsers = 'lms_users_v1';
  static const _kSubjects = 'lms_subjects_v1';
  static const _kMaterials = 'lms_materials_v1';
  static const _kAssignments = 'lms_assignments_v1';
  static const _kSchedule = 'lms_schedule_v1';
  static const _kThreads = 'lms_threads_v1';
  static const _kMessages = 'lms_messages_v1';
  static const _kSession = 'lms_session_user_id_v1';

  List<LmsUser> _users = [];
  List<Subject> _subjects = [];
  List<CourseMaterial> _materials = [];
  List<Assignment> _assignments = [];
  List<ScheduleEntry> _schedule = [];
  List<ChatThread> _threads = [];
  List<ChatMessage> _messages = [];

  List<LmsUser> get users => List.unmodifiable(_users);
  String? get sessionUserId => _box.read(_kSession) as String?;

  LmsUser? get currentUser {
    final id = sessionUserId;
    if (id == null) return null;
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    _users = _readList(_kUsers, LmsUser.fromJson);
    _subjects = _readList(_kSubjects, Subject.fromJson);
    _materials = _readList(_kMaterials, CourseMaterial.fromJson);
    _assignments = _readList(_kAssignments, Assignment.fromJson);
    _schedule = _readList(_kSchedule, ScheduleEntry.fromJson);
    _threads = _readList(_kThreads, ChatThread.fromJson);
    _messages = _readList(_kMessages, ChatMessage.fromJson);
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _box.read(key);
    if (raw == null) return [];
    final List<dynamic> list = jsonDecode(raw as String) as List<dynamic>;
    return list.map((e) => fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> _writeList<T>(String key, List<T> items, Map<String, dynamic> Function(T) toJson) async {
    final encoded = jsonEncode(items.map((e) => toJson(e)).toList());
    await _box.write(key, encoded);
  }

  Future<void> _persistUsers() => _writeList(_kUsers, _users, (u) => u.toJson());
  Future<void> _persistSubjects() => _writeList(_kSubjects, _subjects, (s) => s.toJson());
  Future<void> _persistMaterials() => _writeList(_kMaterials, _materials, (m) => m.toJson());
  Future<void> _persistAssignments() => _writeList(_kAssignments, _assignments, (a) => a.toJson());
  Future<void> _persistSchedule() => _writeList(_kSchedule, _schedule, (s) => s.toJson());
  Future<void> _persistThreads() => _writeList(_kThreads, _threads, (t) => t.toJson());
  Future<void> _persistMessages() => _writeList(_kMessages, _messages, (m) => m.toJson());

  Future<void> setSession(String? userId) async {
    if (userId == null) {
      await _box.remove(_kSession);
    } else {
      await _box.write(_kSession, userId);
    }
  }

  Future<void> logout() async {
    await setSession(null);
  }

  bool emailExists(String email) {
    final lower = email.trim().toLowerCase();
    return _users.any((u) => u.email.toLowerCase() == lower);
  }

  Future<LmsUser?> registerDoctor({
    required String name,
    required String email,
    required String password,
  }) async {
    if (emailExists(email)) return null;
    final user = LmsUser(
      id: _uuid.v4(),
      role: 'doctor',
      name: name.trim(),
      email: email.trim(),
      password: password,
    );
    _users = [..._users, user];
    await _persistUsers();
    return user;
  }

  Future<LmsUser?> registerStudent({
    required String name,
    required String studentId,
    required String email,
    required String password,
    required String classYear,
  }) async {
    if (emailExists(email)) return null;
    final user = LmsUser(
      id: _uuid.v4(),
      role: 'student',
      name: name.trim(),
      email: email.trim(),
      password: password,
      studentId: studentId.trim(),
      classYear: classYear.trim(),
    );
    _users = [..._users, user];
    await _persistUsers();
    return user;
  }

  Future<LmsUser?> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final lower = email.trim().toLowerCase();
    for (final u in _users) {
      if (u.email.toLowerCase() == lower && u.password == password && u.role == role) {
        await setSession(u.id);
        return u;
      }
    }
    return null;
  }

  Future<void> updateProfile({
    required String userId,
    String? name,
    String? avatarPath,
  }) async {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx < 0) return;
    final u = _users[idx];
    _users[idx] = u.copyWith(
      name: name ?? u.name,
      avatarPath: avatarPath ?? u.avatarPath,
    );
    await _persistUsers();
  }

  List<Subject> subjectsForDoctor(String doctorId) =>
      _subjects.where((s) => s.doctorId == doctorId).toList();

  List<Subject> subjectsForStudentClass(String classYear) {
    final cy = classYear.trim().toLowerCase();
    return _subjects.where((s) => s.classYear.trim().toLowerCase() == cy).toList();
  }

  LmsUser? userById(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Subject?> addSubject({
    required String doctorId,
    required String title,
    required String classYear,
    String? coverImagePath,
  }) async {
    final subject = Subject(
      id: _uuid.v4(),
      doctorId: doctorId,
      title: title.trim(),
      classYear: classYear.trim(),
      coverImagePath: coverImagePath,
    );
    _subjects = [..._subjects, subject];
    await _persistSubjects();
    return subject;
  }

  Future<void> updateSubjectCover(String subjectId, String? coverImagePath) async {
    final idx = _subjects.indexWhere((s) => s.id == subjectId);
    if (idx < 0) return;
    final s = _subjects[idx];
    _subjects[idx] = Subject(
      id: s.id,
      doctorId: s.doctorId,
      title: s.title,
      classYear: s.classYear,
      coverImagePath: coverImagePath,
    );
    await _persistSubjects();
  }

  Subject? subjectById(String id) {
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CourseMaterial> materialsForSubject(String subjectId) =>
      _materials.where((m) => m.subjectId == subjectId).toList();

  Future<void> addMaterial({
    required String subjectId,
    required String title,
    required String filePath,
    required String kind,
  }) async {
    final m = CourseMaterial(
      id: _uuid.v4(),
      subjectId: subjectId,
      title: title.trim(),
      filePath: filePath,
      kind: kind,
    );
    _materials = [..._materials, m];
    await _persistMaterials();
  }

  List<Assignment> assignmentsForSubject(String subjectId) =>
      _assignments.where((a) => a.subjectId == subjectId).toList();

  Future<void> addAssignment({
    required String subjectId,
    required String title,
    String? description,
    required DateTime dueDate,
  }) async {
    final a = Assignment(
      id: _uuid.v4(),
      subjectId: subjectId,
      title: title.trim(),
      description: description?.trim(),
      dueDate: dueDate,
    );
    _assignments = [..._assignments, a];
    await _persistAssignments();
  }

  List<ScheduleEntry> scheduleVisibleToStudent(String classYear) {
    final cy = classYear.trim().toLowerCase();
    final subjectIds = _subjects.where((s) => s.classYear.trim().toLowerCase() == cy).map((s) => s.id).toSet();
    return _schedule.where((e) => subjectIds.contains(e.subjectId)).toList()
      ..sort((a, b) => a.dayLabel.compareTo(b.dayLabel));
  }

  List<ScheduleEntry> scheduleForDoctor(String doctorId) =>
      _schedule.where((e) => e.doctorId == doctorId).toList();

  Future<void> addScheduleEntry({
    required String doctorId,
    required String subjectId,
    required String title,
    required String dayLabel,
    required String startTime,
    required String endTime,
  }) async {
    final e = ScheduleEntry(
      id: _uuid.v4(),
      doctorId: doctorId,
      subjectId: subjectId,
      title: title.trim(),
      dayLabel: dayLabel.trim(),
      startTime: startTime.trim(),
      endTime: endTime.trim(),
    );
    _schedule = [..._schedule, e];
    await _persistSchedule();
  }

  Future<void> deleteScheduleEntry(String id) async {
    _schedule = _schedule.where((e) => e.id != id).toList();
    await _persistSchedule();
  }

  ChatThread? findThread(String studentId, String doctorId, String subjectId) {
    try {
      return _threads.firstWhere(
        (t) => t.studentId == studentId && t.doctorId == doctorId && t.subjectId == subjectId,
      );
    } catch (_) {
      return null;
    }
  }

  Future<ChatThread> getOrCreateThread({
    required String studentId,
    required String doctorId,
    required String subjectId,
  }) async {
    final existing = findThread(studentId, doctorId, subjectId);
    if (existing != null) return existing;
    final t = ChatThread(
      id: _uuid.v4(),
      studentId: studentId,
      doctorId: doctorId,
      subjectId: subjectId,
    );
    _threads = [..._threads, t];
    await _persistThreads();
    return t;
  }

  List<ChatThread> threadsForStudent(String studentId) =>
      _threads.where((t) => t.studentId == studentId).toList();

  List<ChatThread> threadsForDoctor(String doctorId) =>
      _threads.where((t) => t.doctorId == doctorId).toList();

  List<ChatMessage> messagesForThread(String threadId) =>
      _messages.where((m) => m.threadId == threadId).toList()..sort((a, b) => a.sentAt.compareTo(b.sentAt));

  Future<void> sendMessage({
    required ChatThread thread,
    required String senderId,
    required String text,
    required bool senderIsDoctor,
  }) async {
    final msg = ChatMessage(
      id: _uuid.v4(),
      threadId: thread.id,
      senderId: senderId,
      text: text.trim(),
      sentAt: DateTime.now(),
    );
    _messages = [..._messages, msg];

    final ti = _threads.indexWhere((t) => t.id == thread.id);
    if (ti >= 0) {
      final t = _threads[ti];
      _threads[ti] = t.copyWith(
        unreadForDoctor: senderIsDoctor ? t.unreadForDoctor : t.unreadForDoctor + 1,
        unreadForStudent: senderIsDoctor ? t.unreadForStudent + 1 : t.unreadForStudent,
      );
    }

    await _persistMessages();
    await _persistThreads();
  }

  Future<void> markThreadReadForDoctor(String threadId) async {
    final ti = _threads.indexWhere((t) => t.id == threadId);
    if (ti < 0) return;
    _threads[ti] = _threads[ti].copyWith(unreadForDoctor: 0);
    await _persistThreads();
  }

  Future<void> markThreadReadForStudent(String threadId) async {
    final ti = _threads.indexWhere((t) => t.id == threadId);
    if (ti < 0) return;
    _threads[ti] = _threads[ti].copyWith(unreadForStudent: 0);
    await _persistThreads();
  }

  /// Copy picked file into app documents directory; returns new path or null on failure.
  Future<String?> persistFileFromPath(String sourcePath, String originalName) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final ext = p.extension(originalName);
      final safeName = '${_uuid.v4()}$ext';
      final dest = File(p.join(dir.path, safeName));
      await File(sourcePath).copy(dest.path);
      return dest.path;
    } catch (_) {
      return null;
    }
  }

  Future<String?> persistImageFromPath(String sourcePath) async {
    return persistFileFromPath(sourcePath, p.basename(sourcePath));
  }
}

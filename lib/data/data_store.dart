import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../models/user_role.dart';

/// Local, in-memory state manager for the V1 prototype.
///
/// Holds the mutable collections that back every screen and exposes the
/// derived getters the UI needs. Mutations notify listeners so any widget that
/// reads the store via [DataScope.of] rebuilds automatically.
class DataStore extends ChangeNotifier {
  final List<Employee> _employees = MockData.seedEmployees();
  final List<CoachSession> _sessions = MockData.seedSessions();
  final List<ShopTask> _tasks = MockData.seedTasks();
  final List<Shift> _shifts = MockData.seedShifts();
  final List<ClockRecord> _clockRecords = MockData.seedClockRecords();

  int _idCounter = 1000;
  String _nextId() => '${_idCounter++}';

  Employee? employeeById(String id) {
    for (final e in _employees) {
      if (e.id == id) return e;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Employees
  // ---------------------------------------------------------------------------
  List<Employee> get employees => List.unmodifiable(_employees);

  /// Active employees only — used for scheduling and payroll selection.
  List<Employee> get activeEmployees =>
      _employees.where((e) => e.active).toList();

  /// Employees with an active (working) clock record right now.
  List<Employee> get staffOnDuty => workingRecords
      .map((r) => employeeById(r.employeeId))
      .whereType<Employee>()
      .toList();
  int get totalStaff => _employees.length;
  int get activeStaffCount => _employees.where((e) => e.active).length;
  int get coachCount =>
      _employees.where((e) => e.role == UserRole.coach).length;
  int get shopStaffCount =>
      _employees.where((e) => e.role == UserRole.shopStaff).length;

  void addEmployee({
    required String name,
    required String email,
    required UserRole role,
    required double hourlyRate,
    bool active = true,
  }) {
    _employees.add(
      Employee(
        id: _nextId(),
        name: name,
        role: role,
        email: email,
        hourlyRate: hourlyRate,
        active: active,
      ),
    );
    notifyListeners();
  }

  void updateEmployee({
    required String id,
    required String name,
    required String email,
    required UserRole role,
    required double hourlyRate,
    required bool active,
  }) {
    final index = _employees.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _employees[index] = _employees[index].copyWith(
      name: name,
      email: email,
      role: role,
      hourlyRate: hourlyRate,
      active: active,
    );
    notifyListeners();
  }

  void setEmployeeActive(String id, bool active) {
    final index = _employees.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _employees[index] = _employees[index].copyWith(active: active);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Attendance / time tracking
  // ---------------------------------------------------------------------------
  List<ClockRecord> get clockRecords => List.unmodifiable(_clockRecords);

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  List<ClockRecord> get todayClockRecords =>
      _clockRecords.where((r) => _isToday(r.clockInTime)).toList()
        ..sort((a, b) => b.clockInTime.compareTo(a.clockInTime));

  List<ClockRecord> get workingRecords =>
      _clockRecords.where((r) => r.status == ClockStatus.working).toList();

  int recordCountByStatus(ClockStatus status) =>
      todayClockRecords.where((r) => r.status == status).length;

  /// Active (still working) record for an employee, if any.
  ClockRecord? activeRecordFor(String employeeId) {
    for (final r in _clockRecords) {
      if (r.employeeId == employeeId && r.status == ClockStatus.working) {
        return r;
      }
    }
    return null;
  }

  /// Most recent record today for an employee, if any.
  ClockRecord? latestTodayRecordFor(String employeeId) {
    final records = _clockRecords
        .where((r) => r.employeeId == employeeId && _isToday(r.clockInTime))
        .toList()
      ..sort((a, b) => b.clockInTime.compareTo(a.clockInTime));
    return records.isEmpty ? null : records.first;
  }

  /// Live hours for a record (uses now for open working records).
  double liveHours(ClockRecord r) {
    final DateTime end;
    if (r.clockOutTime != null) {
      end = r.clockOutTime!;
    } else if (r.status == ClockStatus.working) {
      end = DateTime.now();
    } else {
      end = r.clockInTime;
    }
    final minutes = end.difference(r.clockInTime).inMinutes;
    return minutes <= 0 ? 0 : minutes / 60.0;
  }

  /// Total worked hours today for an employee (completed + live working).
  double hoursWorkedToday(String employeeId) {
    return _clockRecords
        .where((r) => r.employeeId == employeeId && _isToday(r.clockInTime))
        .fold(0.0, (sum, r) => sum + liveHours(r));
  }

  /// Total worked hours today across all completed records.
  double get totalWorkHoursToday => todayClockRecords
      .where((r) => r.status == ClockStatus.completed)
      .fold(0.0, (sum, r) => sum + r.totalHours);

  void clockIn(Employee employee, {bool onSite = true, String? locationText}) {
    if (activeRecordFor(employee.id) != null) return;
    _clockRecords.add(
      ClockRecord(
        id: _nextId(),
        employeeId: employee.id,
        employeeName: employee.name,
        clockInTime: DateTime.now(),
        onSite: onSite,
        gpsLocationText: locationText ??
            'RallyClub · ${employee.name.split(' ').first} device',
      ),
    );
    notifyListeners();
  }

  /// The employee's shift for today's weekday, if any.
  Shift? todayShiftFor(String employeeId) {
    final employee = employeeById(employeeId);
    if (employee == null) return null;
    final dayAbbrev = _weekdayAbbrev(DateTime.now().weekday);
    for (final s in _shifts) {
      if (s.staffName == employee.name && s.day == dayAbbrev) return s;
    }
    return null;
  }

  void clockOut(String employeeId) {
    final record = activeRecordFor(employeeId);
    if (record == null) return;
    record.clockOutTime = DateTime.now();
    record.status = ClockStatus.completed;
    notifyListeners();
  }

  /// Compares a clock-in against the employee's shift for that weekday.
  ShiftPunctuality punctualityFor(ClockRecord record) {
    final dayAbbrev = _weekdayAbbrev(record.clockInTime.weekday);
    final employee = employeeById(record.employeeId);
    final name = employee?.name ?? record.employeeName;

    Shift? shift;
    for (final s in _shifts) {
      if (s.staffName == name && s.day == dayAbbrev) {
        shift = s;
        break;
      }
    }
    if (shift == null) return ShiftPunctuality.noShift;

    final parts = shift.startTime.split(':');
    final startMinutes = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    final inMinutes =
        record.clockInTime.hour * 60 + record.clockInTime.minute;
    final lateBy = inMinutes - startMinutes;

    if (lateBy <= 5) return ShiftPunctuality.onTime; // grace period
    if (lateBy <= 15) return ShiftPunctuality.late;
    return ShiftPunctuality.veryLate;
  }

  /// Today's records that are late, very late or have no matching shift.
  List<ClockRecord> get attendanceAlertsToday => todayClockRecords
      .where((r) => punctualityFor(r) != ShiftPunctuality.onTime)
      .toList();

  String _weekdayAbbrev(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  // ---------------------------------------------------------------------------
  // Coach sessions
  // ---------------------------------------------------------------------------
  List<CoachSession> get coachSessions => List.unmodifiable(_sessions);

  int sessionCountByStatus(String status) =>
      _sessions.where((s) => s.status == status).length;

  Map<String, int> get sessionsPerCoach {
    final map = <String, int>{};
    for (final s in _sessions) {
      map[s.coachName] = (map[s.coachName] ?? 0) + 1;
    }
    return map;
  }

  List<CoachSession> sessionsForCoach(String coachName) {
    final list =
        _sessions.where((s) => s.coachName == coachName).toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  /// Next not-yet-completed session for a coach (by start time).
  CoachSession? nextSessionForCoach(String coachName) {
    for (final s in sessionsForCoach(coachName)) {
      if (s.status != 'Completed') return s;
    }
    return null;
  }

  /// Completed coaching hours today for a coach.
  double coachHoursToday(String coachName) => _sessions
      .where((s) => s.coachName == coachName && s.status == 'Completed')
      .fold(0.0, (sum, s) => sum + s.durationHours);

  void startSession(CoachSession session) {
    session.status = 'In Progress';
    notifyListeners();
  }

  void endSession(CoachSession session) {
    session.status = 'Completed';
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Shop tasks
  // ---------------------------------------------------------------------------
  List<ShopTask> get shopTasks => List.unmodifiable(_tasks);
  List<ShopTask> get pendingShopTasks =>
      _tasks.where((t) => t.status == 'Pending').toList();
  List<ShopTask> tasksByStatus(String status) =>
      _tasks.where((t) => t.status == status).toList();

  List<ShopTask> tasksForEmployee(String employeeName) =>
      _tasks.where((t) => t.assignedTo == employeeName).toList();

  void setTaskDone(ShopTask task, bool done) {
    task.status = done ? 'Completed' : 'Pending';
    notifyListeners();
  }

  /// Moves a task one step forward: Pending -> In Progress -> Completed.
  void advanceTask(ShopTask task) {
    if (task.status == 'Pending') {
      task.status = 'In Progress';
    } else if (task.status == 'In Progress') {
      task.status = 'Completed';
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Shifts
  // ---------------------------------------------------------------------------
  List<Shift> get shifts => List.unmodifiable(_shifts);
  List<String> get weekDays => MockData.weekDays;
  int get totalWeeklyShifts => _shifts.length;
  int get assignedStaffCount =>
      _shifts.map((s) => s.staffName).toSet().length;
  List<Shift> shiftsForDay(String day) =>
      _shifts.where((s) => s.day == day).toList();

  void addShift({
    required String staffName,
    required String day,
    required UserRole role,
    required String startTime,
    required String endTime,
  }) {
    _shifts.add(
      Shift(
        id: _nextId(),
        day: day,
        staffName: staffName,
        role: role,
        startTime: startTime,
        endTime: endTime,
      ),
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Payroll (derived from employee hourly rate + mock monthly hours)
  // ---------------------------------------------------------------------------
  List<PayrollEntry> get payrollEntries => _employees
      .where((e) => e.active && e.monthlyHours > 0)
      .map(
        (e) => PayrollEntry(
          employeeName: e.name,
          role: e.role,
          hoursWorked: e.monthlyHours,
          hourlyRate: e.hourlyRate,
        ),
      )
      .toList();

  double get monthlyPayrollEstimate =>
      payrollEntries.fold(0, (sum, e) => sum + e.estimatedPay);
  double get totalPayrollHours =>
      payrollEntries.fold(0, (sum, e) => sum + e.hoursWorked);
  double get coachPayrollHours => payrollEntries
      .where((e) => e.role == UserRole.coach)
      .fold(0, (sum, e) => sum + e.hoursWorked);
  double get basePay => monthlyPayrollEstimate;
  double get estimatedPayrollWithOverhead => basePay * 1.12;
}

/// Provides the [DataStore] to the widget tree and rebuilds dependents when it
/// changes. Mirrors the pattern used by `LocaleScope`.
class DataScope extends InheritedNotifier<DataStore> {
  const DataScope({
    super.key,
    required DataStore store,
    required super.child,
  }) : super(notifier: store);

  static DataStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DataScope>();
    assert(scope != null, 'DataScope not found in widget tree');
    return scope!.notifier!;
  }
}

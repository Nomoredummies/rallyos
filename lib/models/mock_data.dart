import 'user_role.dart';

class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.isOnDuty = false,
    this.clockInTime,
    this.hourlyRate = 0,
    this.monthlyHours = 0,
    this.active = true,
  });

  final String id;
  final String name;
  final UserRole role;
  final String email;
  final bool isOnDuty;
  final String? clockInTime;
  final double hourlyRate;
  final double monthlyHours;

  /// Whether the employee account is active (can be scheduled, paid, etc.).
  /// Distinct from [isOnDuty], which means clocked in right now.
  final bool active;

  Employee copyWith({
    String? name,
    UserRole? role,
    String? email,
    bool? isOnDuty,
    String? clockInTime,
    double? hourlyRate,
    double? monthlyHours,
    bool? active,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      clockInTime: clockInTime ?? this.clockInTime,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      monthlyHours: monthlyHours ?? this.monthlyHours,
      active: active ?? this.active,
    );
  }
}

enum ClockStatus { working, completed, missingCheckout }

/// On-the-clock attendance entry for a single shift/day.
class ClockRecord {
  ClockRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.clockInTime,
    this.clockOutTime,
    this.status = ClockStatus.working,
    this.gpsLocationText = '',
    this.onSite = true,
  });

  final String id;
  final String employeeId;
  final String employeeName;
  final DateTime clockInTime;

  // Mutable: set on clock-out / marked as missing.
  DateTime? clockOutTime;
  ClockStatus status;
  final String gpsLocationText;

  /// Mock GPS check: whether the clock-in happened at the club location.
  final bool onSite;

  /// Completed hours for this record (0 while still open).
  double get totalHours {
    final end = clockOutTime;
    if (end == null) return 0;
    final minutes = end.difference(clockInTime).inMinutes;
    return minutes <= 0 ? 0 : minutes / 60.0;
  }
}

/// Punctuality of a clock-in compared to the matching shift start.
enum ShiftPunctuality { onTime, late, veryLate, noShift }

class CoachSession {
  CoachSession({
    required this.coachName,
    required this.memberName,
    required this.court,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.sessionType = 'Private Lesson',
  });

  final String coachName;
  final String memberName;
  final String court;
  final String startTime;
  final String endTime;
  final String sessionType;

  // Mutable so sessions can move Scheduled -> In Progress -> Completed.
  String status;

  double get durationHours {
    int minutes(String t) {
      final parts = t.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final diff = minutes(endTime) - minutes(startTime);
    return diff <= 0 ? 0 : diff / 60.0;
  }
}

class ShopTask {
  ShopTask({
    required this.title,
    required this.assignedTo,
    required this.priority,
    required this.status,
    this.dueTime = '',
    this.category = 'Inventory',
  });

  final String title;
  final String assignedTo;
  final String priority;

  // Mutable so tasks can move Pending -> In Progress -> Completed.
  String status;
  final String dueTime;
  final String category;
}

class Shift {
  Shift({
    required this.id,
    required this.day,
    required this.staffName,
    required this.role,
    required this.startTime,
    required this.endTime,
  });

  final String id;
  final String day;
  final String staffName;
  final UserRole role;
  final String startTime;
  final String endTime;

  String get time => '$startTime – $endTime';
}

class PayrollEntry {
  const PayrollEntry({
    required this.employeeName,
    required this.role,
    required this.hoursWorked,
    required this.hourlyRate,
  });

  final String employeeName;
  final UserRole role;
  final double hoursWorked;
  final double hourlyRate;

  double get estimatedPay => hoursWorked * hourlyRate;
}

/// Static seed data and constants. Mutable collections are produced via the
/// seed* factories and then owned/managed by [DataStore].
class MockData {
  MockData._();

  static const clubName = 'Rally Club Downtown';

  // Mock club location used for the GPS on-site check.
  static const clubLatitude = 37.7749;
  static const clubLongitude = -122.4194;
  static const clubRadiusMeters = 500.0;

  static const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static const demoUsers = <({String email, UserRole role})>[
    (email: 'owner@rallyclub.com', role: UserRole.owner),
    (email: 'manager@rallyclub.com', role: UserRole.manager),
    (email: 'coach@rallyclub.com', role: UserRole.coach),
    (email: 'shop@rallyclub.com', role: UserRole.shopStaff),
  ];

  /// Seeds today's attendance so the prototype has data on first load.
  static List<ClockRecord> seedClockRecords() {
    final now = DateTime.now();
    DateTime at(int hour, int minute) =>
        DateTime(now.year, now.month, now.day, hour, minute);

    return [
      // Currently on the clock.
      ClockRecord(
        id: 'c1',
        employeeId: '2',
        employeeName: 'Jordan Lee',
        clockInTime: at(6, 0),
        gpsLocationText: 'Front Desk',
      ),
      ClockRecord(
        id: 'c2',
        employeeId: '3',
        employeeName: 'Sam Chen',
        clockInTime: at(9, 15),
        gpsLocationText: 'Court Entrance',
      ),
      ClockRecord(
        id: 'c3',
        employeeId: '4',
        employeeName: 'Taylor Brooks',
        clockInTime: at(10, 5),
        gpsLocationText: 'Remote · 2.1km away',
        onSite: false,
      ),
      ClockRecord(
        id: 'c4',
        employeeId: '5',
        employeeName: 'Morgan Patel',
        clockInTime: at(8, 30),
        gpsLocationText: 'Pro Shop',
      ),
      // Completed earlier today.
      ClockRecord(
        id: 'c5',
        employeeId: '6',
        employeeName: 'Casey Nguyen',
        clockInTime: at(7, 30),
        clockOutTime: at(11, 30),
        status: ClockStatus.completed,
        gpsLocationText: 'Pro Shop',
      ),
      // Forgot to clock out from an earlier session.
      ClockRecord(
        id: 'c6',
        employeeId: '6',
        employeeName: 'Casey Nguyen',
        clockInTime: at(6, 0),
        status: ClockStatus.missingCheckout,
        gpsLocationText: 'Pro Shop',
      ),
    ];
  }

  static List<Employee> seedEmployees() => [
        const Employee(
          id: '1',
          name: 'Alex Rivera',
          role: UserRole.owner,
          email: 'owner@rallyclub.com',
          hourlyRate: 50.0,
        ),
        const Employee(
          id: '2',
          name: 'Jordan Lee',
          role: UserRole.manager,
          email: 'manager@rallyclub.com',
          isOnDuty: true,
          clockInTime: '08:00',
          hourlyRate: 28.0,
          monthlyHours: 168,
        ),
        const Employee(
          id: '3',
          name: 'Sam Chen',
          role: UserRole.coach,
          email: 'coach@rallyclub.com',
          isOnDuty: true,
          clockInTime: '09:15',
          hourlyRate: 35.0,
          monthlyHours: 142,
        ),
        const Employee(
          id: '4',
          name: 'Taylor Brooks',
          role: UserRole.coach,
          email: 'taylor@rallyclub.com',
          isOnDuty: true,
          clockInTime: '10:00',
          hourlyRate: 32.0,
          monthlyHours: 136,
        ),
        const Employee(
          id: '5',
          name: 'Morgan Patel',
          role: UserRole.shopStaff,
          email: 'shop@rallyclub.com',
          isOnDuty: true,
          clockInTime: '08:30',
          hourlyRate: 18.0,
          monthlyHours: 160,
        ),
        const Employee(
          id: '6',
          name: 'Casey Nguyen',
          role: UserRole.shopStaff,
          email: 'casey@rallyclub.com',
          hourlyRate: 17.0,
          monthlyHours: 152,
        ),
      ];

  static List<CoachSession> seedSessions() => [
        CoachSession(
          coachName: 'Sam Chen',
          memberName: 'Chris Adams',
          court: 'Court 1',
          startTime: '09:00',
          endTime: '10:00',
          status: 'Completed',
          sessionType: 'Private Lesson',
        ),
        CoachSession(
          coachName: 'Sam Chen',
          memberName: 'Dana Wright',
          court: 'Court 3',
          startTime: '10:30',
          endTime: '11:30',
          status: 'In Progress',
          sessionType: 'Private Lesson',
        ),
        CoachSession(
          coachName: 'Sam Chen',
          memberName: 'Junior Group',
          court: 'Court 5',
          startTime: '13:00',
          endTime: '14:00',
          status: 'Scheduled',
          sessionType: 'Group Class',
        ),
        CoachSession(
          coachName: 'Taylor Brooks',
          memberName: 'Evan Moore',
          court: 'Court 2',
          startTime: '11:00',
          endTime: '12:00',
          status: 'Scheduled',
          sessionType: 'Group Class',
        ),
        CoachSession(
          coachName: 'Taylor Brooks',
          memberName: 'Fiona Grant',
          court: 'Court 4',
          startTime: '14:00',
          endTime: '15:00',
          status: 'Scheduled',
          sessionType: 'Private Lesson',
        ),
      ];

  static List<ShopTask> seedTasks() => [
        ShopTask(
          title: 'Restock tennis balls (Pro Penn)',
          assignedTo: 'Morgan Patel',
          priority: 'High',
          status: 'Pending',
          dueTime: '12:00',
          category: 'Inventory',
        ),
        ShopTask(
          title: 'Process racket restring orders',
          assignedTo: 'Morgan Patel',
          priority: 'Medium',
          status: 'Pending',
          dueTime: '14:30',
          category: 'Restring',
        ),
        ShopTask(
          title: 'Update pro shop display',
          assignedTo: 'Morgan Patel',
          priority: 'Low',
          status: 'In Progress',
          dueTime: '16:00',
          category: 'Customer Service',
        ),
        ShopTask(
          title: 'Inventory count — grips & dampeners',
          assignedTo: 'Casey Nguyen',
          priority: 'Medium',
          status: 'Pending',
          dueTime: '17:00',
          category: 'Inventory',
        ),
        ShopTask(
          title: 'Reconcile morning register',
          assignedTo: 'Morgan Patel',
          priority: 'High',
          status: 'In Progress',
          dueTime: '13:00',
          category: 'Opening',
        ),
        ShopTask(
          title: 'Ship online racket orders',
          assignedTo: 'Casey Nguyen',
          priority: 'Medium',
          status: 'Completed',
          dueTime: '10:00',
          category: 'Restring',
        ),
        ShopTask(
          title: 'Clean demo racket wall',
          assignedTo: 'Morgan Patel',
          priority: 'Low',
          status: 'Completed',
          dueTime: '09:30',
          category: 'Opening',
        ),
      ];

  static List<Shift> seedShifts() => [
        Shift(id: 's1', day: 'Mon', staffName: 'Jordan Lee', role: UserRole.manager, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's2', day: 'Mon', staffName: 'Morgan Patel', role: UserRole.shopStaff, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's3', day: 'Mon', staffName: 'Sam Chen', role: UserRole.coach, startTime: '14:00', endTime: '22:00'),
        Shift(id: 's4', day: 'Tue', staffName: 'Jordan Lee', role: UserRole.manager, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's5', day: 'Tue', staffName: 'Casey Nguyen', role: UserRole.shopStaff, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's6', day: 'Wed', staffName: 'Morgan Patel', role: UserRole.shopStaff, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's7', day: 'Wed', staffName: 'Sam Chen', role: UserRole.coach, startTime: '14:00', endTime: '22:00'),
        Shift(id: 's8', day: 'Wed', staffName: 'Taylor Brooks', role: UserRole.coach, startTime: '14:00', endTime: '22:00'),
        Shift(id: 's9', day: 'Thu', staffName: 'Jordan Lee', role: UserRole.manager, startTime: '06:00', endTime: '14:00'),
        Shift(id: 's10', day: 'Fri', staffName: 'Taylor Brooks', role: UserRole.coach, startTime: '14:00', endTime: '22:00'),
        Shift(id: 's11', day: 'Fri', staffName: 'Casey Nguyen', role: UserRole.shopStaff, startTime: '14:00', endTime: '22:00'),
        Shift(id: 's12', day: 'Sat', staffName: 'Sam Chen', role: UserRole.coach, startTime: '08:00', endTime: '18:00'),
        Shift(id: 's13', day: 'Sat', staffName: 'Morgan Patel', role: UserRole.shopStaff, startTime: '08:00', endTime: '18:00'),
        Shift(id: 's14', day: 'Sun', staffName: 'Taylor Brooks', role: UserRole.coach, startTime: '08:00', endTime: '18:00'),
      ];
}

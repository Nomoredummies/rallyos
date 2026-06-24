import '../models/mock_data.dart';
import '../models/user_role.dart';

enum AppLocale {
  en,
  zh,
}

class AppLocalizations {
  AppLocalizations(this.locale);

  final AppLocale locale;

  bool get isEnglish => locale == AppLocale.en;

  String _t(String en, String zh) => isEnglish ? en : zh;

  // App
  String get appName => 'RallyOS';

  String get tagline => _t(
        'The Operating System for Racquet Sports Clubs',
        '网球俱乐部操作系统',
      );

  // Auth
  String get email => _t('Email', '邮箱');
  String get password => _t('Password', '密码');
  String get signIn => _t('Sign In', '登录');
  String get demoRoles => _t('Demo roles', '演示角色');
  String get welcomeBack => _t('Welcome back', '欢迎回来');
  String get signInSubtitle => _t(
        'Sign in to continue managing your club',
        '登录以继续管理您的俱乐部',
      );
  String get rememberMe => _t('Remember me', '记住我');
  String get forgotPassword => _t('Forgot password?', '忘记密码？');

  // Login marketing benefits
  String get benefitSchedulingTitle =>
      _t('Smart scheduling', '智能排班');
  String get benefitSchedulingDesc => _t(
        'Plan shifts, coaching sessions and court time in one place.',
        '在一处规划班次、教练课程和场地时间。',
      );
  String get benefitTeamTitle => _t('Unified team operations', '统一团队运营');
  String get benefitTeamDesc => _t(
        'Track staff, clock-ins and shop tasks across your club.',
        '跨俱乐部跟踪员工、打卡和商店任务。',
      );
  String get benefitPayrollTitle => _t('Payroll made simple', '薪资轻松搞定');
  String get benefitPayrollDesc => _t(
        'Estimate payroll and export reports in a few clicks.',
        '只需几次点击即可预估薪资并导出报表。',
      );
  String get loginMarketingHeadline => _t(
        'Run your racquet club like a pro.',
        '像专业团队一样运营你的球类俱乐部。',
      );

  // Dashboard
  String get ownerDashboard => _t('Owner Dashboard', '业主仪表盘');
  String get goodMorningAlex => _t('Good morning, Alex', '早上好，Alex');
  String dashboardSubtitle(String clubName) => _t(
        'Here\'s what\'s happening at $clubName today.',
        '以下是 $clubName 今日概况。',
      );
  String get manage => _t('Manage', '管理');
  String get staffOnDuty => _t('Staff on Duty', '在岗员工');
  String activeCount(int count) => _t('$count active', '$count 人在岗');
  String get noStaffOnDuty => _t(
        'No staff currently on duty.',
        '当前无在岗员工。',
      );
  String clockedInSubtitle(String role, String time) => _t(
        '$role · Clocked in $time',
        '$role · 打卡 $time',
      );
  String get todaysClockInRecords => _t(
        'Today\'s Clock-In Records',
        '今日打卡记录',
      );
  String clockInRange(String clockIn, String? clockOut) {
    if (clockOut != null) return '$clockIn – $clockOut';
    return _t('$clockIn – active', '$clockIn – 进行中');
  }
  String get todaysCoachSessions => _t(
        'Today\'s Coach Sessions',
        '今日教练课程',
      );
  String get pendingShopTasks => _t('Pending Shop Tasks', '待处理商店任务');
  String pendingCount(int count) => _t('$count pending', '$count 项待处理');
  String get noPendingTasks => _t('No pending tasks.', '暂无待处理任务。');
  String assignedTo(String name) => _t('Assigned to $name', '负责人：$name');
  String get monthlyPayrollEstimate => _t(
        'Monthly Payroll Estimate',
        '本月薪资预估',
      );
  String payrollBasedOn(int count) => _t(
        'Based on $count employees this month',
        '基于本月 $count 名员工',
      );

  // Navigation
  String get employeeManagement => _t('Employee Management', '员工管理');
  String get shiftManagement => _t('Shift Management', '排班管理');
  String get coachSessions => _t('Coach Sessions', '教练课程');
  String get shopTasks => _t('Shop Tasks', '商店任务');
  String get payrollReport => _t('Payroll Report', '薪资报表');

  // Manage module descriptions
  String get employeeManagementDesc => _t(
        'Manage staff profiles, roles and permissions.',
        '管理员工档案、角色和权限。',
      );
  String get shiftManagementDesc => _t(
        'Create shifts, assign staff and track coverage.',
        '创建班次、分配员工并跟踪排班。',
      );
  String get coachSessionsDesc => _t(
        'Manage coaching schedules and lessons.',
        '管理教练日程和课程。',
      );
  String get shopTasksDesc => _t(
        'Track inventory, orders and store operations.',
        '跟踪库存、订单和门店运营。',
      );
  String get payrollReportDesc => _t(
        'Generate payroll and export reports.',
        '生成薪资并导出报表。',
      );

  // KPI trends & secondary info
  String trendVsYesterday(int count) {
    final sign = count >= 0 ? '+$count' : '$count';
    return _t('$sign vs yesterday', '$sign 较昨日');
  }

  String get onSchedule => _t('On schedule', '按计划进行');
  String get dueThisMonth => _t('Due this month', '本月应付');

  // Employee management
  String onDutySince(String time) => _t('On duty since $time', '在岗自 $time');

  // Shifts
  String shiftName(String key) {
    switch (key) {
      case 'Morning':
        return _t('Morning', '早班');
      case 'Afternoon':
        return _t('Afternoon', '午班');
      case 'Evening':
        return _t('Evening', '晚班');
      case 'Weekend':
        return _t('Weekend', '周末班');
      default:
        return key;
    }
  }

  // Coach sessions
  String sessionTitle(String coach, String member) =>
      _t('$coach with $member', '$coach 与 $member');

  // Payroll
  String get june2026Estimate => _t('June 2026 Estimate', '2026年6月预估');
  String totalPayrollFor(int count) => _t(
        'Total estimated payroll for $count employees',
        '$count 名员工薪资预估合计',
      );
  String payrollEntrySubtitle(
    String role,
    double hours,
    String hourlyRate,
  ) =>
      _t(
        '$role · ${hours.toStringAsFixed(0)} hrs @ $hourlyRate/hr',
        '$role · ${hours.toStringAsFixed(0)} 小时 @ $hourlyRate/小时',
      );

  // Club
  String get clubName => _t('Rally Club Downtown', '拉力市中心俱乐部');

  // Roles
  String roleLabel(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return _t('Owner', '业主');
      case UserRole.manager:
        return _t('Manager', '经理');
      case UserRole.coach:
        return _t('Coach', '教练');
      case UserRole.shopStaff:
        return _t('Shop Staff', '商店员工');
    }
  }

  // Status & priority
  String statusLabel(String status) {
    switch (status) {
      case 'Completed':
        return _t('Completed', '已完成');
      case 'In Progress':
        return _t('In Progress', '进行中');
      case 'Scheduled':
        return _t('Scheduled', '已安排');
      case 'Pending':
        return _t('Pending', '待处理');
      default:
        return status;
    }
  }

  String priorityLabel(String priority) {
    switch (priority) {
      case 'High':
        return _t('High', '高');
      case 'Medium':
        return _t('Medium', '中');
      case 'Low':
        return _t('Low', '低');
      default:
        return priority;
    }
  }

  // Mock content
  String courtLabel(String court) {
    if (court == 'Court 1') return _t('Court 1', '1号球场');
    if (court == 'Court 2') return _t('Court 2', '2号球场');
    if (court == 'Court 3') return _t('Court 3', '3号球场');
    if (court == 'Court 4') return _t('Court 4', '4号球场');
    return court;
  }

  String shopTaskTitle(String title) {
    switch (title) {
      case 'Restock tennis balls (Pro Penn)':
        return _t(
          'Restock tennis balls (Pro Penn)',
          '补货网球（Pro Penn）',
        );
      case 'Process racket restring orders':
        return _t('Process racket restring orders', '处理球拍穿线订单');
      case 'Update pro shop display':
        return _t('Update pro shop display', '更新专业商店陈列');
      case 'Inventory count — grips & dampeners':
        return _t(
          'Inventory count — grips & dampeners',
          '清点握把和避震器库存',
        );
      default:
        return title;
    }
  }

  // Shared actions / table headers
  String get search => _t('Search', '搜索');
  String get allRoles => _t('All roles', '所有角色');
  String get colName => _t('Name', '姓名');
  String get colRole => _t('Role', '角色');
  String get colEmail => _t('Email', '邮箱');
  String get colRate => _t('Rate', '时薪');
  String get colStatus => _t('Status', '状态');
  String get colHours => _t('Hours', '工时');
  String get colTotal => _t('Total', '合计');
  String get statusActive => _t('Active', '在岗');
  String get statusOffDuty => _t('Off duty', '休息');
  String get noResults => _t('Nothing to show yet.', '暂无内容。');
  String ratePerHour(String rate) => _t('$rate/hr', '$rate/小时');
  String hoursValue(double hours) =>
      _t('${hours.toStringAsFixed(0)} hrs', '${hours.toStringAsFixed(0)} 小时');

  // Employee management page
  String get employeeManagementSubtitle =>
      _t('Manage your team, roles and pay.', '管理团队、角色和薪酬。');
  String get addEmployee => _t('Add Employee', '添加员工');
  String get searchEmployees =>
      _t('Search employees…', '搜索员工…');
  String get totalStaff => _t('Total Staff', '员工总数');
  String get activeStaffLabel => _t('Active Staff', '在岗员工');
  String get coachesLabel => _t('Coaches', '教练');
  String get shopStaffLabel => _t('Shop Staff', '商店员工');
  String get teamDirectory => _t('Team Directory', '团队目录');

  // Shift management page
  String get shiftManagementSubtitle =>
      _t('Plan weekly shifts and staff coverage.', '规划每周班次与人员覆盖。');
  String get createShift => _t('Create Shift', '创建班次');
  String get weeklySchedule => _t('Weekly Schedule', '每周排班');
  String get staffCoverage => _t('Staff Coverage', '人员覆盖');
  String get shiftsThisWeek => _t('Shifts This Week', '本周班次');
  String get staffAssigned => _t('Staff Assigned', '已排员工');
  String get daysCovered => _t('Days Covered', '覆盖天数');
  String get noShifts => _t('No shifts', '无班次');
  String shiftCount(int count) => _t('$count shifts', '$count 个班次');
  String dayLabel(String key) {
    switch (key) {
      case 'Mon':
        return _t('Monday', '周一');
      case 'Tue':
        return _t('Tuesday', '周二');
      case 'Wed':
        return _t('Wednesday', '周三');
      case 'Thu':
        return _t('Thursday', '周四');
      case 'Fri':
        return _t('Friday', '周五');
      case 'Sat':
        return _t('Saturday', '周六');
      case 'Sun':
        return _t('Sunday', '周日');
      default:
        return key;
    }
  }

  // Coach sessions page
  String get coachSessionsSubtitle =>
      _t("Track today's lessons and coach utilization.", '跟踪今日课程与教练利用率。');
  String get todaysSessions => _t("Today's Sessions", '今日课程');
  String get coachUtilization => _t('Coach Utilization', '教练利用率');
  String get totalSessions => _t('Total Sessions', '课程总数');
  String get scheduledLabel => _t('Scheduled', '已安排');
  String get inProgressLabel => _t('In Progress', '进行中');
  String get completedLabel => _t('Completed', '已完成');
  String get start => _t('Start', '开始');
  String get end => _t('End', '结束');
  String sessionsToday(int count) => _t('$count today', '今日 $count 节');

  // Shop tasks page
  String get shopTasksSubtitle =>
      _t('Organize store operations on a task board.', '在任务看板上组织门店运营。');
  String get boardToDo => _t('To Do', '待办');
  String get boardInProgress => _t('In Progress', '进行中');
  String get boardDone => _t('Done', '已完成');
  String get newTask => _t('New Task', '新建任务');
  String dueAt(String time) => _t('Due $time', '截止 $time');
  String get noTasks => _t('No tasks', '无任务');

  // Payroll report page
  String get payrollReportSubtitle =>
      _t('Review hours and estimated payroll.', '查看工时与预估薪资。');
  String get exportCsv => _t('Export CSV', '导出CSV');
  String get totalHours => _t('Total Hours', '总工时');
  String get coachHours => _t('Coach Hours', '教练工时');
  String get basePay => _t('Base Pay', '基本工资');
  String get estimatedPayroll => _t('Estimated Payroll', '预估薪资');
  String get payrollBreakdown => _t('Payroll Breakdown', '薪资明细');
  String get exportStarted =>
      _t('CSV export started (demo)', 'CSV 导出已开始（演示）');

  // Dialogs & forms
  String get save => _t('Save', '保存');
  String get cancel => _t('Cancel', '取消');
  String get fieldRequired => _t('Required', '必填');
  String get invalidNumber => _t('Enter a valid number', '请输入有效数字');
  String get formFullName => _t('Full name', '姓名');
  String get formHourlyRate => _t('Hourly rate', '时薪');
  String get formEmployee => _t('Employee', '员工');
  String get formDay => _t('Day', '日期');
  String get formStartTime => _t('Start time', '开始时间');
  String get formEndTime => _t('End time', '结束时间');
  String get employeeAdded => _t('Employee added', '已添加员工');
  String get employeeUpdated => _t('Employee updated', '已更新员工');
  String get shiftCreated => _t('Shift created', '已创建班次');
  String get editEmployee => _t('Edit Employee', '编辑员工');
  String get activate => _t('Activate', '启用');
  String get deactivate => _t('Deactivate', '停用');
  String get formActive => _t('Active', '启用');
  String get statusInactive => _t('Inactive', '已停用');

  // Task board actions
  String get moveToInProgress => _t('Start', '开始处理');
  String get markAsDone => _t('Mark Done', '标记完成');

  // Attendance & time tracking — navigation
  String get attendance => _t('Attendance', '考勤');
  String get attendanceDesc => _t(
        'Track clock-ins, hours and punctuality.',
        '跟踪打卡、工时与准点情况。',
      );
  String get timeClock => _t('Time Clock', '打卡');
  String get timeClockDesc => _t(
        'Clock in and out and view worked hours.',
        '上下班打卡并查看工时。',
      );

  // Time clock (employee home) page
  String get timeClockSubtitle =>
      _t('Clock in and out for your shift.', '为你的班次打卡。');
  String get selectEmployee => _t('Select employee', '选择员工');
  String get currentStatus => _t('Current status', '当前状态');
  String get statusWorking => _t('Working', '工作中');
  String get statusNotWorking => _t('Not Working', '未工作');
  String get startWork => _t('Start Work', '开始工作');
  String get endWork => _t('End Work', '结束工作');
  String get todayStartTime => _t("Today's start time", '今日开始时间');
  String get todayWorkedHours => _t("Today's worked hours", '今日工时');
  String get gpsLocation => _t('Location', '位置');
  String get noClockInYet => _t('Not clocked in yet', '尚未打卡');

  // Attendance page
  String get attendanceSubtitle =>
      _t("Today's clock records and hours.", '今日打卡记录与工时。');
  String get colClockIn => _t('Clock In', '上班');
  String get colClockOut => _t('Clock Out', '下班');
  String get colShift => _t('Shift', '班次');
  String get notCheckedOut => _t('—', '—');
  String get filterAll => _t('All', '全部');
  String get filterWorking => _t('Working', '工作中');
  String get filterCompleted => _t('Completed', '已完成');
  String get filterMissing => _t('Missing Checkout', '缺少下班');
  String get workingNow => _t('Working Now', '当前工作');
  String get completedToday => _t('Completed', '已完成');
  String get missingCheckouts => _t('Missing Checkout', '缺少下班');
  String get totalWorkHoursToday => _t('Work Hours Today', '今日工时');
  String get noRecords => _t('No clock records yet.', '暂无打卡记录。');

  String hoursDecimal(double hours) => _t(
        '${hours.toStringAsFixed(1)} h',
        '${hours.toStringAsFixed(1)} 小时',
      );

  String clockStatusLabel(ClockStatus status) {
    switch (status) {
      case ClockStatus.working:
        return _t('Working', '工作中');
      case ClockStatus.completed:
        return _t('Completed', '已完成');
      case ClockStatus.missingCheckout:
        return _t('Missing Checkout', '缺少下班');
    }
  }

  String punctualityLabel(ShiftPunctuality punctuality) {
    switch (punctuality) {
      case ShiftPunctuality.onTime:
        return _t('On Time', '准时');
      case ShiftPunctuality.late:
        return _t('Late', '迟到');
      case ShiftPunctuality.veryLate:
        return _t('Very Late', '严重迟到');
      case ShiftPunctuality.noShift:
        return _t('No Shift', '无班次');
    }
  }

  // GPS on-site check
  String get onSite => _t('On Site', '在场');
  String get offSite => _t('Off Site', '离场');
  String gpsLabel(bool isOnSite) => isOnSite ? onSite : offSite;

  // Employee portal
  String get myPortal => _t('My Portal', '我的工作台');
  String get signOut => _t('Sign out', '退出登录');
  String greeting(String name) => _t('Hi, $name', '你好，$name');
  String get todayShift => _t("Today's shift", '今日班次');
  String get noShiftToday => _t('No shift scheduled today', '今日没有排班');
  String get workStatusLabel => _t('Work status', '工作状态');
  String get gpsStatusLabel => _t('GPS', '定位');
  String get attendanceStatusLabel => _t('Attendance', '考勤');
  String get requestingLocation => _t('Getting location…', '正在获取定位…');
  String get locationDenied =>
      _t('Location permission denied', '定位权限被拒绝');
  String get locationUnavailable =>
      _t('Location unavailable', '无法获取定位');
  String get clockedInToast => _t('Clocked in', '已上班打卡');
  String get clockedOutToast => _t('Clocked out', '已下班打卡');
  String get notClockedIn => _t('Not clocked in', '未打卡');

  // Coach portal
  String get coachingToday => _t("Today's Coaching", '今日教学');
  String get nextSession => _t('Next session', '下一节课');
  String get noSessionsToday => _t('No sessions today', '今日没有课程');
  String get coachingHoursToday => _t('Coaching hours today', '今日教学工时');
  String get coachNote => _t('Coach note', '教练备注');
  String get coachNoteHint =>
      _t('Add a note about today…', '添加今日备注…');
  String sessionTypeLabel(String type) {
    switch (type) {
      case 'Private Lesson':
        return _t('Private Lesson', '私教课');
      case 'Group Class':
        return _t('Group Class', '团体课');
      case 'Clinic':
        return _t('Clinic', '训练营');
      default:
        return type;
    }
  }

  // Shop staff portal
  String get taskProgress => _t('Task progress', '任务进度');
  String get allTasksDone => _t('All tasks complete', '所有任务已完成');
  String get markDone => _t('Mark done', '标记完成');
  String categoryLabel(String category) {
    switch (category) {
      case 'Opening':
        return _t('Opening Checklist', '开店清单');
      case 'Inventory':
        return _t('Inventory', '库存');
      case 'Restring':
        return _t('Restring Orders', '穿线订单');
      case 'Customer Service':
        return _t('Customer Service', '客户服务');
      default:
        return category;
    }
  }

  // Manager portal
  String get staffWorkingNow => _t('Staff Working Now', '当前在岗员工');
  String get attendanceAlerts => _t('Attendance Alerts', '考勤提醒');
  String get noAttendanceAlerts =>
      _t('No attendance alerts', '暂无考勤提醒');
  String get coachingOverview => _t('Coaching Overview', '教学概览');
  String get quickLinks => _t('Quick Links', '快捷入口');

  // Language switch
  String get switchToChinese => '中文';
  String get switchToEnglish => 'EN';
  String get languageButtonLabel =>
      isEnglish ? switchToChinese : switchToEnglish;
}

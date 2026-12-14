import 'package:flutter/material.dart';

import '../backend/local_store.dart';
import 'models.dart';

/// App logic plus the on-phone backend. Every change is saved on the phone
/// (see [LocalStore]), so accounts, bookings, seats and sales are still there
/// after the app is closed. Passenger and conductor modes on the same phone
/// share this data, so a seat booked as a passenger shows up for the conductor.
class AppState extends ChangeNotifier {
  AppState({LocalStore? store}) : _store = store ?? LocalStore() {
    _seed();
  }

  final LocalStore _store;
  bool loaded = false;

  // ------------------------------------------------------------- accounts
  static const demoPassword = 'demo1234';
  final Map<String, UserAccount> users = {};
  String? currentUserId;
  Role role = Role.passenger;
  bool arrivalAlerts = true;
  bool delayAlerts = true;

  UserAccount? get user => currentUserId == null ? null : users[currentUserId];
  bool get signedIn => user != null;

  String get passengerName => user?.role == Role.passenger ? user!.name : 'Dilini Perera';
  String get passengerPhone => user?.role == Role.passenger ? user!.phone : '+94 77 123 4567';
  String get passengerEmail => user?.role == Role.passenger ? user!.email : 'dilini.perera@gmail.com';
  String get conductorName => user?.role == Role.conductor ? user!.name : 'Sunil Fernando';
  String get conductorId => user?.role == Role.conductor ? user!.conductorId : 'CND-1042';
  String get initials => user?.initials ?? 'DP';

  UserAccount _newUser(String id, Role r, String name, String phone, String password,
      {String email = '', String conductorId = '', String licence = '', bool approved = true, bool verified = true}) {
    final salt = PasswordHasher.newSalt();
    return UserAccount(
      id: id,
      role: r,
      name: name,
      phone: phone,
      email: email,
      conductorId: conductorId,
      licence: licence,
      salt: salt,
      passwordHash: PasswordHasher.hash(password, salt),
      approved: approved,
      phoneVerified: verified,
    );
  }

  UserAccount? _find(Role r, String login) {
    final l = login.trim().toLowerCase();
    if (l.isEmpty) return null;
    final phone = normalizePhone(l);
    for (final u in users.values) {
      if (u.role != r) continue;
      if (u.email.isNotEmpty && u.email.toLowerCase() == l) return u;
      if (u.conductorId.isNotEmpty && u.conductorId.toLowerCase() == l) return u;
      if (phone.length >= 7 && normalizePhone(u.phone) == phone) return u;
    }
    return null;
  }

  /// Returns an error message, or null when signed in.
  String? signIn(Role r, String login, String password) {
    final u = _find(r, login);
    if (u == null) {
      return r == Role.passenger ? 'No passenger account with that email or phone. Create an account first.' : 'No conductor with that ID or phone. Register your bus first.';
    }
    if (!PasswordHasher.verify(password, u.salt, u.passwordHash)) return 'Wrong password. Try again or reset it.';
    if (r == Role.conductor && !u.approved) return 'Your registration is still waiting for admin approval.';
    currentUserId = u.id;
    role = r;
    _changed();
    return null;
  }

  void signOut() {
    currentUserId = null;
    selectedSeat = null;
    holdUntil = null;
    _changed();
  }

  String? _pendingPassengerId;

  /// P2: creates the account; it is used after the phone number is verified (P3).
  String? registerPassenger({required String name, required String phone, required String email, required String password}) {
    if (name.trim().isEmpty) return 'Enter your name.';
    if (normalizePhone(phone).length < 9) return 'Enter a valid mobile number.';
    if (password.length < 8) return 'Use at least 8 characters for the password.';
    if (_find(Role.passenger, phone) != null) return 'An account with this mobile number already exists. Sign in instead.';
    if (email.trim().isNotEmpty && _find(Role.passenger, email) != null) return 'An account with this email already exists. Sign in instead.';
    final id = 'p-${DateTime.now().millisecondsSinceEpoch}';
    users[id] = _newUser(id, Role.passenger, name.trim(), phone.trim(), password, email: email.trim(), verified: false);
    _pendingPassengerId = id;
    _changed();
    return null;
  }

  /// P3: the code was entered, so the new account is verified and signed in.
  void verifyPhone() {
    final id = _pendingPassengerId;
    if (id != null && users[id] != null) {
      users[id]!.phoneVerified = true;
      currentUserId = id;
      role = Role.passenger;
      _pendingPassengerId = null;
    } else {
      // Opened without a new account (demo): sign in as the sample passenger.
      currentUserId = 'p-dilini';
      role = Role.passenger;
    }
    _changed();
  }

  // Conductor registration (C2–C4)
  Map<String, String> conductorDraft = {};
  String? pendingConductorId;

  String? saveConductorDetails({required String name, required String phone, required String licence, required String password}) {
    if (name.trim().isEmpty) return 'Enter your full name.';
    if (normalizePhone(phone).length < 9) return 'Enter a valid mobile number.';
    if (licence.trim().isEmpty) return 'Enter your conductor licence number.';
    if (password.length < 8) return 'Use at least 8 characters for the password.';
    final existing = _find(Role.conductor, phone);
    if (existing != null && existing.id != pendingConductorId) return 'A conductor with this mobile number is already registered.';
    conductorDraft = {'name': name.trim(), 'phone': phone.trim(), 'licence': licence.trim(), 'password': password};
    return null;
  }

  /// C3: submit for approval. Returns the new conductor ID.
  String submitConductor({required String plate, required String seats, required String busType, required String route}) {
    final n = users.values.where((u) => u.role == Role.conductor).length;
    final cid = 'CND-${1042 + n}';
    final id = 'c-${DateTime.now().millisecondsSinceEpoch}';
    users[id] = _newUser(id, Role.conductor, conductorDraft['name'] ?? 'New conductor', conductorDraft['phone'] ?? '', conductorDraft['password'] ?? demoPassword,
        conductorId: cid, licence: conductorDraft['licence'] ?? '', approved: false);
    pendingConductorId = id;
    conductorDraft = {...conductorDraft, 'plate': plate, 'seats': seats, 'busType': busType, 'route': route};
    _changed();
    return cid;
  }

  UserAccount? get pendingConductor => pendingConductorId == null ? null : users[pendingConductorId];

  /// Demo stand-in for the admin pressing Approve on A7: approves and signs in.
  void approvePendingConductor() {
    final u = pendingConductor;
    if (u == null) {
      currentUserId = 'c-sunil';
    } else {
      u.approved = true;
      currentUserId = u.id;
      pendingConductorId = null;
    }
    role = Role.conductor;
    _changed();
  }

  /// P4 / C5: set a new password for the account with this phone number.
  String? resetPassword(Role r, String phone, String newPassword) {
    if (newPassword.length < 8) return 'Use at least 8 characters.';
    final u = _find(r, phone);
    if (u == null) return 'No ${r == Role.passenger ? 'passenger' : 'conductor'} account uses this mobile number.';
    u.salt = PasswordHasher.newSalt();
    u.passwordHash = PasswordHasher.hash(newPassword, u.salt);
    _changed();
    return null;
  }

  void updateProfile({String? name, String? email}) {
    final u = user;
    if (u == null) return;
    if (name != null && name.trim().isNotEmpty) u.name = name.trim();
    if (email != null) u.email = email.trim();
    _changed();
  }

  void setAlerts({bool? arrival, bool? delay}) {
    if (arrival != null) arrivalAlerts = arrival;
    if (delay != null) delayAlerts = delay;
    _changed();
  }

  // ------------------------------------------------------------- route (fixed sample timetable)
  static const routeCode = 'EX 01';
  static const plate = 'ND-4521';
  static const stops = [
    Stop('Makumbura', '07:55', 'Departed on time'),
    Stop('Kahathuduwa', '08:12', 'Your stop'),
    Stop('Gelanigama', '08:24'),
    Stop('Dodangoda', '08:40'),
    Stop('Welipenna', '08:58'),
    Stop('Galle', '09:35'),
  ];

  List<Trip> get trips => [
        Trip(dep: '08:12', arr: '09:35', duration: '1 h 23 min', route: 'EX 01', plate: 'ND-4521', price: 1150, seatsFree: freeCount, live: true, status: 'Live · 4 min away'),
        const Trip(dep: '08:40', arr: '10:05', duration: '1 h 25 min', route: 'EX 01', plate: 'NB-3307', price: 1150, seatsFree: 3, live: true, status: 'Live · 32 min away'),
        const Trip(dep: '09:30', arr: '10:52', duration: '1 h 22 min', route: 'EX 01', plate: 'ND-0915', price: 1150, seatsFree: 26, live: false, status: 'Scheduled'),
        const Trip(dep: '10:45', arr: '12:10', duration: '1 h 25 min', route: 'EX 03', plate: 'NB-1820', price: 1100, seatsFree: 31, live: false, status: 'Scheduled'),
        const Trip(dep: '12:00', arr: '13:24', duration: '1 h 24 min', route: 'EX 01', plate: 'NC-5530', price: 1150, seatsFree: 0, live: false, status: 'Full'),
      ];

  List<NearBus> get nearBuses => [
        NearBus('Makumbura → Galle', 'EX 01', 'ND-4521', '08:12', 4, freeCount),
        const NearBus('Makumbura → Matara', 'EX 02', 'NC-7810', '08:28', 20, 3),
        const NearBus('Kadawatha → Galle', 'EX 03', 'NA-2291', '08:46', 34, 0),
      ];

  // ------------------------------------------------------------- seats (bus ND-4521, 49 seats)
  static const seatCount = 49;
  final Map<int, SeatState> seats = {};
  final Map<int, BookedSeatInfo> bookedInfo = {};
  int? selectedSeat;
  DateTime? holdUntil;

  int count(SeatState s) => seats.values.where((v) => v == s).length;
  int get freeCount => count(SeatState.free);
  int get bookedCount => count(SeatState.booked);
  int get onBoardCount => count(SeatState.occupied);
  List<int> get freeSeats => [for (var i = 1; i <= seatCount; i++) if (seats[i] == SeatState.free) i];

  SeatState seatState(int n) => n == selectedSeat ? SeatState.selected : (seats[n] ?? SeatState.free);

  void selectSeat(int n) {
    if (seats[n] != SeatState.free) return;
    selectedSeat = selectedSeat == n ? null : n;
    notifyListeners();
  }

  void startHold() {
    holdUntil = DateTime.now().add(const Duration(minutes: 5));
    notifyListeners();
  }

  void releaseHold({bool expired = false}) {
    if (expired && selectedSeat != null) {
      _notice('Seat hold expired', 'Seat $selectedSeat on $plate was released because the payment wasn\'t finished.', NoticeType.expired);
    }
    holdUntil = null;
    selectedSeat = null;
    _changed();
  }

  // ------------------------------------------------------------- tickets
  int nextTicketNo = 20431;
  Ticket? lastTicket;
  final List<Ticket> tickets = [];

  /// Tickets of the signed-in passenger.
  List<Ticket> get myTickets => tickets.where((t) => t.ownerId == currentUserId).toList();
  Ticket? get nextTrip {
    for (final t in myTickets) {
      if (t.status == TicketStatus.valid) return t;
    }
    return null;
  }

  String _newTicketId() => 'CB-${nextTicketNo++}';

  /// Payment succeeded: the held seat becomes Booked for everyone.
  Ticket confirmPayment(PayMethod method) {
    final seat = selectedSeat ?? (freeSeats.isNotEmpty ? freeSeats.first : 1);
    final t = Ticket(
        id: _newTicketId(),
        from: 'Kahathuduwa',
        to: 'Galle',
        dep: '08:12',
        arr: '09:35',
        date: DateTime(2026, 12, 10),
        seat: seat,
        route: routeCode,
        plate: plate,
        amount: 1150,
        status: TicketStatus.valid,
        passenger: passengerName,
        ownerId: currentUserId ?? 'p-dilini');
    seats[seat] = SeatState.booked;
    bookedInfo[seat] = BookedSeatInfo(t.id, passengerName, 'Kahathuduwa', 'Galle', 'LKR 1,150 · ${method == PayMethod.card ? 'PayHere' : 'wallet'}');
    selectedSeat = null;
    holdUntil = null;
    tickets.insert(0, t);
    lastTicket = t;
    _notice('Payment received', 'LKR 1,150 paid for ticket ${t.id}. Seat $seat is yours.', NoticeType.payment);
    _changed();
    return t;
  }

  // ------------------------------------------------------------- notifications
  final List<AppNotice> notices = [];
  int get unreadCount => notices.where((n) => n.unread).length;

  void _notice(String title, String body, NoticeType type) {
    notices.insert(0, AppNotice(title, body, 'now', type, unread: true));
    if (notices.length > 40) notices.removeLast();
  }

  void markAllRead() {
    for (final n in notices) {
      n.unread = false;
    }
    _changed();
  }

  // ------------------------------------------------------------- conductor
  bool sharingGps = true;
  bool departed = false;
  int cashTotal = 38400;
  int cardTotal = 13200;
  int ticketsSold = 46;
  int appScanned = 58;
  int cashTickets = 34;
  final List<Sale> sales = [];

  void toggleGps() {
    sharingGps = !sharingGps;
    _changed();
  }

  void markOnBoard(int seat) {
    if (seats[seat] == SeatState.booked) {
      appScanned++;
      final info = bookedInfo[seat];
      if (info != null) {
        final i = tickets.indexWhere((t) => t.id == info.ticketId && t.status == TicketStatus.valid);
        if (i >= 0) tickets[i] = tickets[i].copyWith(status: TicketStatus.completed);
      }
    }
    seats[seat] = SeatState.occupied;
    _changed();
  }

  void freeSeat(int seat) {
    seats[seat] = SeatState.free;
    bookedInfo.remove(seat);
    _changed();
  }

  /// Walk-in passenger: ticket issued and seat marked as on board at once.
  Sale issueTicket({required int seat, required String to, required int fare, required PayMethod method}) {
    final now = TimeOfDay.now();
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final s = Sale(_newTicketId(), seat, 'Kahathuduwa', to, method, time, fare);
    sales.insert(0, s);
    seats[seat] = SeatState.occupied;
    ticketsSold++;
    if (method == PayMethod.cash) {
      cashTotal += fare;
      cashTickets++;
    } else {
      cardTotal += fare;
    }
    _changed();
    return s;
  }

  int? get nextBookedSeat {
    final booked = [for (var i = 1; i <= seatCount; i++) if (seats[i] == SeatState.booked) i];
    if (booked.isEmpty) return null;
    final lt = lastTicket;
    if (lt != null && seats[lt.seat] == SeatState.booked) return lt.seat;
    return booked.first;
  }

  void confirmDeparture() {
    departed = true;
    _changed();
  }

  void handOverCash() {
    cashTotal = 0;
    cashTickets = 0;
    _changed();
  }

  /// Puts the bus back to the start of the trip (seats, departure), keeping accounts and tickets.
  void resetTrip() {
    _seedTrip();
    departed = false;
    _changed();
  }

  /// Deletes everything saved on the phone and starts again from the sample data.
  Future<void> resetAll() async {
    await _store.clear();
    _seed();
    notifyListeners();
  }

  // ------------------------------------------------------------- storage
  void _changed() {
    notifyListeners();
    _store.save(toJson());
  }

  Future<void> init() async {
    final data = await _store.load();
    if (data != null) {
      try {
        _fromJson(data);
      } catch (_) {
        _seed();
      }
    } else {
      await _store.save(toJson());
    }
    loaded = true;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'users': [for (final u in users.values) u.toJson()],
        'currentUserId': currentUserId,
        'role': role.name,
        'arrivalAlerts': arrivalAlerts,
        'delayAlerts': delayAlerts,
        'seats': {for (final e in seats.entries) '${e.key}': e.value.name},
        'bookedInfo': {for (final e in bookedInfo.entries) '${e.key}': e.value.toJson()},
        'nextTicketNo': nextTicketNo,
        'lastTicketId': lastTicket?.id,
        'tickets': [for (final t in tickets) t.toJson()],
        'notices': [for (final n in notices) n.toJson()],
        'sharingGps': sharingGps,
        'departed': departed,
        'cashTotal': cashTotal,
        'cardTotal': cardTotal,
        'ticketsSold': ticketsSold,
        'appScanned': appScanned,
        'cashTickets': cashTickets,
        'sales': [for (final s in sales) s.toJson()],
        'pendingConductorId': pendingConductorId,
      };

  void _fromJson(Map<String, dynamic> j) {
    users
      ..clear()
      ..addEntries([for (final u in (j['users'] as List? ?? [])) UserAccount.fromJson(Map<String, dynamic>.from(u as Map))].map((u) => MapEntry(u.id, u)));
    if (users.isEmpty) _seedUsers();
    currentUserId = j['currentUserId'] as String?;
    if (currentUserId != null && !users.containsKey(currentUserId)) currentUserId = null;
    role = user?.role ?? Role.passenger;
    arrivalAlerts = j['arrivalAlerts'] as bool? ?? true;
    delayAlerts = j['delayAlerts'] as bool? ?? true;
    seats.clear();
    final sj = Map<String, dynamic>.from(j['seats'] as Map? ?? {});
    for (var i = 1; i <= seatCount; i++) {
      final name = sj['$i'];
      seats[i] = SeatState.values.firstWhere((v) => v.name == name && v != SeatState.selected, orElse: () => SeatState.free);
    }
    bookedInfo
      ..clear()
      ..addAll({for (final e in Map<String, dynamic>.from(j['bookedInfo'] as Map? ?? {}).entries) int.parse(e.key): BookedSeatInfo.fromJson(Map<String, dynamic>.from(e.value as Map))});
    nextTicketNo = (j['nextTicketNo'] as num?)?.toInt() ?? 20431;
    tickets
      ..clear()
      ..addAll([for (final t in (j['tickets'] as List? ?? [])) Ticket.fromJson(Map<String, dynamic>.from(t as Map))]);
    final lastId = j['lastTicketId'] as String?;
    lastTicket = lastId == null ? null : tickets.where((t) => t.id == lastId).firstOrNull;
    notices
      ..clear()
      ..addAll([for (final n in (j['notices'] as List? ?? [])) AppNotice.fromJson(Map<String, dynamic>.from(n as Map))]);
    sharingGps = j['sharingGps'] as bool? ?? true;
    departed = j['departed'] as bool? ?? false;
    cashTotal = (j['cashTotal'] as num?)?.toInt() ?? 0;
    cardTotal = (j['cardTotal'] as num?)?.toInt() ?? 0;
    ticketsSold = (j['ticketsSold'] as num?)?.toInt() ?? 0;
    appScanned = (j['appScanned'] as num?)?.toInt() ?? 0;
    cashTickets = (j['cashTickets'] as num?)?.toInt() ?? 0;
    sales
      ..clear()
      ..addAll([for (final s in (j['sales'] as List? ?? [])) Sale.fromJson(Map<String, dynamic>.from(s as Map))]);
    pendingConductorId = j['pendingConductorId'] as String?;
    selectedSeat = null;
    holdUntil = null;
  }

  // ------------------------------------------------------------- sample data (first start)
  void _seedUsers() {
    users['p-dilini'] = _newUser('p-dilini', Role.passenger, 'Dilini Perera', '+94 77 123 4567', demoPassword, email: 'dilini.perera@gmail.com');
    users['c-sunil'] = _newUser('c-sunil', Role.conductor, 'Sunil Fernando', '+94 71 456 7890', demoPassword, conductorId: 'CND-1042', licence: 'CL 204178');
  }

  void _seedTrip() {
    bookedInfo
      ..clear()
      ..addAll({
        4: const BookedSeatInfo('CB-20412', 'Kasun Jayawardena', 'Kahathuduwa', 'Galle', 'LKR 1,150 · PayHere'),
        7: const BookedSeatInfo('CB-20415', 'Ishara Fernando', 'Gelanigama', 'Galle', 'LKR 1,000 · PayHere'),
        11: const BookedSeatInfo('CB-20417', 'Nimal Silva', 'Dodangoda', 'Galle', 'LKR 750 · wallet'),
        18: const BookedSeatInfo('CB-20420', 'Tharushi Perera', 'Kahathuduwa', 'Welipenna', 'LKR 950 · PayHere'),
        20: const BookedSeatInfo('CB-20421', 'Ruwan Kumara', 'Gelanigama', 'Galle', 'LKR 1,000 · PayHere'),
        24: const BookedSeatInfo('CB-20423', 'Amaya de Silva', 'Kahathuduwa', 'Galle', 'LKR 1,150 · wallet'),
      });
    const free = {3, 8, 12, 13, 14, 16, 19, 23, 28, 32, 36, 41};
    for (var i = 1; i <= seatCount; i++) {
      seats[i] = free.contains(i) ? SeatState.free : (bookedInfo.containsKey(i) ? SeatState.booked : SeatState.occupied);
    }
    selectedSeat = null;
    holdUntil = null;
  }

  void _seed() {
    users.clear();
    _seedUsers();
    currentUserId = null;
    role = Role.passenger;
    arrivalAlerts = true;
    delayAlerts = true;
    _seedTrip();
    nextTicketNo = 20431;
    lastTicket = null;
    tickets
      ..clear()
      ..addAll([
        Ticket(id: 'CB-20388', from: 'Galle', to: 'Makumbura', dep: '17:30', arr: '18:55', date: DateTime(2026, 12, 13), seat: 9, route: 'EX 01', plate: 'NB-3307', amount: 1150, status: TicketStatus.booked),
        Ticket(id: 'CB-20112', from: 'Makumbura', to: 'Galle', dep: '07:00', arr: '08:30', date: DateTime(2026, 12, 4), seat: 21, route: 'EX 01', plate: 'ND-4521', amount: 1150, status: TicketStatus.completed),
        Ticket(id: 'CB-20188', from: 'Kahathuduwa', to: 'Matara', dep: '09:10', arr: '11:00', date: DateTime(2026, 11, 28), seat: 6, route: 'EX 02', plate: 'NC-7810', amount: 1250, status: TicketStatus.refunded),
        Ticket(id: 'CB-19950', from: 'Galle', to: 'Makumbura', dep: '16:45', arr: '18:10', date: DateTime(2026, 11, 23), seat: 30, route: 'EX 01', plate: 'NB-3307', amount: 1150, status: TicketStatus.completed),
      ]);
    notices
      ..clear()
      ..addAll([
        AppNotice('Your bus is 4 min away', 'ND-4521 reaches Kahathuduwa at 08:12.', 'now', NoticeType.bus, unread: true),
        AppNotice('Running 3 min late', 'EX 01 · ND-4521 now reaches Galle at 09:38.', '2 min', NoticeType.delay, unread: true),
        AppNotice('Refund on its way', 'LKR 1,250 for CB-20188 reaches your card in 3–5 working days.', 'Mon', NoticeType.refund, today: false),
      ]);
    sharingGps = true;
    departed = false;
    cashTotal = 38400;
    cardTotal = 13200;
    ticketsSold = 46;
    appScanned = 58;
    cashTickets = 34;
    sales
      ..clear()
      ..addAll(const [
        Sale('CB-20430', 23, 'Kahathuduwa', 'Galle', PayMethod.cash, '08:15', 1100),
        Sale('CB-20426', 31, 'Makumbura', 'Welipenna', PayMethod.card, '08:02', 900),
        Sale('CB-20419', 7, 'Makumbura', 'Galle', PayMethod.cash, '07:58', 1250),
        Sale('CB-20410', 40, 'Makumbura', 'Dodangoda', PayMethod.cash, '07:56', 700),
      ]);
    pendingConductorId = null;
    conductorDraft = {};
  }
}

/// Makes [AppState] available to every screen and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String lkr(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}LKR $b';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String monthShort(DateTime d) => _months[d.month - 1];
String dayShort(DateTime d) => _days[d.weekday - 1];

import 'package:flutter/material.dart';

import '../core/theme.dart';

enum Role { passenger, conductor }

/// Seat states. They must match the backend:
/// free = no ticket, booked = paid in the app but not on board yet,
/// occupied = on board (scanned or marked by the conductor),
/// selected = the passenger's current choice (client side only).
enum SeatState { free, booked, occupied, selected }

enum TicketStatus { valid, booked, completed, refunded }

enum PayMethod { card, wallet, cash }

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// An account stored on the phone. Passwords are kept only as a salted SHA-256 hash.
class UserAccount {
  final String id;
  final Role role;
  String name;
  String phone;
  String email;
  String conductorId;
  String licence;
  String passwordHash;
  String salt;
  bool approved;
  bool phoneVerified;

  UserAccount({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    this.email = '',
    this.conductorId = '',
    this.licence = '',
    required this.passwordHash,
    required this.salt,
    this.approved = true,
    this.phoneVerified = false,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'name': name,
        'phone': phone,
        'email': email,
        'conductorId': conductorId,
        'licence': licence,
        'passwordHash': passwordHash,
        'salt': salt,
        'approved': approved,
        'phoneVerified': phoneVerified,
      };

  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        id: j['id'] as String,
        role: _enum(Role.values, j['role'], Role.passenger),
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        conductorId: j['conductorId'] as String? ?? '',
        licence: j['licence'] as String? ?? '',
        passwordHash: j['passwordHash'] as String? ?? '',
        salt: j['salt'] as String? ?? '',
        approved: j['approved'] as bool? ?? true,
        phoneVerified: j['phoneVerified'] as bool? ?? false,
      );
}

class Stop {
  final String name;
  final String time;
  final String note;
  const Stop(this.name, this.time, [this.note = '']);
}

class Trip {
  final String dep;
  final String arr;
  final String duration;
  final String route;
  final String plate;
  final int price;
  final int seatsFree;
  final bool live;
  final String status;
  const Trip({
    required this.dep,
    required this.arr,
    required this.duration,
    required this.route,
    required this.plate,
    required this.price,
    required this.seatsFree,
    required this.live,
    required this.status,
  });
}

class NearBus {
  final String title;
  final String route;
  final String plate;
  final String atStop;
  final int eta;
  final int seatsFree;
  const NearBus(this.title, this.route, this.plate, this.atStop, this.eta, this.seatsFree);
}

class Ticket {
  final String id;
  final String from;
  final String to;
  final String dep;
  final String arr;
  final DateTime date;
  final int seat;
  final String route;
  final String plate;
  final int amount;
  final TicketStatus status;
  final String passenger;
  final String ownerId;
  const Ticket({
    required this.id,
    required this.from,
    required this.to,
    required this.dep,
    required this.arr,
    required this.date,
    required this.seat,
    required this.route,
    required this.plate,
    required this.amount,
    required this.status,
    this.passenger = 'Dilini Perera',
    this.ownerId = 'p-dilini',
  });

  Ticket copyWith({TicketStatus? status}) => Ticket(
      id: id, from: from, to: to, dep: dep, arr: arr, date: date, seat: seat, route: route, plate: plate, amount: amount, status: status ?? this.status, passenger: passenger, ownerId: ownerId);

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'dep': dep,
        'arr': arr,
        'date': date.toIso8601String(),
        'seat': seat,
        'route': route,
        'plate': plate,
        'amount': amount,
        'status': status.name,
        'passenger': passenger,
        'ownerId': ownerId,
      };

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as String,
        from: j['from'] as String,
        to: j['to'] as String,
        dep: j['dep'] as String,
        arr: j['arr'] as String,
        date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime(2026, 12, 10),
        seat: (j['seat'] as num).toInt(),
        route: j['route'] as String,
        plate: j['plate'] as String,
        amount: (j['amount'] as num).toInt(),
        status: _enum(TicketStatus.values, j['status'], TicketStatus.booked),
        passenger: j['passenger'] as String? ?? '',
        ownerId: j['ownerId'] as String? ?? '',
      );
}

class BookedSeatInfo {
  final String ticketId;
  final String passenger;
  final String boards;
  final String alights;
  final String paid;
  const BookedSeatInfo(this.ticketId, this.passenger, this.boards, this.alights, this.paid);

  Map<String, dynamic> toJson() => {'ticketId': ticketId, 'passenger': passenger, 'boards': boards, 'alights': alights, 'paid': paid};

  factory BookedSeatInfo.fromJson(Map<String, dynamic> j) =>
      BookedSeatInfo(j['ticketId'] as String, j['passenger'] as String, j['boards'] as String, j['alights'] as String, j['paid'] as String);
}

/// Notification kinds decide the icon and colour.
enum NoticeType { bus, delay, payment, expired, refund }

class AppNotice {
  final String title;
  final String body;
  final String time;
  final NoticeType type;
  final bool today;
  bool unread;
  AppNotice(this.title, this.body, this.time, this.type, {this.today = true, this.unread = false});

  IconData get icon => switch (type) {
        NoticeType.bus => Icons.directions_bus_outlined,
        NoticeType.delay => Icons.schedule,
        NoticeType.payment => Icons.check_circle_outline,
        NoticeType.expired => Icons.warning_amber_rounded,
        NoticeType.refund => Icons.sync,
      };

  Color get color => switch (type) {
        NoticeType.bus || NoticeType.refund => AppColors.primary,
        NoticeType.delay => AppColors.warningText,
        NoticeType.payment => AppColors.success,
        NoticeType.expired => AppColors.danger,
      };

  Color get soft => switch (type) {
        NoticeType.bus || NoticeType.refund => AppColors.primarySoft,
        NoticeType.delay => AppColors.warningSoft,
        NoticeType.payment => AppColors.successSoft,
        NoticeType.expired => AppColors.dangerSoft,
      };

  Map<String, dynamic> toJson() => {'title': title, 'body': body, 'time': time, 'type': type.name, 'today': today, 'unread': unread};

  factory AppNotice.fromJson(Map<String, dynamic> j) => AppNotice(
        j['title'] as String,
        j['body'] as String,
        j['time'] as String,
        _enum(NoticeType.values, j['type'], NoticeType.bus),
        today: j['today'] as bool? ?? true,
        unread: j['unread'] as bool? ?? false,
      );
}

class Sale {
  final String id;
  final int seat;
  final String from;
  final String to;
  final PayMethod method;
  final String time;
  final int amount;
  const Sale(this.id, this.seat, this.from, this.to, this.method, this.time, this.amount);

  Map<String, dynamic> toJson() => {'id': id, 'seat': seat, 'from': from, 'to': to, 'method': method.name, 'time': time, 'amount': amount};

  factory Sale.fromJson(Map<String, dynamic> j) => Sale(j['id'] as String, (j['seat'] as num).toInt(), j['from'] as String, j['to'] as String,
      _enum(PayMethod.values, j['method'], PayMethod.cash), j['time'] as String, (j['amount'] as num).toInt());
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:citybus_go/data/app_state.dart';
import 'package:citybus_go/data/models.dart';
import 'package:citybus_go/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('seat counts match the Figma sample (31 on board, 6 booked, 12 free)', () {
    final s = AppState();
    expect(s.onBoardCount, 31);
    expect(s.bookedCount, 6);
    expect(s.freeCount, 12);
  });

  test('sign in checks the stored password', () {
    final s = AppState();
    expect(s.signIn(Role.passenger, 'dilini.perera@gmail.com', 'wrong-password'), isNotNull);
    expect(s.signIn(Role.passenger, 'dilini.perera@gmail.com', AppState.demoPassword), isNull);
    expect(s.user?.name, 'Dilini Perera');
    expect(s.signIn(Role.conductor, 'CND-1042', AppState.demoPassword), isNull);
  });

  test('new passenger can register, verify and sign in again', () {
    final s = AppState();
    expect(s.registerPassenger(name: 'Nimali Silva', phone: '0771112233', email: 'nimali@example.com', password: 'secret123'), isNull);
    s.verifyPhone();
    expect(s.user?.name, 'Nimali Silva');
    s.signOut();
    expect(s.signIn(Role.passenger, '+94 77 111 2233', 'secret123'), isNull);
  });

  test('a paid seat becomes booked and the ticket belongs to the passenger', () {
    final s = AppState();
    s.signIn(Role.passenger, 'dilini.perera@gmail.com', AppState.demoPassword);
    s.selectSeat(14);
    expect(s.seatState(14), SeatState.selected);
    s.startHold();
    final t = s.confirmPayment(PayMethod.card);
    expect(t.seat, 14);
    expect(s.seats[14], SeatState.booked);
    expect(s.freeCount, 11);
    expect(s.nextTrip?.id, t.id);
  });

  test('data survives a restart', () async {
    final a = AppState();
    await a.init();
    a.signIn(Role.passenger, 'dilini.perera@gmail.com', AppState.demoPassword);
    a.selectSeat(3);
    a.confirmPayment(PayMethod.card);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final b = AppState();
    await b.init();
    expect(b.signedIn, isTrue);
    expect(b.seats[3], SeatState.booked);
  });

  test('taken seats cannot be selected', () {
    final s = AppState();
    s.selectSeat(1); // occupied
    expect(s.selectedSeat, isNull);
  });

  testWidgets('app starts on the sign-in screen', (tester) async {
    await tester.pumpWidget(CityBusApp(state: AppState()));
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Passenger'), findsOneWidget);
  });
}

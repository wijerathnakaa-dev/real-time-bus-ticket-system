import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/art.dart';
import '../../widgets/ui.dart';
import 'conductor_shell.dart';

/// Step indicator (Figma "Step Indicator"): 1 Your details · 2 Bus & route · 3 Approval.
class StepIndicator extends StatelessWidget {
  final int step;
  const StepIndicator(this.step, {super.key});

  @override
  Widget build(BuildContext context) {
    const labels = ['Your details', 'Bus & route', 'Approval'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 4, decoration: BoxDecoration(color: i < step ? AppColors.primary : AppColors.border, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 6),
              Text('${i + 1} ${labels[i]}',
                  style: T.caption.copyWith(color: i == step - 1 ? AppColors.primary : AppColors.textMuted, fontWeight: i == step - 1 ? FontWeight.w700 : FontWeight.w500, fontSize: 12.5)),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// C2 · Register as conductor, step 1 of 3.
class RegisterConductorScreen extends StatefulWidget {
  const RegisterConductorScreen({super.key});

  @override
  State<RegisterConductorScreen> createState() => _RegisterConductorScreenState();
}

class _RegisterConductorScreenState extends State<RegisterConductorScreen> {
  bool licenceAdded = false;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _licence = TextEditingController();
  final _pw = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _phone, _licence, _pw]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Register as conductor'),
          const StepIndicator(1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                AppInput('Full name', controller: _name, icon: Icons.person_outline, hint: 'e.g. Sunil Fernando'),
                const SizedBox(height: 12),
                AppInput('Mobile number', controller: _phone, icon: Icons.smartphone, keyboard: TextInputType.phone, hint: '+94 7X XXX XXXX'),
                const SizedBox(height: 12),
                AppInput('Conductor licence number', controller: _licence, icon: Icons.description_outlined, hint: 'e.g. CL 204178'),
                const SizedBox(height: 12),
                AppInput('Create a password', controller: _pw, icon: Icons.lock_outline, obscure: true, onChanged: (_) => setState(() {})),
                const SizedBox(height: 10),
                PasswordStrength(_pw.text),
                const SizedBox(height: 16),
                UploadTile(
                  done: licenceAdded,
                  title: licenceAdded ? 'Licence photos added' : 'Upload your conductor licence',
                  hint: licenceAdded ? 'licence_front.jpg · licence_back.jpg' : 'Both sides · JPG or PNG, up to 5 MB',
                  onTap: () => setState(() => licenceAdded = !licenceAdded),
                ),
              ],
            ),
          ),
          BottomBar(children: [
            AppButton('Next: bus & route', icon: Icons.arrow_forward, onPressed: () {
              final error = AppScope.read(context).saveConductorDetails(name: _name.text, phone: _phone.text, licence: _licence.text, password: _pw.text);
              if (error != null) {
                showToast(context, error);
                return;
              }
              if (!licenceAdded) {
                showToast(context, 'Add a photo of your licence first.');
                return;
              }
              push(context, const BusRouteScreen());
            }),
            LinkRow('Already registered?', 'Sign in', onTap: () => Navigator.of(context).pop()),
          ]),
        ]),
      ),
    );
  }
}

/// The Figma "Upload Tile".
class UploadTile extends StatelessWidget {
  final String title;
  final String hint;
  final bool done;
  final VoidCallback onTap;
  const UploadTile({super.key, required this.title, required this.hint, required this.onTap, this.done = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorder(done ? AppColors.success : const Color(0xFFC3CBD9)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
          width: double.infinity,
          child: Column(children: [
            IconTile(done ? Icons.check : Icons.file_upload_outlined, size: 52, radius: 14, bg: done ? AppColors.successSoft : AppColors.primarySoft, fg: done ? AppColors.success : AppColors.primary),
            const SizedBox(height: 12),
            Text(title, style: T.bodyStrong),
            const SizedBox(height: 4),
            Text(hint, style: T.caption),
          ]),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  final Color color;
  _DashedBorder(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 7), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder old) => old.color != color;
}

/// C3 · Bus & route, step 2 of 3.
class BusRouteScreen extends StatefulWidget {
  const BusRouteScreen({super.key});

  @override
  State<BusRouteScreen> createState() => _BusRouteScreenState();
}

class _BusRouteScreenState extends State<BusRouteScreen> {
  int route = 0;
  final _plate = TextEditingController(text: 'ND-4521');
  final _seats = TextEditingController(text: '49');
  final _type = TextEditingController(text: 'A/C luxury');

  @override
  void dispose() {
    for (final c in [_plate, _seats, _type]) {
      c.dispose();
    }
    super.dispose();
  }
  static const routes = [
    ['EX 01', 'Makumbura → Galle', '6 stops: Makumbura, Kahathuduwa, Gelanigama, Dodangoda, Welipenna, Galle'],
    ['EX 02', 'Makumbura → Matara', '7 stops: Makumbura, Kahathuduwa, Gelanigama, Dodangoda, Welipenna, Galle, Matara'],
    ['EX 03', 'Kadawatha → Galle', '7 stops: Kadawatha, Kaduwela, Kottawa, Kahathuduwa, Dodangoda, Welipenna, Galle'],
  ];

  Future<void> _pickRoute() async {
    final r = await showModalBottomSheet<int>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Text('Choose your route', style: T.h3),
          for (var i = 0; i < routes.length; i++)
            ListTile(
              leading: ChipTag(routes[i][0], tone: Tone.info, dot: false),
              title: Text(routes[i][1], style: T.bodyStrong),
              trailing: i == route ? const Icon(Icons.check, color: AppColors.primary) : null,
              onTap: () => Navigator.pop(c, i),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (r != null && mounted) setState(() => route = r);
  }

  @override
  Widget build(BuildContext context) {
    final r = routes[route];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Bus & route'),
          const StepIndicator(2),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                Container(
                  height: 160,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(20)),
                  child: Stack(children: [
                    const Center(child: CoachArt(width: 200)),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: GestureDetector(
                        onTap: () => showToast(context, 'Camera or gallery opens here'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.photo_camera_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text('Change photo', style: T.labelStrong.copyWith(color: AppColors.primary)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                AppInput('Number plate', controller: _plate, icon: Icons.credit_card),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: AppInput('Seats', controller: _seats, icon: Icons.event_seat_outlined, keyboard: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: AppInput('Bus type', controller: _type, icon: Icons.directions_bus_outlined)),
                ]),
                const SizedBox(height: 12),
                Text('Route', style: T.label),
                const SizedBox(height: 8),
                CardBox(
                  shadow: false,
                  border: true,
                  onTap: _pickRoute,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [ChipTag(r[0], tone: Tone.info, dot: false), const SizedBox(width: 10), Expanded(child: Text(r[1], style: T.bodyStrong))]),
                        const SizedBox(height: 8),
                        Text(r[2], style: T.caption.copyWith(fontSize: 13)),
                      ]),
                    ),
                    const Icon(Icons.expand_more, color: AppColors.textMuted),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(child: Text('You can change the route later. A change goes live after an admin approves it.', style: T.caption.copyWith(fontSize: 13))),
                ]),
              ],
            ),
          ),
          BottomBar(children: [
            AppButton('Submit for approval', icon: Icons.check, onPressed: () {
              if (_plate.text.trim().isEmpty) {
                showToast(context, 'Enter the number plate.');
                return;
              }
              AppScope.read(context).submitConductor(plate: _plate.text.trim(), seats: _seats.text.trim(), busType: _type.text.trim(), route: '${r[0]} ${r[1]}');
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WaitingApprovalScreen()), (route) => route.isFirst);
            }),
          ]),
        ]),
      ),
    );
  }
}

/// C4 · Waiting for approval, step 3 of 3.
class WaitingApprovalScreen extends StatelessWidget {
  const WaitingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final u = s.pendingConductor;
    final d = s.conductorDraft;
    Widget item(IconData icon, Color fg, Color bg, String title, String sub, String chip, Tone tone) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            IconTile(icon, size: 42, bg: bg, fg: fg),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: T.bodyStrong), Text(sub, style: T.caption)])),
            ChipTag(chip, tone: tone),
          ]),
        );
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Registration', back: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                Center(
                  child: SizedBox(
                    width: 160,
                    height: 150,
                    child: Stack(children: [
                      Container(width: 150, height: 150, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle)),
                      const Positioned(left: 15, top: 50, child: CoachArt(width: 120)),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                          child: const Icon(Icons.schedule, color: AppColors.navy),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Waiting for admin approval', textAlign: TextAlign.center, style: T.h1),
                const SizedBox(height: 8),
                Text('We\'re checking your licence and bus details. This usually takes less than a day, and we\'ll send you an SMS.',
                    textAlign: TextAlign.center, style: T.body.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 18),
                CardBox(
                  child: Column(children: [
                    item(Icons.check_circle_outline, AppColors.successText, AppColors.successSoft, 'Account created', u == null ? 'Sunil Fernando · CL 204178' : '${u.name} · ${u.conductorId}', 'Done', Tone.success),
                    item(Icons.directions_bus_outlined, AppColors.successText, AppColors.successSoft, 'Bus and route sent', d['plate'] == null ? 'ND-4521 · EX 01 Makumbura → Galle' : '${d['plate']} · ${d['route']}', 'Done', Tone.success),
                    item(Icons.schedule, AppColors.warningText, AppColors.warningSoft, 'Admin review', 'Sent 10 Dec, 09:20', 'In review', Tone.warning),
                    item(Icons.sensors, AppColors.textSecondary, AppColors.background, 'GPS test', 'Starts after approval', 'Next', Tone.neutral),
                  ]),
                ),
                if (u != null) ...[
                  const SizedBox(height: 12),
                  Text('Your conductor ID is ${u.conductorId}. Use it with your password to sign in after approval.',
                      textAlign: TextAlign.center, style: T.label.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: AppButton('Edit details', style: BtnStyle.outline, icon: Icons.edit_outlined, onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RegisterConductorScreen())))),
                  const SizedBox(width: 12),
                  Expanded(child: AppButton('Get help', style: BtnStyle.tonal, icon: Icons.info_outline, onPressed: () => showToast(context, 'Call the CityBus Go desk: 011 234 5678'))),
                ]),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () {
                      AppScope.read(context).approvePendingConductor();
                      goHome(context, const ConductorShell());
                    },
                    child: Text('Demo: pretend the admin approved', style: T.label.copyWith(color: AppColors.primary)),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const RoyalLudoApp());

const red = Color(0xFFE84B4B);
const green = Color(0xFF27AE75);
const yellow = Color(0xFFF2C94C);
const blue = Color(0xFF4285E8);
const navy = Color(0xFF171B35);
const gold = Color(0xFFFFD166);

class RoyalLudoApp extends StatelessWidget {
  const RoyalLudoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Royal Ludo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      scaffoldBackgroundColor: navy,
      useMaterial3: true,
    ),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF292F59), navy, Color(0xFF101326)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),
            Container(
              width: 112, height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [gold, Color(0xFFB87920)]),
                boxShadow: [BoxShadow(color: gold.withOpacity(.25), blurRadius: 28, spreadRadius: 3)],
              ),
              child: const Icon(Icons.emoji_events_rounded, color: navy, size: 62),
            ),
            const SizedBox(height: 22),
            const Text('ROYAL LUDO', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 2, color: gold)),
            const SizedBox(height: 8),
            const Text('PLAY • ROLL • WIN', style: TextStyle(color: Colors.white70, letterSpacing: 3, fontSize: 12)),
            const Spacer(),
            _MenuButton(title: 'Quick Play', subtitle: 'Play a local demo match', icon: Icons.bolt_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()))),
            const SizedBox(height: 14),
            const _MenuButton(title: 'Play with Friends', subtitle: 'Private room • Coming soon', icon: Icons.groups_rounded, enabled: false),
            const SizedBox(height: 14),
            const _MenuButton(title: 'Global Match', subtitle: 'Online matchmaking • Coming soon', icon: Icons.public_rounded, enabled: false),
            const Spacer(),
            const Text('Hindi + English  |  Android Prototype', style: TextStyle(color: Colors.white38, fontSize: 11)),
          ]),
        ),
      ),
    ),
  );
}

class _MenuButton extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final bool enabled;
  const _MenuButton({required this.title, required this.subtitle, required this.icon, this.onTap, this.enabled = true});

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : .55,
    child: Material(
      color: const Color(0xFF292F50),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(children: [
            Icon(icon, color: gold, size: 28),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ])),
            const Icon(Icons.chevron_right, color: Colors.white54),
          ]),
        ),
      ),
    ),
  );
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final random = Random();
  int dice = 1, turn = 0;
  bool rolled = false;
  final colors = [red, green, yellow, blue];
  final names = ['You', 'Player 2', 'Player 3', 'Player 4'];

  void rollDice() {
    if (rolled) return;
    setState(() { dice = random.nextInt(6) + 1; rolled = true; });
  }

  void nextTurn() {
    if (!rolled) return;
    setState(() { rolled = false; if (dice != 6) turn = (turn + 1) % 4; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: navy,
      title: const Text('ROYAL LUDO', style: TextStyle(color: gold, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
    ),
    body: SafeArea(child: Column(children: [
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(4, (i) =>
        _PlayerPill(name: names[i], color: colors[i], active: turn == i))),
      Expanded(child: Center(child: AspectRatio(
        aspectRatio: 1,
        child: Padding(padding: const EdgeInsets.all(10), child: CustomPaint(painter: LudoBoardPainter())),
      ))),
      Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF292F50), borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withOpacity(.35))),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${names[turn]} की बारी', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(rolled ? 'Move / चाल चलें' : 'Roll the dice / पासा फेंकें', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: rollDice,
            child: Container(
              width: 58, height: 58,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Center(child: Text('$dice', style: const TextStyle(color: navy, fontSize: 32, fontWeight: FontWeight.w900))),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: rolled ? nextTurn : null,
            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
            child: Text(rolled ? 'MOVE' : 'ROLL', style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
    ])),
  );
}

class _PlayerPill extends StatelessWidget {
  final String name; final Color color; final bool active;
  const _PlayerPill({required this.name, required this.color, required this.active});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(color: active ? color.withOpacity(.22) : Colors.white10, borderRadius: BorderRadius.circular(30), border: Border.all(color: active ? color : Colors.transparent, width: 1.5)),
    child: Row(children: [
      CircleAvatar(radius: 6, backgroundColor: color),
      const SizedBox(width: 6),
      Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
    ]),
  );
}

class LudoBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 15;
    final p = Paint()..style = PaintingStyle.fill;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), const Radius.circular(12), p..color = const Color(0xFFF7F3E8));
    void rect(int x, int y, int w, int h, Color c) {
      p.color = c;
      canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, w * cell, h * cell), p);
    }
    rect(0, 0, 6, 6, red); rect(9, 0, 6, 6, green);
    rect(0, 9, 6, 6, blue); rect(9, 9, 6, 6, yellow);
    rect(7, 0, 1, 6, green); rect(7, 9, 1, 6, blue);
    rect(0, 7, 6, 1, red); rect(9, 7, 6, 1, yellow);
    void home(int x, int y, Color c) {
      p.color = Colors.white;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * cell + cell * .7, y * cell + cell * .7, cell * 4.6, cell * 4.6), const Radius.circular(10)), p);
      for (int a = 0; a < 2; a++) {
        for (int b = 0; b < 2; b++) {
          final center = Offset((x + 1.8 + b * 2.1) * cell, (y + 1.8 + a * 2.1) * cell);
          p.color = c; canvas.drawCircle(center, cell * .55, p);
          p.color = Colors.white; canvas.drawCircle(center, cell * .25, p);
        }
      }
    }
    home(0, 0, red); home(9, 0, green); home(0, 9, blue); home(9, 9, yellow);
    p.color = const Color(0xFFB8B4AA); p.style = PaintingStyle.stroke; p.strokeWidth = .55;
    for (int i = 0; i <= 15; i++) {
      canvas.drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), p);
      canvas.drawLine(Offset(0, i * cell), Offset(size.width, i * cell), p);
    }
    p.style = PaintingStyle.fill;
    final c = Offset(7.5 * cell, 7.5 * cell);
    final paths = [
      (green, [c, Offset(6*cell,6*cell), Offset(9*cell,6*cell)]),
      (yellow, [c, Offset(9*cell,6*cell), Offset(9*cell,9*cell)]),
      (blue, [c, Offset(9*cell,9*cell), Offset(6*cell,9*cell)]),
      (red, [c, Offset(6*cell,9*cell), Offset(6*cell,6*cell)]),
    ];
    for (final item in paths) {
      final path = Path()..moveTo(item.$2[0].dx, item.$2[0].dy);
      path.lineTo(item.$2[1].dx, item.$2[1].dy);
      path.lineTo(item.$2[2].dx, item.$2[2].dy);
      path.close(); p.color = item.$1; canvas.drawPath(path, p);
    }
    p.color = Colors.white; canvas.drawCircle(c, cell * .17, p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

const gold = Color(0xFFFFC857);
const navy = Color(0xFF10102B);
const databaseUrl =
    'https://royal-ludo-daf37-default-rtdb.asia-southeast1.firebasedatabase.app/';

final db = FirebaseDatabase.instanceFor(
  app: Firebase.app(),
  databaseURL: databaseUrl,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RoyalLudoApp());
}

void msg(BuildContext context, String value) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
}

class RoyalLudoApp extends StatelessWidget {
  const RoyalLudoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Royal Ludo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: navy,
          colorScheme: ColorScheme.fromSeed(
            seedColor: gold,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: FirebaseAuth.instance.currentUser == null
            ? const LoginScreen()
            : const HomeScreen(),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  String verificationId = '';
  bool sent = false, busy = false;

  Future<void> sendOtp() async {
    final number = phone.text.trim();
    if (number.length != 10) {
      msg(context, '10 digit mobile number enter karein');
      return;
    }
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$number',
        verificationCompleted: (credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (!mounted) return;
          Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HomeScreen()));
        },
        verificationFailed: (e) {
          if (mounted) msg(context, e.message ?? 'OTP failed');
        },
        codeSent: (id, token) {
          verificationId = id;
          if (mounted) setState(() => sent = true);
        },
        codeAutoRetrievalTimeout: (id) => verificationId = id,
      );
    } catch (e) {
      if (mounted) msg(context, 'OTP error: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> verifyOtp() async {
    if (otp.text.trim().length != 6 || verificationId.isEmpty) {
      msg(context, 'Valid OTP enter karein');
      return;
    }
    setState(() => busy = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      if (mounted) msg(context, 'OTP error: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.sports_esports, color: gold, size: 78),
              const Text('ROYAL LUDO',
                  style: TextStyle(color: gold, fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number', prefixText: '+91 ',
                  border: OutlineInputBorder()),
              ),
              if (sent)
                TextField(
                  controller: otp,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Enter OTP', border: OutlineInputBorder()),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: busy ? null : (sent ? verifyOtp : sendOtp),
                  child: Text(busy ? 'Please wait...' :
                      (sent ? 'VERIFY OTP' : 'SEND OTP')),
                ),
              ),
            ]),
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget tile(BuildContext context, String label, String mode) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: gold, foregroundColor: navy),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => MatchScreen(mode: mode))),
            child: Text(label, style: const TextStyle(
              fontWeight: FontWeight.bold)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('ROYAL LUDO', style: TextStyle(color: gold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false);
                }
              },
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.sports_esports, size: 76, color: gold),
            const Text('WELCOME TO ROYAL LUDO',
                style: TextStyle(color: gold, fontSize: 22)),
            const SizedBox(height: 22),
            tile(context, '1 VS 1', 'duel'),
            tile(context, '2 VS 2', 'teams'),
            tile(context, '4 PLAYER', 'ffa'),
            tile(context, 'PLAY WITH FRIENDS', 'friends'),
          ]),
        ),
      );
}

int playerLimit(String mode) => mode == 'duel' ? 2 : 4;

class MatchScreen extends StatelessWidget {
  final String mode;
  const MatchScreen({super.key, required this.mode});

  Future<void> quickMatch(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    msg(context, 'Searching for a waiting room...');
    try {
      final snap = await db.ref('rooms').orderByChild('mode').equalTo(mode).get();
      if (snap.value is Map) {
        final rooms = Map<String, dynamic>.from(snap.value as Map);
        for (final entry in rooms.entries) {
          if (entry.value is! Map) continue;
          final ref = db.ref('rooms/${entry.key}');
          final result = await ref.runTransaction((raw) {
            if (raw is! Map) return Transaction.abort();
            final room = Map<String, dynamic>.from(raw);
            final playersRaw = room['players'];
            final players = playersRaw is Map
                ? Map<String, dynamic>.from(playersRaw) : <String, dynamic>{};
            if (room['status'] != 'waiting' ||
                players.length >= playerLimit(mode)) return Transaction.abort();
            if (!players.containsKey(user.uid)) {
              players[user.uid] = {
                'uid': user.uid,
                'phone': user.phoneNumber ?? 'Player',
                'joinedAt': ServerValue.timestamp,
              };
            }
            room['players'] = players;
            if (players.length >= playerLimit(mode)) room['status'] = 'ready';
            return Transaction.success(room);
          }, applyLocally: false);
          if (result.committed) {
            if (!context.mounted) return;
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => RoomScreen(code: entry.key.toString())));
            return;
          }
        }
      }
      await createRoom(context, mode);
    } catch (e) {
      if (context.mounted) msg(context, 'Quick match error: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(mode == 'duel' ? '1 VS 1' :
            mode == 'teams' ? '2 VS 2' : '4 PLAYER')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${playerLimit(mode)} real players required'),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => quickMatch(context),
                  child: const Text('QUICK MATCH'),
                ),
              ),
            ]),
          ),
        ),
      );
}

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final code = TextEditingController();
  String mode = 'duel';
  bool busy = false;

  Future<void> makeRoom() async {
    setState(() => busy = true);
    await createRoom(context, mode);
    if (mounted) setState(() => busy = false);
  }

  Future<void> join() async {
    final value = code.text.trim().toUpperCase();
    if (value.isEmpty) return;
    setState(() => busy = true);
    await joinRoom(context, value);
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('PLAY WITH FRIENDS')),
        body: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            DropdownButtonFormField<String>(
              value: mode,
              items: const [
                DropdownMenuItem(value: 'duel', child: Text('1 VS 1')),
                DropdownMenuItem(value: 'teams', child: Text('2 VS 2')),
                DropdownMenuItem(value: 'ffa', child: Text('4 Player')),
              ],
              onChanged: busy ? null : (v) => setState(() => mode = v ?? 'duel'),
            ),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: busy ? null : makeRoom,
              child: const Text('CREATE ROOM'))),
            const Divider(height: 36),
            TextField(controller: code,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Room Code', border: OutlineInputBorder())),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: busy ? null : join,
              child: const Text('JOIN ROOM'))),
          ]),
        ),
      );
}

Future<void> createRoom(BuildContext context, String mode) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  try {
    final ref = db.ref('rooms').push();
    final code = (ref.key ?? '').substring(0, 6).toUpperCase();
    await db.ref('rooms/$code').set({
      'code': code, 'mode': mode, 'host': user.uid,
      'status': 'waiting', 'createdAt': ServerValue.timestamp,
      'players': {
        user.uid: {
          'uid': user.uid, 'phone': user.phoneNumber ?? 'Player',
          'joinedAt': ServerValue.timestamp,
        }
      }
    });
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => RoomScreen(code: code)));
    }
  } catch (e) {
    if (context.mounted) msg(context, 'Create room error: $e');
  }
}

Future<void> joinRoom(BuildContext context, String code) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  try {
    final ref = db.ref('rooms/$code');
    final result = await ref.runTransaction((raw) {
      if (raw is! Map) return Transaction.abort();
      final room = Map<String, dynamic>.from(raw);
      final playersRaw = room['players'];
      final players = playersRaw is Map
          ? Map<String, dynamic>.from(playersRaw) : <String, dynamic>{};
      if (players.containsKey(user.uid)) return Transaction.success(room);
      if (players.length >= playerLimit(room['mode']?.toString() ?? 'duel') ||
          room['status'] == 'finished') return Transaction.abort();
      players[user.uid] = {
        'uid': user.uid, 'phone': user.phoneNumber ?? 'Player',
        'joinedAt': ServerValue.timestamp,
      };
      room['players'] = players;
      if (players.length >= playerLimit(room['mode']?.toString() ?? 'duel')) {
        room['status'] = 'ready';
      }
      return Transaction.success(room);
    }, applyLocally: false);
    if (!result.committed) {
      if (context.mounted) msg(context, 'Room full or code invalid');
      return;
    }
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => RoomScreen(code: code)));
    }
  } catch (e) {
    if (context.mounted) msg(context, 'Join error: $e');
  }
}

class RoomScreen extends StatelessWidget {
  final String code;
  const RoomScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('GAME ROOM')),
        body: StreamBuilder<DatabaseEvent>(
          stream: db.ref('rooms/$code').onValue,
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final raw = snapshot.data!.snapshot.value;
            if (raw is! Map) return const Center(child: Text('Invalid room'));
            final room = Map<String, dynamic>.from(raw);
            final playersRaw = room['players'];
            final players = playersRaw is Map
                ? Map<String, dynamic>.from(playersRaw) : <String, dynamic>{};
            final mode = room['mode']?.toString() ?? 'duel';
            final max = playerLimit(mode);
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Text('ROOM CODE: $code',
                    style: const TextStyle(color: gold, fontSize: 24)),
                Text('${players.length} / $max players'),
                Expanded(child: ListView(children: players.entries.map((e) =>
                  ListTile(
                    leading: const Icon(Icons.person, color: gold),
                    title: Text((e.value is Map
                      ? (e.value as Map)['phone']?.toString() : null) ?? 'Player'),
                    subtitle: Text('Player ${players.keys.toList().indexOf(e.key) + 1}'),
                  )).toList())),
                Text(room['status'] == 'ready'
                    ? 'Room is ready' : 'Waiting for players...',
                    style: const TextStyle(color: gold)),
                if (room['status'] == 'ready')
                  SizedBox(width: double.infinity, child: ElevatedButton(
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => GameScreen(code: code))),
                    child: const Text('START GAME'))),
              ]),
            );
          },
        ),
      );
}

const List<List<int>> ludoTrack = [
  [6,1],[6,2],[6,3],[6,4],[6,5],[5,6],[4,6],[3,6],[2,6],[1,6],
  [0,6],[0,7],[0,8],[1,8],[2,8],[3,8],[4,8],[5,8],[6,9],[6,10],
  [6,11],[6,12],[6,13],[6,14],[7,14],[8,14],[8,13],[8,12],[8,11],
  [8,10],[8,9],[9,8],[10,8],[11,8],[12,8],[13,8],[14,8],[14,7],
  [14,6],[13,6],[12,6],[11,6],[10,6],[9,6],[8,5],[8,4],[8,3],
  [8,2],[8,1],[8,0],[7,0],[6,0],
];

const List<Color> playerColors = [
  Colors.red, Colors.blue, Colors.yellow, Colors.green
];
const List<String> playerNames = ['RED', 'BLUE', 'YELLOW', 'GREEN'];
const List<List<int>> startOffsets = [[0,0],[13,13],[13,0],[0,13]];

class GameScreen extends StatefulWidget {
  final String code;
  const GameScreen({super.key, required this.code});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final random = Random();
  bool busy = false;
  DatabaseReference get roomRef => db.ref('rooms/${widget.code}');
  DatabaseReference get gameRef => roomRef.child('game');

  @override
  void initState() {
    super.initState();
    prepareGame();
  }

  Future<void> prepareGame() async {
    try {
      final roomSnap = await roomRef.get();
      if (roomSnap.value is! Map) return;
      final room = Map<String, dynamic>.from(roomSnap.value as Map);
      final p = room['players'];
      if (p is! Map) return;
      final ids = p.keys.map((e) => e.toString()).toList();
      ids.sort((a, b) {
        final pa = (p[a] is Map) ? (p[a] as Map)['joinedAt'] : 0;
        final pb = (p[b] is Map) ? (p[b] as Map)['joinedAt'] : 0;
        return ((pa is num ? pa : 0).compareTo(pb is num ? pb : 0));
      });
      final count = playerLimit(room['mode']?.toString() ?? 'duel');
      if (ids.length < count) return;
      await gameRef.runTransaction((raw) {
        if (raw != null) return Transaction.abort();
        final positions = <String, dynamic>{};
        for (final id in ids.take(count)) {
          positions[id] = [-1, -1, -1, -1];
        }
        return Transaction.success({
          'playerOrder': ids.take(count).toList(),
          'turn': ids.first,
          'dice': 0,
          'phase': 'roll',
          'winner': '',
          'positions': positions,
          'updatedAt': ServerValue.timestamp,
        });
      }, applyLocally: false);
    } catch (e) {
      if (mounted) msg(context, 'Game setup error: $e');
    }
  }

  List<String> orderOf(Map<String, dynamic> game) {
    final raw = game['playerOrder'];
    return raw is List ? raw.map((e) => e.toString()).toList() : [];
  }

  List<int> positionsOf(Map<String, dynamic> game, String uid) {
    final raw = game['positions'];
    if (raw is! Map || raw[uid] is! List) return [-1,-1,-1,-1];
    return (raw[uid] as List).map((e) => (e as num).toInt()).toList();
  }

  Future<void> roll(String uid) async {
    if (busy) return;
    setState(() => busy = true);
    final value = random.nextInt(6) + 1;
    try {
      await gameRef.runTransaction((raw) {
        if (raw is! Map) return Transaction.abort();
        final g = Map<String, dynamic>.from(raw);
        final order = orderOf(g);
        if (g['turn'] != uid || g['phase'] != 'roll' ||
            order.isEmpty || (g['winner']?.toString().isNotEmpty ?? false)) {
          return Transaction.abort();
        }
        final mine = positionsOf(g, uid);
        final possible = mine.any((v) => v == -1 ? value == 6 :
            (v + value <= 57));
        if (!possible) {
          g['turn'] = order[(order.indexOf(uid) + 1) % order.length];
          g['dice'] = 0;
          g['phase'] = 'roll';
        } else {
          g['dice'] = value;
          g['phase'] = 'move';
        }
        g['updatedAt'] = ServerValue.timestamp;
        return Transaction.success(g);
      }, applyLocally: false);
    } catch (e) {
      if (mounted) msg(context, 'Dice error: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> moveToken(String uid, int token) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await gameRef.runTransaction((raw) {
        if (raw is! Map) return Transaction.abort();
        final g = Map<String, dynamic>.from(raw);
        final order = orderOf(g);
        if (g['turn'] != uid || g['phase'] != 'move' || !order.contains(uid)) {
          return Transaction.abort();
        }
        final dice = (g['dice'] as num?)?.toInt() ?? 0;
        if (dice < 1 || dice > 6) return Transaction.abort();
        final rawPositions = g['positions'];
        if (rawPositions is! Map) return Transaction.abort();
        final all = Map<String, dynamic>.from(rawPositions);
        final mine = positionsOf(g, uid);
        if (token < 0 || token > 3) return Transaction.abort();
        final old = mine[token];
        if (old == -1 && dice != 6) return Transaction.abort();
        final next = old == -1 ? 0 : old + dice;
        if (next > 57) return Transaction.abort();
        mine[token] = next;
        all[uid] = mine;

        final myIndex = order.indexOf(uid);
        if (next < 52) {
          final landing = (myIndex * 13 + next * 1) % 52;
          const safe = [0, 8, 13, 21, 26, 34, 39, 47];
          if (!safe.contains(landing)) {
            for (var pi = 0; pi < order.length; pi++) {
              if (pi == myIndex) continue;
              final otherId = order[pi];
              final other = positionsOf(g, otherId);
              for (var i = 0; i < 4; i++) {
                if (other[i] >= 0 && other[i] < 52 &&
                    ((pi * 13 + other[i]) % 52) == landing) {
                  other[i] = -1;
                }
              }
              all[otherId] = other;
            }
          }
        }

        final won = mine.every((v) => v == 57);
        if (won) {
          g['winner'] = uid;
          g['phase'] = 'finished';
        } else if (dice == 6) {
          g['turn'] = uid;
          g['dice'] = 0;
          g['phase'] = 'roll';
        } else {
          g['turn'] = order[(myIndex + 1) % order.length];
          g['dice'] = 0;
          g['phase'] = 'roll';
        }
        g['positions'] = all;
        g['updatedAt'] = ServerValue.timestamp;
        return Transaction.success(g);
      }, applyLocally: false);
    } catch (e) {
      if (mounted) msg(context, 'Move error: $e');
    }
    if (mounted) setState(() => busy = false);
  }

  List<int> cellFor(int player, int progress) {
    if (progress < 0) {
      final base = startOffsets[player];
      return [base[0] + (player == 0 || player == 2 ? 1 : 0),
        base[1] + (player == 0 || player == 1 ? 1 : 0)];
    }
    if (progress < 52) {
      return ludoTrack[((player * 13 + progress) % 52)];
    }
    final lane = progress - 52;
    switch (player) {
      case 0: return [7, lane + 1];
      case 1: return [lane + 1, 7];
      case 2: return [13 - lane, 7];
      default: return [7, 13 - lane];
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: Text('ROYAL LUDO • ${widget.code}')),
      body: StreamBuilder<DatabaseEvent>(
        stream: gameRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Game error: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final raw = snapshot.data!.snapshot.value;
          if (raw is! Map) return const Center(child: Text('Invalid game data'));
          final game = Map<String, dynamic>.from(raw);
          final order = orderOf(game);
          if (order.length < 2) return const Center(child: Text('Waiting for players...'));
          final me = order.indexOf(uid);
          if (me < 0) return const Center(child: Text('You are not in this game room'));
          final turn = game['turn']?.toString() ?? '';
          final dice = (game['dice'] as num?)?.toInt() ?? 0;
          final phase = game['phase']?.toString() ?? 'roll';
          final winner = game['winner']?.toString() ?? '';
          final cells = <String, List<int>>{};
          for (var pi = 0; pi < order.length; pi++) {
            final pos = positionsOf(game, order[pi]);
            for (var ti = 0; ti < 4; ti++) {
              final c = cellFor(pi, pos[ti]);
              cells.putIfAbsent('${c[0]}-${c[1]}', () => []).add(pi);
            }
          }
          final myPos = positionsOf(game, uid);
          return SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  children: List.generate(order.length, (i) => Text(
                    '${playerNames[i]}${order[i] == uid ? ' (YOU)' : ''}',
                    style: TextStyle(color: playerColors[i],
                      fontWeight: FontWeight.bold))),
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(4),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 15),
                      itemCount: 225,
                      itemBuilder: (context, index) {
                        final r = index ~/ 15, c = index % 15;
                        Color bg = const Color(0xFFECE8DC);
                        if (r < 6 && c < 6) bg = Colors.red.shade700;
                        if (r < 6 && c > 8) bg = Colors.blue.shade700;
                        if (r > 8 && c < 6) bg = Colors.green.shade700;
                        if (r > 8 && c > 8) bg = Colors.yellow.shade700;
                        if (ludoTrack.any((p) => p[0] == r && p[1] == c)) {
                          bg = Colors.white;
                        }
                        if (r == 7 && c >= 1 && c <= 6) bg = Colors.red.shade200;
                        if (c == 7 && r >= 1 && r <= 6) bg = Colors.blue.shade200;
                        if (r == 7 && c >= 9 && c <= 14) bg = Colors.green.shade200;
                        if (c == 7 && r >= 9 && r <= 14) bg = Colors.yellow.shade200;
                        if (r == 7 && c == 7) bg = gold;
                        final playersHere = cells['$r-$c'] ?? [];
                        return Container(
                          margin: const EdgeInsets.all(.5),
                          decoration: BoxDecoration(
                            color: bg,
                            border: Border.all(color: Colors.black38, width: .35)),
                          child: playersHere.isEmpty ? null : Center(
                            child: Container(
                              width: 15, height: 15,
                              decoration: BoxDecoration(
                                color: playerColors[playersHere.first],
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black, width: 1)),
                              child: playersHere.length > 1
                                  ? Center(child: Text('${playersHere.length}',
                                      style: const TextStyle(fontSize: 8,
                                        color: Colors.white)))
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Text(winner.isNotEmpty
                  ? 'WINNER: ${winner == uid ? 'YOU' : playerNames[order.indexOf(winner)]}'
                  : (turn == uid ? 'YOUR TURN' : 'OPPONENT TURN'),
                  style: const TextStyle(color: gold, fontSize: 20,
                    fontWeight: FontWeight.bold)),
              Text(dice == 0 ? 'DICE: -' : 'DICE: $dice',
                  style: const TextStyle(fontSize: 20)),
              if (winner.isEmpty && turn == uid && phase == 'roll')
                ElevatedButton(
                  onPressed: busy ? null : () => roll(uid),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold, foregroundColor: navy),
                  child: const Text('ROLL DICE')),
              if (winner.isEmpty && turn == uid && phase == 'move')
                Wrap(
                  alignment: WrapAlignment.center,
                  children: List.generate(4, (i) {
                    final p = myPos[i];
                    final can = p == -1 ? dice == 6 : p + dice <= 57;
                    return Padding(
                      padding: const EdgeInsets.all(3),
                      child: ElevatedButton(
                        onPressed: busy || !can ? null : () => moveToken(uid, i),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold, foregroundColor: navy),
                        child: Text('GOTI ${i + 1}'),
                      ),
                    );
                  }),
                ),
              const SizedBox(height: 8),
            ]),
          );
        },
      ),
    );
  }
}

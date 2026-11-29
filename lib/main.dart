
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

const gold = Color(0xFFFFC857);
const navy = Color(0xFF10102B);

final db = FirebaseDatabase.instanceFor(
  app: Firebase.app(),
  databaseURL:
      'https://royal-ludo-daf37-default-rtdb.asia-southeast1.firebasedatabase.app/',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RoyalLudoApp());
}

class RoyalLudoApp extends StatelessWidget {
  const RoyalLudoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Royal Ludo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: navy,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: gold,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingScreen();
          }
          if (snapshot.data != null) return const HomeScreen();
          return const PhoneLoginScreen();
        },
      ),
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: gold)),
    );
  }
}

// ---------------- LOGIN ----------------

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String verificationId = '';
  bool otpSent = false;
  bool loading = false;

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.length != 10) {
      showMessage(context, '10 digit mobile number डालें');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
        },
        verificationFailed: (error) {
          if (mounted) {
            showMessage(context, error.message ?? 'OTP भेजने में समस्या');
          }
        },
        codeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            otpSent = true;
          });
          showMessage(context, 'OTP भेज दिया गया');
        },
        codeAutoRetrievalTimeout: (id) {
          verificationId = id;
        },
      );
    } catch (e) {
      if (mounted) showMessage(context, 'Error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6 ||
        verificationId.isEmpty) {
      showMessage(context, 'सही OTP डालें');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.text.trim(),
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      if (mounted) showMessage(context, 'OTP गलत है या Expire हो गया');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.sports_esports, size: 85, color: gold),
              const SizedBox(height: 15),
              const Text(
                'ROYAL LUDO',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: gold,
                ),
              ),
              const SizedBox(height: 35),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixText: '+91 ',
                  border: OutlineInputBorder(),
                ),
              ),
              if (otpSent)
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Enter OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading
                      ? null
                      : otpSent
                          ? verifyOtp
                          : sendOtp,
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : otpSent
                            ? 'VERIFY OTP'
                            : 'SEND OTP',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME ----------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ROYAL LUDO',
            style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const Icon(Icons.workspace_premium, size: 90, color: gold),
              const SizedBox(height: 15),
              const Text(
                'Welcome to Royal Ludo',
                style: TextStyle(fontSize: 23, color: gold),
              ),
              const SizedBox(height: 35),
              MenuButton(
                title: 'QUICK MATCH',
                icon: Icons.flash_on,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QuickMatchScreen(),
                  ),
                ),
              ),
              MenuButton(
                title: 'PLAY WITH FRIENDS',
                icon: Icons.people,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FriendsScreen(),
                  ),
                ),
              ),
              MenuButton(
                title: 'MY PROFILE',
                icon: Icons.person,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const MenuButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

// ---------------- GAME MODES ----------------

class GameMode {
  final String id;
  final String title;
  final int players;

  const GameMode(this.id, this.title, this.players);
}

const modes = [
  GameMode('duel', '1 vs 1', 2),
  GameMode('teams', '2 vs 2', 4),
  GameMode('ffa', '4 Player Free For All', 4),
];

String playerName(User user) {
  final phone = user.phoneNumber ?? 'Player';
  if (phone.length > 5) return 'Player ${phone.substring(phone.length - 4)}';
  return 'Royal Player';
}

String newRoomCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(
    6,
    (_) => chars[random.nextInt(chars.length)],
  ).join();
}

// ---------------- ROOM SERVICE ----------------

class RoomService {
  static DatabaseReference get rooms => db.ref('rooms');

  static Future<String> createRoom(GameMode mode) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('पहले Login करें');

    for (int attempt = 0; attempt < 5; attempt++) {
      final code = newRoomCode();
      final ref = rooms.child(code);
      final existing = await ref.get();

      if (existing.exists) continue;

      await ref.set({
        'code': code,
        'mode': mode.id,
        'modeName': mode.title,
        'maxPlayers': mode.players,
        'status': 'waiting',
        'hostUid': user.uid,
        'createdAt': ServerValue.timestamp,
        'players': {
          user.uid: {
            'uid': user.uid,
            'name': playerName(user),
            'joinedAt': ServerValue.timestamp,
          }
        }
      });

      return code;
    }

    throw Exception('Room Code नहीं बन पाया। दोबारा कोशिश करें।');
  }

  static Future<void> joinRoom(String code) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('पहले Login करें');

    final ref = rooms.child(code.toUpperCase());

    final result = await ref.runTransaction((data) {
      final raw = data.value;
      if (raw == null || raw is! Map) {
        return Transaction.abort();
      }

      final room = Map<String, dynamic>.from(raw);
      final rawPlayers = room['players'];

      final players = rawPlayers is Map
          ? Map<String, dynamic>.from(rawPlayers)
          : <String, dynamic>{};

      final uid = user.uid;

      if (players.containsKey(uid)) {
        return Transaction.success(data);
      }

      final maxPlayers = (room['maxPlayers'] as num?)?.toInt() ?? 0;

      if (room['status'] != 'waiting' ||
          players.length >= maxPlayers) {
        return Transaction.abort();
      }

      players[uid] = {
        'uid': uid,
        'name': playerName(user),
        'joinedAt': ServerValue.timestamp,
      };

      room['players'] = players;

      if (players.length >= maxPlayers) {
        room['status'] = 'full';
      }

      data.value = room;
      return Transaction.success(data);
    }, applyLocally: false);

    if (!result.committed) {
      throw Exception('Room नहीं मिला, या Room भर चुका है।');
    }
  }

  static Future<String> quickMatch(GameMode mode) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('पहले Login करें');

    final snapshot = await rooms
        .orderByChild('mode')
        .equalTo(mode.id)
        .get();

    for (final child in snapshot.children) {
      final value = child.value;
      if (value is! Map) continue;

      final room = Map<String, dynamic>.from(value);
      if (room['status'] != 'waiting') continue;

      final code = child.key;
      if (code == null) continue;

      try {
        await joinRoom(code);
        return code;
      } catch (_) {
        // Another player may have filled this room.
      }
    }

    return createRoom(mode);
  }
}

// ---------------- QUICK MATCH ----------------

class QuickMatchScreen extends StatefulWidget {
  const QuickMatchScreen({super.key});

  @override
  State<QuickMatchScreen> createState() => _QuickMatchScreenState();
}

class _QuickMatchScreenState extends State<QuickMatchScreen> {
  bool loading = false;

  Future<void> findMatch(GameMode mode) async {
    setState(() => loading = true);

    try {
      final code = await RoomService.quickMatch(mode);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Match')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'SELECT GAME MODE',
              style: TextStyle(color: gold, fontSize: 22),
            ),
            const SizedBox(height: 25),
            for (final mode in modes)
              MenuButton(
                title: mode.title,
                icon: Icons.sports_esports,
                onTap: loading ? () {} : () => findMatch(mode),
              ),
            if (loading)
              const CircularProgressIndicator(color: gold),
          ],
        ),
      ),
    );
  }
}

// ---------------- FRIEND ROOM ----------------

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final codeController = TextEditingController();
  GameMode selectedMode = modes[0];
  bool loading = false;

  Future<void> create() async {
    setState(() => loading = true);

    try {
      final code = await RoomService.createRoom(selectedMode);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> join() async {
    final code = codeController.text.trim().toUpperCase();

    if (code.length != 6) {
      showMessage(context, '6 अक्षर का Room Code डालें');
      return;
    }

    setState(() => loading = true);

    try {
      await RoomService.joinRoom(code);
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code),
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Play With Friends')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'CREATE ROOM',
              style: TextStyle(color: gold, fontSize: 22),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<GameMode>(
              value: selectedMode,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Game Mode',
              ),
              items: modes.map((mode) {
                return DropdownMenuItem(
                  value: mode,
                  child: Text(mode.title),
                );
              }).toList(),
              onChanged: loading
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedMode = value);
                      }
                    },
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: loading ? null : create,
              child: const Text('CREATE ROOM'),
            ),
            const SizedBox(height: 40),
            const Text(
              'JOIN ROOM',
              style: TextStyle(color: gold, fontSize: 22),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Enter 6 Digit Room Code',
                border: OutlineInputBorder(),
              ),
            ),
            ElevatedButton(
              onPressed: loading ? null : join,
              child: const Text('JOIN ROOM'),
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(15),
                child: Center(
                  child: CircularProgressIndicator(color: gold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------- LIVE ROOM ----------------

class RoomScreen extends StatelessWidget {
  final String code;

  const RoomScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    final ref = db.ref('rooms/$code');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Lobby'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: ref.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Room load नहीं हो पाया'));
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final value = snapshot.data!.snapshot.value;
          if (value == null || value is! Map) {
            return const Center(child: Text('Room बंद हो चुका है'));
          }

          final room = Map<String, dynamic>.from(value);
          final rawPlayers = room['players'];
          final players = rawPlayers is Map
              ? Map<String, dynamic>.from(rawPlayers)
              : <String, dynamic>{};

          final maxPlayers =
              (room['maxPlayers'] as num?)?.toInt() ?? 2;

          final currentUser = FirebaseAuth.instance.currentUser;
          final isHost = room['hostUid'] == currentUser?.uid;
          final isFull = players.length >= maxPlayers;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.sports_esports, size: 65, color: gold),
                const SizedBox(height: 12),
                Text(
                  'ROOM CODE: $code',
                  style: const TextStyle(
                    fontSize: 24,
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    showMessage(context, 'Room Code copie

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

class RoyalLudoApp extends StatelessWidget {
  const RoyalLudoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  String verificationId = '';
  bool otpSent = false;
  bool loading = false;

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();
    if (phone.length != 10) {
      showMessage(context, '10 digit mobile number enter karein');
      return;
    }

    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        verificationCompleted: (credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        },
        verificationFailed: (error) {
          if (mounted) {
            showMessage(context, error.message ?? 'OTP failed');
          }
        },
        codeSent: (id, token) {
          verificationId = id;
          if (mounted) {
            setState(() => otpSent = true);
            showMessage(context, 'OTP sent');
          }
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
    final otp = otpController.text.trim();
    if (otp.length != 6 || verificationId.isEmpty) {
      showMessage(context, 'Valid 6 digit OTP enter karein');
      return;
    }

    setState(() => loading = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (mounted) showMessage(context, 'OTP error: $e');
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
              const Icon(Icons.sports_esports, color: gold, size: 85),
              const SizedBox(height: 15),
              const Text(
                'ROYAL LUDO',
                style: TextStyle(
                  color: gold,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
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
              if (otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Enter OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: loading ? null : (otpSent ? verifyOtp : sendOtp),
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : (otpSent ? 'VERIFY OTP' : 'SEND OTP'),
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget menuButton(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: navy,
          ),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ROYAL LUDO', style: TextStyle(color: gold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sports_esports, size: 85, color: gold),
            const SizedBox(height: 18),
            const Text(
              'WELCOME TO ROYAL LUDO',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            menuButton(context, '1 VS 1', Icons.person, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MatchScreen(mode: 'duel'),
                ),
              );
            }),
            menuButton(context, '2 VS 2', Icons.groups, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MatchScreen(mode: 'teams'),
                ),
              );
            }),
            menuButton(context, '4 PLAYER', Icons.people, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MatchScreen(mode: 'ffa'),
                ),
              );
            }),
            menuButton(context, 'PLAY WITH FRIENDS', Icons.people_alt, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FriendsScreen()),
              );
            }),
            menuButton(context, 'MY PROFILE', Icons.account_circle, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class MatchScreen extends StatelessWidget {
  final String mode;
  const MatchScreen({super.key, required this.mode});

  String get modeName {
    if (mode == 'duel') return '1 VS 1';
    if (mode == 'teams') return '2 VS 2';
    return '4 PLAYER';
  }

  int get playerCount => mode == 'duel' ? 2 : 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(modeName)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sports_esports, color: gold, size: 80),
              const SizedBox(height: 18),
              Text(
                modeName,
                style: const TextStyle(
                  color: gold,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text('$playerCount real players required'),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: () => findQuickMatch(context, mode),
                  icon: const Icon(Icons.search),
                  label: const Text('QUICK MATCH'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Online players only. No computer players.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final codeController = TextEditingController();
  String selectedMode = 'duel';
  bool loading = false;

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> makeRoom() async {
    setState(() => loading = true);
    await createRoom(context, selectedMode);
    if (mounted) setState(() => loading = false);
  }

  Future<void> enterRoom() async {
    final code = codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      showMessage(context, 'Room code enter karein');
      return;
    }
    setState(() => loading = true);
    await joinRoomByCode(context, code);
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PLAY WITH FRIENDS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(Icons.people_alt, size: 75, color: gold),
            const SizedBox(height: 18),
            const Text(
              'CREATE PRIVATE ROOM',
              style: TextStyle(
                color: gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: selectedMode,
              decoration: const InputDecoration(
                labelText: 'Select Game Mode',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'duel', child: Text('1 VS 1')),
                DropdownMenuItem(value: 'teams', child: Text('2 VS 2')),
                DropdownMenuItem(value: 'ffa', child: Text('4 Player')),
              ],
              onChanged: loading
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedMode = value);
                      }
                    },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: loading ? null : makeRoom,
                child: Text(loading ? 'Please wait...' : 'CREATE ROOM'),
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 18),
            const Text(
              'JOIN ROOM',
              style: TextStyle(
                color: gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Enter Room Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: loading ? null : enterRoom,
                child: Text(loading ? 'Please wait...' : 'JOIN ROOM'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> createRoom(BuildContext context, String mode) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  try {
    final random = Random();
    String code;
    DatabaseReference roomRef;
    do {
      code = List.generate(6, (_) => random.nextInt(10).toString()).join();
      roomRef = db.ref('rooms/$code');
    } while ((await roomRef.get()).exists);

    await roomRef.set({
      'code': code,
      'mode': mode,
      'host': user.uid,
      'status': 'waiting',
      'createdAt': ServerValue.timestamp,
      'players': {
        user.uid: {
          'uid': user.uid,
          'phone': user.phoneNumber ?? 'Player',
          'joinedAt': ServerValue.timestamp,
        },
      },
    });

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomScreen(code: code)),
    );
  } catch (e) {
    if (context.mounted) showMessage(context, 'Room create error: $e');
  }
}

Future<void> joinRoomByCode(BuildContext context, String code) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  try {
    final roomRef = db.ref('rooms/$code');
    final result = await roomRef.runTransaction((Object? raw) {
      if (raw is! Map) return Transaction.abort();

      final room = Map<String, dynamic>.from(raw);
      final playersRaw = room['players'];
      final players = playersRaw is Map
          ? Map<String, dynamic>.from(playersRaw)
          : <String, dynamic>{};
      final mode = room['mode']?.toString() ?? 'duel';
      final maxPlayers = mode == 'duel' ? 2 : 4;

      if (players.containsKey(user.uid)) {
        return Transaction.success(room);
      }
      if (players.length >= maxPlayers || room['status'] == 'finished') {
        return Transaction.abort();
      }

      players[user.uid] = {
        'uid': user.uid,
        'phone': user.phoneNumber ?? 'Player',
        'joinedAt': ServerValue.timestamp,
      };
      room['players'] = players;
      if (players.length >= maxPlayers) room['status'] = 'ready';
      return Transaction.success(room);
    }, applyLocally: false);

    if (!result.committed) {
      if (context.mounted) {
        showMessage(context, 'Room full or room code invalid');
      }
      return;
    }

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomScreen(code: code)),
    );
  } catch (e) {
    if (context.mounted) showMessage(context, 'Join error: $e');
  }
}

Future<void> findQuickMatch(BuildContext context, String mode) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  showMessage(context, 'Searching online players...');
  try {
    final snapshot = await db
        .ref('rooms')
        .orderByChild('mode')
        .equalTo(mode)
        .get();

    if (snapshot.value is Map) {
      final rooms = Map<String, dynamic>.from(snapshot.value as Map);
      final maxPlayers = mode == 'duel' ? 2 : 4;

      for (final entry in rooms.entries) {
        if (entry.value is! Map) continue;
        final room = Map<String, dynamic>.from(entry.value as Map);
        if (room['status'] != 'waiting') continue;

        final playersRaw = room['players'];
        final players = playersRaw is Map
            ? Map<String, dynamic>.from(playersRaw)
            : <String, dynamic>{};

        if (players.length >= maxPlayers) continue;
        if (players.containsKey(user.uid)) {
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RoomScreen(code: entry.key),
            ),
          );
          return;
        }

        final joined = await db.ref('rooms/${entry.key}').runTransaction(
          (Object? raw) {
            if (raw is! Map) return Transaction.abort();
            final current = Map<String, dynamic>.from(raw);
            final rawPlayers = current['players'];
            final currentPlayers = rawPlayers is Map
                ? Map<String, dynamic>.from(rawPlayers)
                : <String, dynamic>{};
            if (current['status'] != 'waiting' ||
                currentPlayers.length >= maxPlayers) {
              return Transaction.abort();
            }
            currentPlayers[user.uid] = {
              'uid': user.uid,
              'phone': user.phoneNumber ?? 'Player',
              'joinedAt': ServerValue.timestamp,
            };
            current['players'] = currentPlayers;
            if (currentPlayers.length >= maxPlayers) {
              current['status'] = 'ready';
            }
            return Transaction.success(current);
          },
          applyLocally: false,
        );

        if (joined.committed && context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RoomScreen(code: entry.key),
            ),
          );
          return;
        }
      }
    }

    // No waiting room found: create a room and wait for other human players.
    await createRoom(context, mode);
  } catch (e) {
    if (context.mounted) showMessage(context, 'Quick match error: $e');
  }
}

class RoomScreen extends StatelessWidget {
  final String code;
  const RoomScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GAME ROOM')),
      body: StreamBuilder<DatabaseEvent>(
        stream: db.ref('rooms/$code').onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Room load error'));
          }
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final raw = snapshot.data!.snapshot.value;
          if (raw is! Map) {
            return const Center(child: Text('Room data is invalid'));
          }

          final room = Map<String, dynamic>.from(raw);
          final playersRaw = room['players'];
          final players = playersRaw is Map
              ? Map<String, dynamic>.from(playersRaw)
              : <String, dynamic>{};
          final mode = room['mode']?.toString() ?? 'duel';
          final maxPlayers = mode == 'duel' ? 2 : 4;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.sports_esports, size: 65, color: gold),
                const SizedBox(height: 12),
                Text(
                  'ROOM CODE: $code',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${players.length} / $maxPlayers players'),
                const SizedBox(height: 15),
                Expanded(
                  child: ListView(
                    children: players.entries.map((entry) {
                      final playerRaw = entry.value;
                      final player = playerRaw is Map
                          ? Map<String, dynamic>.from(playerRaw)
                          : <String, dynamic>{};
                      final isHost = room['host'] == entry.key;

                      return Card(
                        color: const Color(0xFF202044),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: gold,
                            child: Icon(Icons.person, color: navy),
                          ),
                          title: Text(
                            player['phone']?.toString() ?? 'Player',
                          ),
                          subtitle: Text(isHost ? 'Room Host' : 'Player'),
                          trailing: isHost
                              ? const Icon(Icons.star, color: gold)
                              : const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  room['status'] == 'ready'
                      ? 'Players joined. Room is ready.'
                      : 'Waiting for other players...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: gold, fontSize: 17),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Share the room code with your friends.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('MY PROFILE')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 55,
                backgroundColor: gold,
                child: Icon(Icons.person, size: 65, color: navy),
              ),
              const SizedBox(height: 20),
              const Text(
                'ROYAL LUDO PLAYER',
                style: TextStyle(
                  color: gold,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: const Color(0xFF202044),
                child: ListTile(
                  leading: const Icon(Icons.phone, color: gold),
                  title: const Text('Mobile Number'),
                  subtitle: Text(user?.phoneNumber ?? 'Not available'),
                ),
              ),
              const SizedBox(height: 12),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(Icons.emoji_events, color: gold),
                  title: Text('Total Wins'),
                  subtitle: Text('0'),
                ),
              ),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(Icons.sports_esports, color: gold),
                  title: Text('Total Matches'),
                  subtitle: Text('0'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

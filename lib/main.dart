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
      debugShowCheckedModeBanner: false,
      title: 'Royal Ludo',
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
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            );
          }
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
      showMessage(context, 'Error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6) {
      showMessage(context, '6 digit OTP enter karein');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.text.trim(),
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      }
    } catch (e) {
      showMessage(context, 'Wrong OTP: $e');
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
              const Icon(
                Icons.sports_esports,
                color: gold,
                size: 85,
              ),
              const SizedBox(height: 15),
              const Text(
                'ROYAL LUDO',
                style: TextStyle(
                  color: gold,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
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
              if (otpSent) ...[
                const SizedBox(height: 15),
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    padding: const EdgeInsets.all(16),
                  ),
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget menuButton(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: navy,
          ),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ROYAL LUDO',
          style: TextStyle(color: gold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.sports_esports,
              size: 90,
              color: gold,
            ),
            const SizedBox(height: 20),
            const Text(
              'WELCOME TO ROYAL LUDO',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gold,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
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
            menuButton(
              context,
              'PLAY WITH FRIENDS',
              Icons.people_alt,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FriendsScreen(),
                  ),
                );
              },
            ),
            menuButton(
              context,
              'MY PROFILE',
              Icons.account_circle,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class MatchScreen extends StatelessWidget {
  final String mode;

  const MatchScreen({
    super.key,
    required this.mode,
  });

  String get modeName {
    if (mode == 'duel') return '1 VS 1';
    if (mode == 'teams') return '2 VS 2';
    return '4 PLAYER';
  }

  int get playerCount => mode == 'duel' ? 2 : 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(modeName),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.sports_esports,
                color: gold,
                size: 85,
              ),
              const SizedBox(height: 20),
              Text(
                modeName,
                style: const TextStyle(
                  color: gold,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$playerCount real players required',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: () {
                    findQuickMatch(context, mode);
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('QUICK MATCH'),
                ),
              ),
              const SizedBox(height: 15),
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
    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> enterRoom() async {
    final code = codeController.text.trim().toUpperCase();

    if (code.isEmpty) {
      showMessage(context, 'Room code enter karein');
      return;
    }

    setState(() => loading = true);
    await joinRoomByCode(context, code);
    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PLAY WITH FRIENDS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.people_alt,
              size: 75,
              color: gold,
            ),
            const SizedBox(height: 20),
            const Text(
              'CREATE PRIVATE ROOM',
              style: TextStyle(
                color: gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: selectedMode,
              decoration: const InputDecoration(
                labelText: 'Select Game Mode',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'duel',
                  child: Text('1 VS 1'),
                ),
                DropdownMenuItem(
                  value: 'teams',
                  child: Text('2 VS 2'),
                ),
                DropdownMenuItem(
                  value: 'ffa',
                  child: Text('4 Player'),
                ),
              ],
              onChanged: loading
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedMode = value);
                      }
                    },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: loading ? null : makeRoom,
                child: Text(
                  loading ? 'Please wait...' : 'CREATE ROOM',
                ),
              ),
            ),
            const SizedBox(height: 35),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'JOIN ROOM',
              style: TextStyle(
                color: gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Enter Room Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: loading ? null : enterRoom,
                child: Text(
                  loading ? 'Please wait...' : 'JOIN ROOM',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> createRoom(
  BuildContext context,
  String mode,
) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  try {
    final random = Random();
    String code = '';

    for (int i = 0; i < 6; i++) {
      code += random.nextInt(10).toString();
    }

    final roomRef = db.ref('rooms/$code');

    final roomData = {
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
    };

    await roomRef.set(roomData);

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      showMessage(context, 'Room create error: $e');
    }
  }
}

Future<void> joinRoomByCode(
  BuildContext context,
  String code,
) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  try {
    final roomRef = db.ref('rooms/$code');

    final result = await roomRef.runTransaction((Object? raw) {
      if (raw == null || raw is! Map) {
        return Transaction.abort();
      }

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

      if (players.length >= maxPlayers) {
        return Transaction.abort();
      }

      if (room['status'] == 'finished') {
        return Transaction.abort();
      }

      players[user.uid] = {
        'uid': user.uid,
        'phone': user.phoneNumber ?? 'Player',
        'joinedAt': ServerValue.timestamp,
      };

      room['players'] = players;

      if (players.length >= maxPlayers) {
        room['status'] = 'ready';
      }

      return Transaction.success(room);
    }, applyLocally: false);

    if (!result.committed) {
      if (context.mounted) {
        showMessage(context, 'Room full or room code invalid');
      }
      return;
    }

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      showMessage(context, 'Join error: $e');
    }
  }
}

Future<void> findQuickMatch(
  BuildContext context,
  String mode,
) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    showMessage(context, 'Please login first');
    return;
  }

  try {
    showMessage(context, 'Searching online players...');

    final snapshot = await db
        .ref('rooms')
        .orderByChild('mode')
        .equalTo(mode)
        .get();

    if (snapshot.exists && snapshot.value is Map) {
      final rooms = Map<String, dynamic>.from(
        snapshot.value as Map,
      );

      for (final entry in rooms.entries) {
        final room = Map<String, dynamic>.from(
          entry.value as Map,
        );

        final playersRaw = room['players'];
        final players = pl
                ),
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
                            child: Icon(
                              Icons.person,
                              color: navy,
                            ),
                          ),
                          title: Text(
                            player['phone']?.toString() ?? 'Player',
                          ),
                          subtitle: Text(
                            isHost ? 'Room Host' : 'Player',
                          ),
                          trailing: isHost
                              ? const Icon(
                                  Icons.star,
                                  color: gold,
                                )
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
                  style: const TextStyle(
                    color: gold,
                    fontSize: 17,
                  ),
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
      appBar: AppBar(
        title: const Text('MY PROFILE'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 55,
                backgroundColor: gold,
                child: Icon(
                  Icons.person,
                  size: 65,
                  color: navy,
                ),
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
                  leading: const Icon(
                    Icons.phone,
                    color: gold,
                  ),
                  title: const Text('Mobile Number'),
                  subtitle: Text(
                    user?.phoneNumber ?? 'Not available',
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(
                    Icons.emoji_events,
                    color: gold,
                  ),
                  title: Text('Total Wins'),
                  subtitle: Text('0'),
                ),
              ),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(
                    Icons.sports_esports,
                    color: gold,
                  ),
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
Icons.person,
                              color: navy,
                            ),
                          ),
                          title: Text(
                            player['phone']?.toString() ?? 'Player',
                          ),
                          subtitle: Text(
                            isHost ? 'Room Host' : 'Player',
                          ),
                          trailing: isHost
                              ? const Icon(
                                  Icons.star,
                                  color: gold,
                                )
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
                  style: const TextStyle(
                    color: gold,
                    fontSize: 17,
                  ),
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
      appBar: AppBar(
        title: const Text('MY PROFILE'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 55,
                backgroundColor: gold,
                child: Icon(
                  Icons.person,
                  size: 65,
                  color: navy,
                ),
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
                  leading: const Icon(
                    Icons.phone,
                    color: gold,
                  ),
                  title: const Text('Mobile Number'),
                  subtitle: Text(
                    user?.phoneNumber ?? 'Not available',
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(
                    Icons.emoji_events,
                    color: gold,
                  ),
                  title: Text('Total Wins'),
                  subtitle: Text('0'),
                ),
              ),
              const Card(
                color: Color(0xFF202044),
                child: ListTile(
                  leading: Icon(
                    Icons.sports_esports,
                    color: gold,
                  ),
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

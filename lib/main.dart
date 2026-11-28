
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RoyalLudoApp());
}

const gold = Color(0xFFFFC857);
const navy = Color(0xFF10102B);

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
        colorSchemeSeed: Colors.amber,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const HomeScreen();
          }

          return const PhoneLoginScreen();
        },
      ),
    );
  }
}

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String? verificationId;
  bool otpSent = false;
  bool loading = false;

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      showMessage('10 digit mobile number enter karein.');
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
          if (!mounted) return;
          setState(() => loading = false);
          showMessage(error.message ?? 'OTP send nahi ho paya.');
        },

        codeSent: (id, resendToken) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            otpSent = true;
            loading = false;
          });
          showMessage('OTP bhej diya gaya hai.');
        },

        codeAutoRetrievalTimeout: (id) {
          verificationId = id;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('Error: $e');
    }
  }

  Future<void> verifyOtp() async {
    final code = otpController.text.trim();

    if (code.length != 6 || verificationId == null) {
      showMessage('6 digit OTP enter karein.');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: code,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage(e.message ?? 'OTP verify nahi hua.');
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage('Error: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [navy, Color(0xFF33205D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    size: 90,
                    color: gold,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'ROYAL LUDO',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: gold,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'LOGIN TO CONTINUE',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 45),

                  if (!otpSent) ...[
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: const InputDecoration(
                        prefixText: '+91  ',
                        labelText: 'Mobile Number',
                        hintText: 'Enter 10 digit number',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: loading ? null : sendOtp,
                        child: loading
                            ? const CircularProgressIndicator()
                            : const Text('SEND OTP'),
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Enter the OTP sent to your mobile number',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: '6 Digit OTP',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: loading ? null : verifyOtp,
                        child: loading
                            ? const CircularProgressIndicator()
                            : const Text('VERIFY OTP'),
                      ),
                    ),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () {
                              setState(() {
                                otpSent = false;
                                otpController.clear();
                              });
                            },
                      child: const Text('Change Mobile Number'),
                    ),
                  ],
                  const SizedBox(height: 25),
                  const Text(
                    'Secure Mobile Login',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void open(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [navy, Color(0xFF33205D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium, size: 95, color: gold),
              const SizedBox(height: 12),
              const Text(
                'ROYAL LUDO',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: gold,
                  letterSpacing: 3,
                ),
              ),
              const Text(
                'PLAY • COMPETE • ENJOY',
                style: TextStyle(color: Colors.white70, letterSpacing: 2),
              ),
              const SizedBox(height: 55),
              MenuButton(
                title: 'QUICK MATCH',
                icon: Icons.flash_on,
                color: Colors.deepOrange,
                onTap: () => open(context, const QuickMatchScreen()),
              ),
              const SizedBox(height: 18),
              MenuButton(
                title: 'PLAY WITH FRIENDS',
                icon: Icons.people,
                color: Colors.green,
                onTap: () => open(context, const FriendsScreen()),
              ),
              const SizedBox(height: 18),
              MenuButton(
                title: 'MY PROFILE',
                icon: Icons.person,
                color: Colors.blue,
                onTap: () => open(context, const ProfileScreen()),
              ),
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('LOG OUT'),
              ),
              const Spacer(),
              const Text(
                'ROYAL LUDO • INDIA',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 20),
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
  final Color color;
  final VoidCallback onTap;

  const MenuButton({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 290,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class QuickMatchScreen extends StatelessWidget {
  const QuickMatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Match')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.public, size: 75, color: gold),
              const SizedBox(height: 20),
              const Text(
                'Find Online Players',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Online matchmaking server will be connected here.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Online server connection is not ready yet.'),
                    ),
                  );
                },
                child: const Text('SEARCH PLAYERS'),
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
  final TextEditingController roomController = TextEditingController();
  String? createdRoom;

  void createRoom() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final code = List.generate(
      6,
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    setState(() => createdRoom = code);
  }

  void joinRoom() {
    final code = roomController.text.trim().toUpperCase();

    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 6-character room code.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Room server is not connected yet.')),
    );
  }

  @override
  void dispose() {
    roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Play With Friends')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 35),
            const Icon(Icons.groups, size: 85, color: gold),
            const SizedBox(height: 15),
            const Text(
              'Play With Your Friends',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 35),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: createRoom,
                icon: const Icon(Icons.add),
                label: const Text('CREATE ROOM'),
              ),
            ),
            if (createdRoom != null) ...[
              const SizedBox(height: 20),
              const Text('YOUR ROOM CODE'),
              const SizedBox(height: 8),
              SelectableText(
                createdRoom!,
                style: const TextStyle(
                  fontSize: 32,
                  color: gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 5,
                ),
              ),
              const Text(
                'This is a demo code. Online room creation needs a connected server.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            ],
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'JOIN A ROOM',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: roomController,
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'Enter 6-character code',
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: joinRoom,
                child: const Text('JOIN ROOM'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircleAvatar(
              radius: 48,
              backgroundColor: gold,
              child: Icon(Icons.person, size: 55, color: navy),
            ),
            SizedBox(height: 18),
            Text(
              'Royal Player',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Online profile will be connected soon.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

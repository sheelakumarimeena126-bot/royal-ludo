
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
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
        scaffoldBackgroundColor: const Color(0xFF10102B),
        colorSchemeSeed: Colors.amber,
      ),
      home: const HomeScreen(),
    );
  }
}

const gold = Color(0xFFFFC857);
const navy = Color(0xFF10102B);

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
            colors: [Color(0xFF10102B), Color(0xFF33205D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium,
                  size: 95, color: gold),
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
                style: TextStyle(
                    color: Colors.white70, letterSpacing: 2),
              ),
              const SizedBox(height: 55),
              MenuButton(
                title: 'QUICK MATCH',
                icon: Icons.flash_on,
                color: Colors.deepOrange,
                onTap: () => open(
                    context, const QuickMatchScreen()),
              ),
              const SizedBox(height: 18),
              MenuButton(
                title: 'PLAY WITH FRIENDS',
                icon: Icons.people,
                color: Colors.green,
                onTap: () => open(
                    context, const FriendsScreen()),
              ),
              const SizedBox(height: 18),
              MenuButton(
                title: 'MY PROFILE',
                icon: Icons.person,
                color: Colors.blue,
                onTap: () => open(
                    context, const ProfileScreen()),
              ),
              const Spacer(),
              const Text('ROYAL LUDO • INDIA',
                  style: TextStyle(color: Colors.white54)),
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
        label: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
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
                style: TextStyle(
                    fontSize: 25, fontWeight: FontWeight.bold),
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
                      content: Text(
                        'Online server connection is not ready yet.',
                      ),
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
  final TextEditingController roomController =
      TextEditingController();

  String? createdRoom;

  void createRoom() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final code = List.generate(
      6,
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    setState(() {
      createdRoom = code;
    });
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
      const SnackBar(
        content: Text(
          'Room server is not connected yet.',
        ),
      ),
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
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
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
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Room code shown above.'),
                    ),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Share room code'),
              ),
              const Text(
                'This is a demo code. Online room creation '
                'needs a connected server.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            ],
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'JOIN A ROOM',
              style: TextStyle(
                  fontSize: 19, fontWeight: FontWeight.bold),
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
              style: TextStyle(
                  fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Online profile will be connected soon.',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

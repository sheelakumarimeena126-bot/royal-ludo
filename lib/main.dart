
import 'package:flutter/material.dart';

void main() {
  runApp(const RoyalLudo());
}

class RoyalLudo extends StatelessWidget {
  const RoyalLudo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Royal Ludo',
      theme: ThemeData.dark(),
      home: const LudoHome(),
    );
  }
}

class LudoHome extends StatefulWidget {
  const LudoHome({super.key});

  @override
  State<LudoHome> createState() => _LudoHomeState();
}

class _LudoHomeState extends State<LudoHome> {
  int dice = 1;
  int turn = 0;

  final List<String> players = [
    'RED',
    'GREEN',
    'YELLOW',
    'BLUE'
  ];

  void rollDice() {
    setState(() {
      dice = DateTime.now().millisecond % 6 + 1;
      turn = (turn + 1) % 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101018),
      appBar: AppBar(
        backgroundColor: const Color(0xFF17131E),
        title: const Text(
          'ROYAL LUDO',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                'WELCOME TO ROYAL LUDO',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFFFD700),
                    width: 4,
                  ),
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 225,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 15,
                    ),
                    itemBuilder: (context, index) {
                      int row = index ~/ 15;
                      int col = index % 15;

                      Color color = Colors.white;

                      if (row < 6 && col < 6) {
                        color = Colors.red;
                      } else if (row < 6 && col > 8) {
                        color = Colors.green;
                      } else if (row > 8 && col < 6) {
                        color = Colors.blue;
                      } else if (row > 8 && col > 8) {
                        color = Colors.yellow;
                      } else if (row == 7 || col == 7) {
                        color = const Color(0xFFE5E5E5);
                      }

                      return Container(
                        margin: const EdgeInsets.all(0.5),
                        decoration: BoxDecoration(
                          color: color,
                          border: Border.all(
                            color: Colors.black12,
                            width: 0.4,
                          ),
                        ),
                        child: (row == 7 && col == 7)
                            ? const Icon(
                                Icons.star,
                                color: Colors.deepPurple,
                                size: 16,
                              )
                            : null,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'CURRENT TURN: ${players[turn]}',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '$dice',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: rollDice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 45,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'ROLL DICE',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'ROYAL LUDO',
                style: TextStyle(
                  color: Colors.white54,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

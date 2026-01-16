// import 'dart:async';
// import 'dart:math';
// import 'package:flutter/material.dart';

// class StarCatchGameScreen extends StatefulWidget {
//   const StarCatchGameScreen({super.key});

//   @override
//   State<StarCatchGameScreen> createState() => _StarCatchGameScreenState();
// }

// class _StarCatchGameScreenState extends State<StarCatchGameScreen> {
//   final Random _random = Random();

//   // Game config
//   static const int gameDuration = 30; // seconds
//   static const int winScore = 10;

//   // Game state
//   int _score = 0;
//   int _timeLeft = gameDuration;
//   bool _gameOver = false;
//   bool _won = false;

//   // Star position
//   double _top = 60;
//   double _left = 80;

//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     _startGame();
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   // ---------------- GAME LOGIC ----------------

//   void _startGame() {
//     _timer?.cancel();

//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_timeLeft <= 0) {
//         _endGame(false);
//       } else {
//         setState(() {
//           _timeLeft--;
//         });
//       }
//     });
//   }

//   void _onStarTap() {
//     if (_gameOver) return;

//     setState(() {
//       _score++;

//       // Random star position
//       _top = 20 + _random.nextDouble() * 200;
//       _left = 20 + _random.nextDouble() * 220;
//     });

//     if (_score >= winScore) {
//       _endGame(true);
//     }
//   }

//   void _endGame(bool won) {
//     _timer?.cancel();

//     setState(() {
//       _gameOver = true;
//       _won = won;
//     });
//   }

//   void _restartGame() {
//     setState(() {
//       _score = 0;
//       _timeLeft = gameDuration;
//       _gameOver = false;
//       _won = false;
//       _top = 60;
//       _left = 80;
//     });

//     _startGame();
//   }

//   // ---------------- UI ----------------

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('⭐ Catch the Star!'),
//         backgroundColor: Colors.orange,
//         foregroundColor: Colors.white,
//         centerTitle: true,
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.yellow, Colors.orangeAccent],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Stack(
//           children: [
//             // Score & Timer
//             Positioned(
//               top: 20,
//               left: 20,
//               right: 20,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _infoChip('⭐ Score: $_score'),
//                   _infoChip('⏱ $_timeLeft s'),
//                 ],
//               ),
//             ),

//             // Star
//             if (!_gameOver)
//               AnimatedPositioned(
//                 duration: const Duration(milliseconds: 300),
//                 top: _top,
//                 left: _left,
//                 child: GestureDetector(
//                   onTap: _onStarTap,
//                   child: const Icon(
//                     Icons.star,
//                     size: 60,
//                     color: Colors.amber,
//                   ),
//                 ),
//               ),

//             // Game Over Overlay
//             if (_gameOver)
//               Center(
//                 child: Container(
//                   padding: const EdgeInsets.all(24),
//                   margin: const EdgeInsets.symmetric(horizontal: 30),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(25),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.2),
//                         blurRadius: 10,
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         _won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
//                         size: 80,
//                         color: _won ? Colors.green : Colors.red,
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         _won ? 'YOU WIN! 🎉' : 'TRY AGAIN 😢',
//                         style: const TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Text(
//                         'Score: $_score / $winScore',
//                         style: const TextStyle(fontSize: 18),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: _restartGame,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.orange,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 40,
//                             vertical: 14,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                         ),
//                         child: const Text(
//                           'Play Again',
//                           style: TextStyle(fontSize: 18),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoChip(String text) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.85),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class StarCatchGameScreen extends StatefulWidget {
  const StarCatchGameScreen({super.key});

  @override
  State<StarCatchGameScreen> createState() => _StarCatchGameScreenState();
}

class _StarCatchGameScreenState extends State<StarCatchGameScreen> {
  final Random _random = Random();

  // ---------------- Game Config ----------------
  static const int gameDuration = 30; // seconds
  static const int winScore = 10;
  static const int starMoveIntervalMs = 1000; // star moves every 1 second

  // ---------------- Game State ----------------
  int _score = 0;
  int _timeLeft = gameDuration;
  bool _gameOver = false;
  bool _won = false;

  // Star position
  double _top = 60;
  double _left = 80;

  // Timers
  Timer? _timer;
  Timer? _starMoveTimer;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _starMoveTimer?.cancel();
    super.dispose();
  }

  // ---------------- GAME LOGIC ----------------

  void _startGame() {
    _timer?.cancel();
    _starMoveTimer?.cancel();

    // Countdown timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft <= 0) {
        _endGame(false);
      } else {
        setState(() {
          _timeLeft--;
        });
      }
    });

    // Star auto-move timer
    _starMoveTimer = Timer.periodic(
      const Duration(milliseconds: starMoveIntervalMs),
      (timer) {
        if (_gameOver) return;
        setState(() {
          _top = 20 + _random.nextDouble() * 200;
          _left = 20 + _random.nextDouble() * 220;
        });
      },
    );
  }

  void _onStarTap() {
    if (_gameOver) return;

    setState(() {
      _score++;

      // Random star position immediately on tap
      _top = 20 + _random.nextDouble() * 200;
      _left = 20 + _random.nextDouble() * 220;
    });

    if (_score >= winScore) {
      _endGame(true);
    }
  }

  void _endGame(bool won) {
    _timer?.cancel();
    _starMoveTimer?.cancel();

    setState(() {
      _gameOver = true;
      _won = won;
    });
  }

  void _restartGame() {
    setState(() {
      _score = 0;
      _timeLeft = gameDuration;
      _gameOver = false;
      _won = false;
      _top = 60;
      _left = 80;
    });

    _startGame();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⭐ Catch the Star!'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.yellow, Colors.orangeAccent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Score & Timer
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoChip('⭐ Score: $_score'),
                  _infoChip('⏱ $_timeLeft s'),
                ],
              ),
            ),

            // Star
            if (!_gameOver)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                top: _top,
                left: _left,
                child: GestureDetector(
                  onTap: _onStarTap,
                  child: const Icon(
                    Icons.star,
                    size: 60,
                    color: Colors.amber,
                  ),
                ),
              ),

            // Game Over Overlay
            if (_gameOver)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.symmetric(horizontal: 30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                        size: 80,
                        color: _won ? Colors.green : Colors.red,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _won ? 'YOU WIN! 🎉' : 'TRY AGAIN 😢',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Score: $_score / $winScore',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _restartGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Play Again',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

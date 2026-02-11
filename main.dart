import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const HangmanApp());
}

class HangmanApp extends StatelessWidget {
  const HangmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hangman',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  GameScreenState createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> {
  // Lis mo ak deskripsyon yo
  final List<Map<String, String>> wordList = [
    {'word': 'BONJOU', 'hint': 'Se yon mo ki itilize pou di bonjou'},
    {'word': 'REJWE', 'hint': 'Vle di kontan'},
    {'word': 'ZANMI', 'hint': 'Moun ou renmen anpil'},
    {'word': 'AYITI', 'hint': 'Peyi Karayib la'},
    {'word': 'KREYOL', 'hint': 'Lang pale Ayiti'},
    {'word': 'RESPE', 'hint': 'Montre konsiderasyon'},
    {'word': 'MESI', 'hint': 'Mo pou di mèsi'},
    {'word': 'KAY', 'hint': 'Kote moun abite'},
    {'word': 'MANMAN', 'hint': 'Fanm ki fè ou'},
    {'word': 'PAPA', 'hint': 'Gason ki fè ou'},
  ];

  // Klavye QWERTY
  final List<List<String>> qwertyLayout = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
  ];

  String currentWord = '';
  String hint = '';
  List<String> displayWord = [];
  int chances = 5;
  List<String> guessedLetters = [];
  bool gameOver = false;
  bool gameWon = false;
  final Random random = Random();
  List<String> usedWords = [];
  int gamesWon = 0;
  int totalGames = 0;

  @override
  void initState() {
    super.initState();
    startNewGame();
  }

  void startNewGame() {
    setState(() {
      // Filtre mo ki poko itilize
      List<Map<String, String>> availableWords = wordList
          .where((wordData) => !usedWords.contains(wordData['word']))
          .toList();

      // Si tout mo yo deja itilize, reset lis la
      if (availableWords.isEmpty) {
        usedWords.clear();
        availableWords = List.from(wordList);
      }

      // Chwazi yon mo o aza
      final wordData = availableWords[random.nextInt(availableWords.length)];
      currentWord = wordData['word']!;
      hint = wordData['hint']!;
      usedWords.add(currentWord);

      displayWord = List.filled(currentWord.length, '*');
      chances = 5;
      guessedLetters.clear();
      gameOver = false;
      gameWon = false;
      totalGames++;
    });
  }

  void guessLetter(String letter) {
    if (gameOver || guessedLetters.contains(letter)) return;

    setState(() {
      guessedLetters.add(letter);

      if (currentWord.contains(letter)) {
        // Lèt la kòrèk
        for (int i = 0; i < currentWord.length; i++) {
          if (currentWord[i] == letter) {
            displayWord[i] = letter;
          }
        }

        // Tcheke si jwè a genyen
        if (!displayWord.contains('*')) {
          gameWon = true;
          gameOver = true;
          gamesWon++;
        }
      } else {
        // Lèt la pa kòrèk
        chances--;

        if (chances == 0) {
          gameOver = true;
        }
      }
    });
  }

  void revealHint() {
    if (gameOver) return;

    // Jwenn yon lèt nan mo a ki poko devine
    List<String> availableLetters = [];
    for (int i = 0; i < currentWord.length; i++) {
      final letter = currentWord[i];
      if (!guessedLetters.contains(letter)) {
        availableLetters.add(letter);
      }
    }

    if (availableLetters.isNotEmpty) {
      // Chwazi yon lèt o aza pou revele
      final randomLetter = availableLetters[random.nextInt(availableLetters.length)];
      guessLetter(randomLetter);
    }
  }

  Widget buildKeyboardButton(String letter) {
    bool isGuessed = guessedLetters.contains(letter);
    bool isInWord = currentWord.contains(letter);

    return Container(
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: gameOver || isGuessed ? null : () => guessLetter(letter),
        style: ElevatedButton.styleFrom(
          backgroundColor: isGuessed
              ? (isInWord ? Colors.green : Colors.red)
              : Colors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(36, 48),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          letter,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: gameWon ? Colors.green.shade50 : Colors.red.shade50,
        title: Row(
          children: [
            Icon(
              gameWon ? Icons.celebration : Icons.sentiment_very_dissatisfied,
              color: gameWon ? Colors.green : Colors.red,
              size: 32,
            ),
            const SizedBox(width: 10),
            Text(
              gameWon ? 'GENYEN!' : 'PEDI!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: gameWon ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              gameWon
                  ? 'Bravo! Ou te jwenn mo a!'
                  : 'Ou pa t kapab jwenn mo a.',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              'Mo a te: $currentWord',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Jwèt genyen: $gamesWon / $totalGames',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // Bouton pou kontinye jwe
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              startNewGame();
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Kontinye Jwe'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
          // Bouton pou fèmen
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Fèmen'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Afiche dialog la lè jwèt la fini
    if (gameOver) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showResultDialog();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hangman'),
        centerTitle: true,
        actions: [
          // Menü anlè ak 3 bouton
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            onSelected: (value) {
              if (value == 'replay') {
                startNewGame();
              } else if (value == 'hint') {
                revealHint();
              } else if (value == 'quit') {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Kite'),
                    content: const Text('Èske w vle kite jwèt la?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Non'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Wi'),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'replay',
                  child: Row(
                    children: [
                      const Icon(Icons.refresh, color: Colors.green),
                      const SizedBox(width: 10),
                      const Text('Rejwe'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'hint',
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb, color: Colors.orange),
                      const SizedBox(width: 10),
                      const Text('Ed'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'quit',
                  child: Row(
                    children: [
                      const Icon(Icons.exit_to_app, color: Colors.red),
                      const SizedBox(width: 10),
                      const Text('Kite'),
                    ],
                  ),
                ),
              ];
            },
          ),
          // Chans ki rete
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.red),
                const SizedBox(width: 5),
                Text(
                  '$chances',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Deskripsyon mo a
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                hint,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.blue[900],
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 30),

            // Mo kache a
            Text(
              displayWord.join('   '),
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 10,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 20),

            // Statistik
            if (totalGames > 0)
              Text(
                'Genyen: $gamesWon / $totalGames',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

            const SizedBox(height: 30),

            // Klavye QWERTY
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: qwertyLayout.map((row) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: row.map((letter) {
                        return buildKeyboardButton(letter);
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
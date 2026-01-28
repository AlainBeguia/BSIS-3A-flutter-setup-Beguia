import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quiz Bee',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const QuizHomePage(),
    );
  }
}

class Question {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const Question({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class QuizHomePage extends StatefulWidget {
  const QuizHomePage({super.key});

  @override
  State<QuizHomePage> createState() => _QuizHomePageState();
}

class _QuizHomePageState extends State<QuizHomePage> {
  int currentQuestionIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool hasAnswered = false;
  bool quizStarted = false;
  bool quizCompleted = false;

  static const int maxTime = 30;
  int timeLeft = maxTime;
  Timer? timer;

  final List<Question> questions = const [
    Question(
      question:
          'Which mobile app feature would help Sweet Treats Bakeshop handle customer orders better?',
      options: [
        'Online ordering and pickup scheduling',
        'Mobile wallpaper changer',
        'Built-in calculator game',
        'Wallpaper download section'
      ],
      correctIndex: 0,
      explanation:
          'A Online ordering and pickup scheduling helps the bakeshop process orders faster and reduces customer waiting time..',
    ),
    Question(
      question:
          'What app feature would best help a small laundry shop manage daily operations?',
      options: [
        'Customer order tracking system',
        'Photo editing filters',
        'Offline video player',
        'Alarm clock feature'
      ],
      correctIndex: 0,
      explanation:
          'A customer order tracking system helps the laundry shop monitor orders and manage daily operations efficiently.',
    ),
    Question(
      question: 'Which mobile app feature would be most useful for a local water refilling station?',
      options: [
        'Delivery request and status tracking',
        'Voice recording feature',
        'Online quiz games',
        'Theme customization'
      ],
      correctIndex: 0,
      explanation:
          'Delivery request and status tracking allows customers to request water delivery and helps the business manage deliveries properly.',
    ),
    Question(
      question:
          'What feature would help a local pharmacy serve customers more efficiently?',
      options: [
        'Medicine availability checker',
        'Mobile flashlight tool',
        'Drawing pad feature',
        'Calendar wallpapers'
      ],
      correctIndex: 0,
      explanation:
          'A medicine availability checker helps customers quickly know if medicines are in stock, improving service efficiency.',
    ),
    Question(
      question:
          'Which app feature would help a small restaurant reduce long queues?',
      options: [
        'Digital queue and table reservation system',
        'Background music player',
        'Camera beauty filter',
        'Offline puzzle games'
      ],
      correctIndex: 0,
      explanation:
          'A digital queue and table reservation system helps reduce long queues and improves customer flow.',
    ),
  ];

  void startTimer() {
    timer?.cancel();
    timeLeft = maxTime;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) {
          timeLeft = 0;
          hasAnswered = true;
          SystemSound.play(SystemSoundType.alert);
          t.cancel();
        }
      });
    });
  }

  void startQuiz() {
    setState(() {
      quizStarted = true;
      quizCompleted = false;
      currentQuestionIndex = 0;
      score = 0;
      selectedAnswer = null;
      hasAnswered = false;
    });
    startTimer();
  }

  void selectAnswer(int index) {
    if (hasAnswered) return;

    setState(() {
      selectedAnswer = index;
      hasAnswered = true;
      timer?.cancel();

      if (index == questions[currentQuestionIndex].correctIndex) {
        score++;
        SystemSound.play(SystemSoundType.click);
      } else {
        SystemSound.play(SystemSoundType.alert);
      }
    });
  }

  void nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        hasAnswered = false;
      });
      startTimer();
    } else {
      setState(() {
        quizCompleted = true;
        timer?.cancel();
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!quizStarted) return _buildWelcome();
    if (quizCompleted) return _buildResult();
    return _buildQuiz();
  }

  // ================= WELCOME =================
  Widget _buildWelcome() {
    return Scaffold(
      body: _gradientBackground(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz, size: 90, color: Colors.amber),
              const SizedBox(height: 20),
              const Text(
                'QUIZ BEE',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 250, 250, 250),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Test Your App Feature Knowledge',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 40),
              _primaryButton('START QUIZ', startQuiz),
            ],
          ),
        ),
      ),
    );
  }

  // ================= QUIZ =================
  Widget _buildQuiz() {
    final q = questions[currentQuestionIndex];

    return Scaffold(
      body: _gradientBackground(
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTopBar(),
                const SizedBox(height: 20),
                _buildQuestionCard(q),
                const SizedBox(height: 20),
                _buildOptions(q),
                if (hasAnswered) ...[
                  const SizedBox(height: 16),
                  _buildExplanation(q),
                  const SizedBox(height: 16),
                  _primaryButton(
                    currentQuestionIndex < questions.length - 1
                        ? 'NEXT QUESTION'
                        : 'VIEW RESULTS',
                    nextQuestion,
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Question ${currentQuestionIndex + 1}/${questions.length}',
          style: const TextStyle(color: Colors.white70),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                value: timeLeft / maxTime,
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.amber),
              ),
            ),
            Text(
              '$timeLeft',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildQuestionCard(Question q) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          q.question,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(Question q) {
    return Column(
      children: List.generate(q.options.length, (i) {
        final isCorrect = i == q.correctIndex;
        final isSelected = i == selectedAnswer;

        Color color = Colors.white;
        if (hasAnswered) {
          if (isCorrect) color = Colors.green.shade300;
          else if (isSelected) color = Colors.red.shade300;
        }

        return Card(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color.fromARGB(255, 134, 78, 82),
              child: Text(
                String.fromCharCode(65 + i),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              q.options[i],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: hasAnswered ? null : () => selectAnswer(i),
          ),
        );
      }),
    );
  }

  Widget _buildExplanation(Question q) {
    return Card(
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          q.explanation,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // ================= RESULT =================
  Widget _buildResult() {
    return Scaffold(
      body: _gradientBackground(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Your Score',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$score / ${questions.length}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),
              _primaryButton('PLAY AGAIN', () {
                setState(() {
                  quizStarted = false;
                });
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _gradientBackground(Widget child) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.fromARGB(255, 28, 26, 26), Color.fromARGB(255, 44, 83, 149)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child,
    );
  }

  Widget _primaryButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.amber,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }
}
import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

//COLOUR CONSTANTS
const Color primaryColor = Color(0xFF147CD3);
const Color backgroundColor = Color(0xFF2196F3);
const Color textColor = Colors.white;

//TEXT STYLE CONSTANTS
const TextStyle bodyTextStyle = TextStyle(
  color: textColor,
  fontSize: 20
);
const TextStyle headlineTextStyle = TextStyle(
  color: textColor,
  fontWeight: FontWeight.w800,
  fontSize: 96
);

//BUTTON TEMPLATE
final ButtonStyle _elevatedButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: primaryColor,
  foregroundColor: textColor,
  elevation: 4,
  minimumSize: const Size(400, 50),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(4),
  )
);

//APP BAR
PreferredSizeWidget _buildAppBar({
  required String title,
  required IconData icon,
  VoidCallback? onIconPressed
  }) {
    return AppBar(
      leading: onIconPressed == null
        ? IconButton(
          icon: Icon(icon), 
          onPressed: (){}
          )
        : IconButton(
            icon: Icon(icon),
            onPressed: onIconPressed,
          ),
      title: Text(title),
    );
  }

void main() {
  runApp(const MyApp());
}

//MAIN APP
class MyApp extends StatefulWidget {
  const MyApp({super.key});
  
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  int? _finalGeneratedNumber;

  //MAP AND UPDATING/RESETTING FUNCTIONS
  final Map<int, int> _numberCounts = {
    for (var i = 1; i <= 9; i++) i: 0
  };

  void _updateNumberCounts(int number) {
    setState(() {
      _finalGeneratedNumber = number;
      _numberCounts[number] = (_numberCounts[number] ?? 0) + 1;
    });
  }

  void _resetCounts() {
    setState(() {
      _finalGeneratedNumber = null;
      for (int i = 1; i <= 9; i++) {
        _numberCounts[i] = 0;
      }
    });
  }

  Map<int, int> get numberCounts => _numberCounts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Number Generator',
      theme: ThemeData(
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: textColor,
          elevation: 6
        ),

        textTheme: const TextTheme(
          bodyLarge: bodyTextStyle,
          headlineLarge: headlineTextStyle,
        ),

        colorScheme: 
          ColorScheme.fromSeed(seedColor: primaryColor
        ),
      ),

      home: HomePage(
        title: 'Random Number Generator',
        lastNumberGenerated: _updateNumberCounts,
        counts: _numberCounts,
        onReset: _resetCounts,
        lastNumber: _finalGeneratedNumber,
        ),
    );
  }
}

//HOME PAGE
class HomePage extends StatefulWidget {
  const HomePage({
    super.key, 
    required this.title, 
    required this.lastNumberGenerated, 
    required this.counts,
    required this.onReset,
    required this.lastNumber
    });

  final String title;
  final void Function(int number) lastNumberGenerated;
  final Map<int, int> counts;
  final VoidCallback onReset;
  final int? lastNumber;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin{
  late AnimationController _controller;
  Timer? _timer;
  int? _rollingNumber;
  static const _animationDuration = Duration(milliseconds: 500);
  static const _animationInterval = Duration(milliseconds: 100);

  void _generateRandomNumber() {
    _controller.reset();
    _controller.forward();
    _timer?.cancel();

    //Start Animation
    _timer = Timer.periodic(_animationInterval, (_) {
      setState(() {
        _rollingNumber = Random().nextInt(9) + 1;
      });
    });

    //Stop Animation
    Future.delayed(_animationDuration, () {
      _timer?.cancel();
      final finalNumber = Random().nextInt(9) + 1;
      setState(() {
          _rollingNumber = null;
          widget.lastNumberGenerated(finalNumber);
        });
    });
  }

  @override
  void initState(){
    super.initState();
    _controller = AnimationController(
      duration: _animationDuration,
      vsync: this
    );
  }

  @override
  void dispose(){
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(
        title: widget.title,
        icon: Icons.home_outlined
      ),

      //Used ChatGPT to help with layout structure and spacing
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: RotationTransition(
                  turns: Tween(begin: 0.0, end: 1.0).animate(_controller)
                  ..addStatusListener((status) {
                    if (status == AnimationStatus.completed) {
                      _controller.reset();
                    }
                  }),

                //GENERATED NUMBER
                child: Text(
                  _rollingNumber != null 
                    ? _rollingNumber.toString() 
                    : widget.lastNumber?.toString() ?? '',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ),
          ),

          //GENERATE AND VIEW STATISTICS BUTTON
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                ElevatedButton(
                  style: _elevatedButtonStyle,
                  onPressed: _generateRandomNumber,
                  child: const Text('Generate'),
                ),

                const SizedBox(height: 12),

                ElevatedButton(
                  style: _elevatedButtonStyle,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StatisticsPage(
                          counts: widget.counts,
                          onReset: widget.onReset
                        )
                      ),
                    );
                  },
                  child: const Text('View Statistics'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//STATISTICS PAGE
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({
    super.key, 
    required this.counts,
    required this.onReset
    });

  final String title = "Statistics";
  final Map<int, int> counts;
  final VoidCallback onReset;

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(
        title: widget.title,
        icon: Icons.arrow_back,
        onIconPressed: () {
          Navigator.pop(context);
        },
      ),

      //Used ChatGPT to help with layout structure and spacing
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(9, (index) {
                    final number = index + 1;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            'Number $number',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const Spacer(),
                          Text(
                            '${widget.counts[number]} Times',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
            
          //RESET AND BACK TO HOME BUTTONS
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                ElevatedButton(
                  style: _elevatedButtonStyle,
                  onPressed: widget.onReset,
                  child: const Text('Reset')
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: _elevatedButtonStyle,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Back to Home'),
                ),
              ],
            )
          ),
        ],
      ),
    );
  }
}
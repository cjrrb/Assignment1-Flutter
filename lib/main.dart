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

/*
Used ChatGPT to help with a resuable app bar widget.
Prompts: explain how to make a reusable app bar for different pages with their own titles and icon buttons. keep it simple and best practice for flutter
Conversation: https://chatgpt.com/share/698a6674-1c50-8008-8220-6c4c5d74e6d5
*/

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

  /*
  Used ChatGPT to help with exposing map data to other pages.
  Prompt: explain how i can expose a private Map from a stateful widget to be read by other widgets but not modify it in Flutter
  Conversation: https://chatgpt.com/share/698a69e7-c9bc-8008-a129-418066f55b82
  */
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
  /*
  Used ChatGPT to help with the animation and timer working together.
  Prompts:
  1: can you explain the timer class in flutter and using it to update state with setState
  2: how does timer work with AnimationController
  3: explain how i use a timer inside an animation
  Conversation: https://chatgpt.com/share/698a624c-8990-8008-a250-e7ba3a002b72
  */ 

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

      /*
      Used ChatGPT to help with layout structure and spacing
      Prompts:
      1. how to get 2 separate columns to fit nicely with consistent spacing on a screen page and avoid random value SizedBoxs? Help me understand what Flutter/dart prefers for the cleanest layout approach.
      2. how to generate an indexed list for text? is using a for loop the best practice? or can i make a list
      Conversation: https://chatgpt.com/share/698a5cbc-c854-8008-8318-7f29a2352f95
      */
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
                  /*
                  Used ChatGPT to help with navigation and passing data between pages.
                  Prompts:
                  1. how to navigate between 2 pages in flutter using buttons and onPressed
                  2. tell me about passing data such as a Map between pages
                  Conversation: https://chatgpt.com/share/698a5ec0-9cc8-8008-b2b1-d883262965d3
                  */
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

      /*
      Used ChatGPT to help with layout structure and spacing, and to generate the list (same as above)
      Prompts:
      1. how to get 2 separate columns to fit nicely with consistent spacing on a screen page and avoid random value SizedBoxs? Help me understand what Flutter/dart prefers for the cleanest layout approach.
      2. how to generate an indexed list for text? is using a for loop the best practice? or can i make a list
      Conversation: https://chatgpt.com/share/698a5cbc-c854-8008-8318-7f29a2352f95
      */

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

                          /*
                          Googled and recieved Gemini response for spacing in dart.
                          Prompt: add spacing between columns in dart
                          Conversation: https://share.google/aimode/b63Qvw9IggMV7tpW8
                          */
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

                  /*
                  Used ChatGPT to help with navigation and passing data between pages. (same as above)
                  Prompts:
                  1. how to navigate between 2 pages in flutter using buttons and onPressed
                  2. tell me about passing data such as a Map between pages
                  Conversation: https://chatgpt.com/share/698a5ec0-9cc8-8008-b2b1-d883262965d3
                  */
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
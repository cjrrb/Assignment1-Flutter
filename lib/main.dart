import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';

//BUTTON TEMPLATE
final ButtonStyle _elevatedButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF147CD3),
  foregroundColor: Colors.white,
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Number Generator',
      //THEME
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF2196F3),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF147CD3),
          foregroundColor: Colors.white,
          elevation: 6
        ),

        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            color: Colors.white,
            fontSize: 20
          ),
          titleLarge: TextStyle(color: Colors.white),
          headlineLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 96
          ),
        ),

        colorScheme: 
          ColorScheme.fromSeed(seedColor: const Color(0xFF147CD3)
        ),
      ),

      home: const HomePage(title: 'Random Number Generator'),
    );
  }
}

//HOME PAGE
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin{
  late AnimationController _controller;
  Timer? _timer;
  int? _generatedNumber;
  static const _animationDuration = Duration(milliseconds: 500);
  static const _animationInterval = Duration(milliseconds: 100);

  void _generateRandomNumber() {
    _controller.forward();

    //Start Animation
    _timer = Timer.periodic(_animationInterval, (_) {
      setState(() {
        _generatedNumber = Random().nextInt(9) + 1;
      });
    });

    //Stop Animation
    Future.delayed(_animationDuration, () {
      _timer?.cancel();
      setState(() {
          _generatedNumber = Random().nextInt(9) + 1;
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
                  _generatedNumber == null ? '' : _generatedNumber.toString(),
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
                      MaterialPageRoute(builder: (context) => const StatisticsPage()),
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
  const StatisticsPage({super.key});
  final String title = "Statistics";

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

      body: Column(
        children: [
        // MAIN CONTENT AREA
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
                            'x Times',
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
                  onPressed: () {},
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
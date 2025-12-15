import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WalkingAnimals extends StatefulWidget {
  const WalkingAnimals({super.key});

  @override
  State<WalkingAnimals> createState() => _WalkingAnimalsState();
}

class _WalkingAnimalsState extends State<WalkingAnimals>
    with TickerProviderStateMixin {
  final List<String> animalAnimations = [
    'assets/animation/walking_pencil.json',
    'assets/animation/animal1.json',
    'assets/animation/animal2.json',
  ];

  int _currentAnimationIndex = 0;
  late Timer _timer;
  late AnimationController _animalController;
  late AnimationController _switcherController;

  bool _pencilModeOn = false;
  bool _switcherModeOn = false;
  double _screenOpacity = 0.0;
  Color _backgroundColor = Colors.black;

  final List<Color> _discoColors = [
    Colors.blue,
    Colors.red,
    Colors.white,
    Colors.blueAccent,
    Colors.redAccent,
  ];

  @override
  void initState() {
    super.initState();
    _animalController = AnimationController(vsync: this);

    _switcherController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  void _startDisco() {
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() {
        _backgroundColor = (_discoColors..shuffle()).first;
      });
    });
  }

  void _stopDisco() {
    _timer.cancel();
    setState(() {
      _backgroundColor = Colors.black;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _animalController.dispose();
    _switcherController.dispose();
    super.dispose();
  }

  String get currentAnimation =>
      animalAnimations[_currentAnimationIndex % animalAnimations.length];

  void _nextAnimation() {
    _currentAnimationIndex++;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          opacity: _screenOpacity,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            color: _backgroundColor,
            child: Center(
              child: Lottie.asset(
                currentAnimation,
                controller: _animalController,
                height: 500,
                repeat: false,
                onLoaded: (composition) {
                  _animalController.duration = composition.duration;
                  if (_pencilModeOn) {
                    _animalController.repeat(
                      period: _switcherModeOn
                          ? const Duration(milliseconds: 800)
                          : const Duration(milliseconds: 2000),
                    );
                  }
                },
              ),
            ),
          ),
        ),

        Positioned(
          bottom: 100,
          right: 0,
          child: GestureDetector(
            onTap: () => _switcherModeOn ? _switcherOff() : _switcherOn(),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              opacity: 1.0,
              child: Lottie.asset(
                'assets/animation/plugin_failed.json',
                controller: _switcherController,
                height: 120,
                repeat: false,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _switcherOn() async {
    setState(() {
      _pencilModeOn = true;
      _switcherModeOn = true;
    });

    _switcherController.forward(from: _switcherController.value);
    await Future.delayed(const Duration(seconds: 1));
    _switcherController.stop();

    _screenOpacity = 0.8;
    _startDisco();
    _animalController.stop();
    _animalController.repeat(period: const Duration(milliseconds: 800));
    _nextAnimation();
  }

  void _switcherOff() async {
    setState(() {
      _switcherModeOn = false;
      _screenOpacity = 0.3;
      _pencilModeOn = false;
    });

    _animalController.repeat(); 
    _stopDisco();
    _switcherController.reverse(from: _switcherController.value);
    await Future.delayed(const Duration(seconds: 1));
    _switcherController.stop();
  }
}

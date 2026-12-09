import 'dart:math';

import 'package:flutter/material.dart';

const Color _good = Color(0xFF137A4B);
const Color _bad = Color(0xFFB4303F);
const Color _ink = Color(0xFF17203A);
const Color _muted = Color(0xFF6B7490);
const Color _line = Color(0xFFD9DEEA);
const Color _surface = Color(0xFFF6F8FC);

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  static const int rounds = 10;
  static const int minNum = 1;
  static const int maxNum = 100;

  final Random _rng = Random();

  int left = 0;
  int right = 0;
  int round = 0;
  int correct = 0;
  int incorrect = 0;
  bool? lastCorrect; // null = no try yet

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  int _random() => minNum + _rng.nextInt(maxNum - minNum + 1);

  List<int> _differentPair() {
    final a = _random();
    int b = _random();
    while (b == a) {
      b = _random();
    }
    return [a, b];
  }

  // Start (and reset): two different random numbers, no try counted.
  void _newGame() {
    final pair = _differentPair();
    left = pair[0];
    right = pair[1];
    round = 0;
    correct = 0;
    incorrect = 0;
    lastCorrect = null;
  }

  bool get finished => round >= rounds;

  void _play() {
    if (finished) return;
    setState(() {
      final pair = _differentPair();
      left = pair[0];
      right = pair[1];
      lastCorrect = left < right; // left smaller, right bigger = correct
      round++;
      if (lastCorrect!) {
        correct++;
      } else {
        incorrect++;
      }
    });
  }

  void _reset() => setState(_newGame);

  @override
  Widget build(BuildContext context) {
    final Color boxColor = lastCorrect == null
        ? _line
        : (lastCorrect! ? _good : _bad);

    String message = '';
    Color messageColor = _ink;
    if (finished) {
      if (correct == incorrect) {
        message = 'Draw';
        messageColor = _muted;
      } else if (correct > incorrect) {
        message = 'You Win!';
        messageColor = _good;
      } else {
        message = 'You Lose';
        messageColor = _bad;
      }
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 32),

                            // Header
                            const Text(
                              'Number Generator',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: round / rounds,
                                minHeight: 8,
                                backgroundColor: _line,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Try $round of $rounds',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: _muted,
                              ),
                            ),

                            const Spacer(),

                            // Number boxes
                            Row(
                              children: [
                                Expanded(
                                  child: _NumberBox(
                                    label: 'Left',
                                    value: left,
                                    color: boxColor,
                                    enabled: !finished,
                                    onTap: _play,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: _NumberBox(
                                    label: 'Right',
                                    value: right,
                                    color: boxColor,
                                    enabled: !finished,
                                    onTap: _play,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 28,
                              child: Text(
                                lastCorrect == null
                                    ? (finished
                                          ? ''
                                          : 'Tap any box. Left smaller than right is correct.')
                                    : (lastCorrect! ? 'Correct' : 'Incorrect'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: lastCorrect == null ? 14 : 18,
                                  fontWeight: lastCorrect == null
                                      ? FontWeight.w400
                                      : FontWeight.w600,
                                  color: lastCorrect == null
                                      ? _muted
                                      : (lastCorrect! ? _good : _bad),
                                ),
                              ),
                            ),

                            const Spacer(),

                            // Result card
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: _surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _line),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Result',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _ResultRow(
                                    label: 'Correct',
                                    value: correct,
                                    color: _good,
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(height: 1, color: _line),
                                  ),
                                  _ResultRow(
                                    label: 'Incorrect',
                                    value: incorrect,
                                    color: _bad,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 40,
                              child: Text(
                                message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: messageColor,
                                ),
                              ),
                            ),

                            const Spacer(),

                            // Reset
                            SizedBox(
                              height: 56,
                              child: FilledButton(
                                onPressed: _reset,
                                style: FilledButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text(
                                  'Reset',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({
    required this.label,
    required this.value,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasState = color != _line;
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _muted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: hasState ? color.withAlpha(18) : _surface,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: enabled ? onTap : null,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color, width: 3),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.w800,
                          color: hasState ? color : _ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 17, color: _ink)),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

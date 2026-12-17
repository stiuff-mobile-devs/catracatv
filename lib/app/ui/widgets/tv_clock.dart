import 'dart:async';

import 'package:flutter/material.dart';

/// Hora da TV, no formato 12:04.
class TvClock extends StatefulWidget {
  const TvClock({super.key});

  @override
  State<TvClock> createState() => _TvClockState();
}

class _TvClockState extends State<TvClock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return Text(
      '${twoDigits(now.hour)}:${twoDigits(now.minute)}',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 56,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

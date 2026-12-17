import 'dart:async';

import 'package:flutter/material.dart';

/// Redesenha a cada segundo com a hora da TV.
class ClockBuilder extends StatefulWidget {
  const ClockBuilder({super.key, required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  State<ClockBuilder> createState() => _ClockBuilderState();
}

class _ClockBuilderState extends State<ClockBuilder> {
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
  Widget build(BuildContext context) => widget.builder(DateTime.now());
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// 12:04
String formatTime(DateTime time) =>
    '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

/// 17/12/2026
String formatDate(DateTime time) =>
    '${_twoDigits(time.day)}/${_twoDigits(time.month)}/${time.year}';

/// Hora da TV, no canto das telas.
class TvClock extends StatelessWidget {
  const TvClock({super.key});

  @override
  Widget build(BuildContext context) => ClockBuilder(
    builder: (now) => Text(
      formatTime(now),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 56,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

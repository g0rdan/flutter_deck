import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../runtime.dart';

class DeckInputTicker extends StatefulWidget {
  const DeckInputTicker({
    required this.runtime,
    required this.child,
    super.key,
  });

  final FlutterDeck runtime;
  final Widget child;

  @override
  State<DeckInputTicker> createState() => _DeckInputTickerState();
}

class _DeckInputTickerState extends State<DeckInputTicker>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => widget.runtime.input.update(_frame++))
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

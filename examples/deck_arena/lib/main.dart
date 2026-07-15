import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_deck_flame/flutter_deck_flame.dart';

import 'generated/deck_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const useSteam = bool.fromEnvironment('FLUTTER_DECK_USE_STEAM');
  final backend = useSteam
      ? SteamDeckBackend()
      : MockDeckBackend(
          controllers: const [
            DeckController(
              handle: DeckControllerHandle(1),
              type: DeckControllerType.steamDeck,
            ),
          ],
          textEntryHandler: (request) async =>
              const DeckTextEntryAccepted('Deck Player'),
        );
  final runtime = await FlutterDeck.initialize(
    backend: backend,
    catalog: DeckActions.catalog,
  );
  runApp(DeckArenaApp(runtime: runtime));
}

enum ArenaScreen { menu, game, pause, settings }

class DeckArenaApp extends StatefulWidget {
  const DeckArenaApp({required this.runtime, super.key});

  final FlutterDeck runtime;

  @override
  State<DeckArenaApp> createState() => _DeckArenaAppState();
}

class _DeckArenaAppState extends State<DeckArenaApp> {
  ArenaScreen _screen = ArenaScreen.menu;
  String _playerName = 'Player';
  late final ArenaGame _game = ArenaGame(
    flutterDeck: widget.runtime,
    onPauseRequested: _pauseFromGame,
  );

  void _setScreen(ArenaScreen screen) {
    setState(() => _screen = screen);
    final controller = widget.runtime.input.snapshot.activeController;
    if (controller != null) {
      widget.runtime.input.activateActionSet(
        controller.handle,
        screen == ArenaScreen.game
            ? DeckActions.gameplay.set
            : DeckActions.menu.set,
      );
    }
  }

  void _togglePause() {
    scheduleMicrotask(
      () => _setScreen(
        _screen == ArenaScreen.game ? ArenaScreen.pause : ArenaScreen.game,
      ),
    );
  }

  void _pauseFromGame() {
    if (_screen == ArenaScreen.game) {
      scheduleMicrotask(() => _setScreen(ArenaScreen.pause));
    }
  }

  Future<void> _editName() async {
    final result = await widget.runtime.showTextEntry(
      DeckTextEntryRequest(
        description: 'Player name',
        initialText: _playerName,
        maxLength: 24,
      ),
    );
    if (result case DeckTextEntryAccepted(:final text)) {
      setState(() => _playerName = text);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff33d1a0),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xff111416),
      focusColor: const Color(0xfff3b73f),
      useMaterial3: true,
    ),
    home: Scaffold(
      body: DeckControllerReconnect(
        runtime: widget.runtime,
        child: switch (_screen) {
          ArenaScreen.menu => _menu(),
          ArenaScreen.settings => _settings(),
          ArenaScreen.game || ArenaScreen.pause => _gameView(),
        },
      ),
    ),
  );

  Widget _menu() => _ControllerMenu(
    runtime: widget.runtime,
    title: 'DECK ARENA',
    subtitle: _playerName,
    children: [
      FilledButton.icon(
        autofocus: true,
        onPressed: () => _setScreen(ArenaScreen.game),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Play'),
      ),
      OutlinedButton.icon(
        onPressed: () => _setScreen(ArenaScreen.settings),
        icon: const Icon(Icons.tune),
        label: const Text('Settings'),
      ),
      TextButton.icon(
        onPressed: _editName,
        icon: const Icon(Icons.person_outline),
        label: const Text('Player name'),
      ),
    ],
  );

  Widget _settings() => _ControllerMenu(
    runtime: widget.runtime,
    title: 'SETTINGS',
    onCancel: () => _setScreen(ArenaScreen.menu),
    children: [
      const ListTile(
        leading: Icon(Icons.speed),
        title: Text('Target frame rate'),
        trailing: Text('60 FPS'),
      ),
      FilledButton.icon(
        autofocus: true,
        onPressed: () => _setScreen(ArenaScreen.menu),
        icon: const Icon(Icons.arrow_back),
        label: const Text('Back'),
      ),
    ],
  );

  Widget _gameView() => Stack(
    children: [
      Positioned.fill(child: GameWidget(game: _game)),
      Positioned(
        left: 20,
        bottom: 16,
        child: DeckActionPrompt(
          runtime: widget.runtime,
          action: DeckActions.gameplay.fire,
          label: 'Fire',
        ),
      ),
      if (_screen == ArenaScreen.pause)
        Positioned.fill(
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.76),
            child: _ControllerMenu(
              runtime: widget.runtime,
              title: 'PAUSED',
              onCancel: _togglePause,
              useTicker: false,
              children: [
                FilledButton.icon(
                  autofocus: true,
                  onPressed: _togglePause,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Resume'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _setScreen(ArenaScreen.menu),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Main menu'),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _ControllerMenu extends StatelessWidget {
  const _ControllerMenu({
    required this.runtime,
    required this.title,
    required this.children,
    this.subtitle,
    this.onCancel,
    this.useTicker = true,
  });

  final FlutterDeck runtime;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final VoidCallback? onCancel;
  final bool useTicker;

  @override
  Widget build(BuildContext context) {
    final menu = DeckControllerFocusScope(
      runtime: runtime,
      up: DeckActions.menu.up,
      down: DeckActions.menu.down,
      left: DeckActions.menu.left,
      right: DeckActions.menu.right,
      confirm: DeckActions.menu.confirm,
      cancel: DeckActions.menu.cancel,
      onCancel: onCancel,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(subtitle!, textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 28),
                  for (final child in children) ...[
                    SizedBox(height: 48, child: child),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DeckActionPrompt(
                        runtime: runtime,
                        action: DeckActions.menu.confirm,
                        label: 'Select',
                      ),
                      if (onCancel != null) ...[
                        const SizedBox(width: 24),
                        DeckActionPrompt(
                          runtime: runtime,
                          action: DeckActions.menu.cancel,
                          label: 'Back',
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return useTicker ? DeckInputTicker(runtime: runtime, child: menu) : menu;
  }
}

final class ArenaGame extends FlameGame with FlutterDeckInput {
  ArenaGame({required this.flutterDeck, required this.onPauseRequested});

  @override
  final FlutterDeck flutterDeck;
  final VoidCallback onPauseRequested;
  late final CircleComponent _player;
  Vector2 _aim = Vector2(1, 0);
  double _fireCooldown = 0;
  bool _overlayWasActive = false;

  @override
  Color backgroundColor() => const Color(0xff0b2228);

  @override
  Future<void> onLoad() async {
    _player = CircleComponent(
      radius: 18,
      anchor: Anchor.center,
      position: size / 2,
      paint: Paint()..color = const Color(0xff33d1a0),
    );
    add(_player);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (deckInput.overlayActive && !_overlayWasActive) {
      onPauseRequested();
    }
    _overlayWasActive = deckInput.overlayActive;
    final movement = vector(DeckActions.gameplay.move);
    _player.position += Vector2(movement.x, movement.y) * 240 * dt;
    _player.position.x = _player.position.x.clamp(
      18,
      math.max(18, size.x - 18),
    );
    _player.position.y = _player.position.y.clamp(
      18,
      math.max(18, size.y - 18),
    );

    final aim = vector(DeckActions.gameplay.aim);
    if (aim.x.abs() + aim.y.abs() > 0.15) _aim = Vector2(aim.x, aim.y);
    _fireCooldown = math.max(0, _fireCooldown - dt);
    if (isPressed(DeckActions.gameplay.fire) && _fireCooldown == 0) {
      _fireCooldown = 0.12;
      add(
        _Projectile(
          position: _player.position.clone(),
          velocity: _aim.normalized() * 520,
        ),
      );
    }
    if (justPressed(DeckActions.gameplay.dash)) {
      _player.position += Vector2(movement.x, movement.y) * 80;
      final controller = deckInput.activeController;
      if (controller != null) {
        flutterDeck.backend.haptic(
          controller.handle,
          DeckHapticRequest(
            intensity: 0.55,
            duration: const Duration(milliseconds: 80),
          ),
        );
      }
    }
    if (justPressed(DeckActions.gameplay.pause)) onPauseRequested();
  }
}

final class _Projectile extends CircleComponent
    with HasGameReference<ArenaGame> {
  _Projectile({required super.position, required this.velocity})
    : super(
        radius: 5,
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xfff3b73f),
      );

  final Vector2 velocity;

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    if (position.x < -20 ||
        position.y < -20 ||
        position.x > game.size.x + 20 ||
        position.y > game.size.y + 20) {
      removeFromParent();
    }
  }
}

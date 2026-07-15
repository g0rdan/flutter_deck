import 'package:yaml/yaml.dart';

enum DeckManifestActionKind { digital, analog }

enum DeckAnalogInputMode { joystickMove, absoluteMouse, trigger }

final class DeckManifestAction {
  const DeckManifestAction({
    required this.id,
    required this.label,
    required this.kind,
    this.inputMode,
  });

  final String id;
  final String label;
  final DeckManifestActionKind kind;
  final DeckAnalogInputMode? inputMode;
}

final class DeckManifestActionSet {
  const DeckManifestActionSet({required this.id, required this.actions});

  final String id;
  final List<DeckManifestAction> actions;
}

final class DeckManifest {
  const DeckManifest({required this.actionSets});

  final List<DeckManifestActionSet> actionSets;
}

final class DeckManifestException implements FormatException {
  const DeckManifestException(this.message, {this.line, this.column});

  @override
  final String message;
  final int? line;
  final int? column;

  @override
  int? get offset => null;

  @override
  String? get source => null;

  @override
  String toString() {
    final location = line == null ? '' : ' at $line:$column';
    return 'DeckManifestException$location: $message';
  }
}

final class DeckManifestParser {
  static final _identifier = RegExp(r'^[a-z][a-z0-9_]*$');

  DeckManifest parse(String source) {
    final YamlNode document;
    try {
      document = loadYamlNode(source);
    } on YamlException catch (error) {
      final span = error.span;
      throw DeckManifestException(
        error.message,
        line: span == null ? null : span.start.line + 1,
        column: span == null ? null : span.start.column + 1,
      );
    }
    final root = _map(document, 'document root');
    final setsNode = root.nodes['action_sets'];
    if (setsNode == null) {
      throw _error(root, 'Missing required "action_sets" mapping');
    }
    final sets = _map(setsNode, 'action_sets');
    if (sets.isEmpty) throw _error(sets, 'At least one action set is required');

    final parsedSets = <DeckManifestActionSet>[];
    for (final entry in sets.nodes.entries) {
      final setId = _key(entry.key, 'action set');
      _validateIdentifier(setId, entry.key, 'action set');
      final body = _map(entry.value, 'action set "$setId"');
      final actions = <DeckManifestAction>[];
      for (final section in const [
        DeckManifestActionKind.digital,
        DeckManifestActionKind.analog,
      ]) {
        final sectionNode = body.nodes[section.name];
        if (sectionNode == null) continue;
        final actionMap = _map(sectionNode, '${section.name} actions');
        for (final actionEntry in actionMap.nodes.entries) {
          final actionId = _key(actionEntry.key, 'action');
          _validateIdentifier(actionId, actionEntry.key, 'action');
          if (actions.any((action) => action.id == actionId)) {
            throw _error(actionEntry.key, 'Duplicate action "$actionId"');
          }
          actions.add(_parseAction(actionId, section, actionEntry.value));
        }
      }
      if (actions.isEmpty) {
        throw _error(body, 'Action set "$setId" must contain an action');
      }
      parsedSets.add(DeckManifestActionSet(id: setId, actions: actions));
    }
    return DeckManifest(actionSets: parsedSets);
  }

  DeckManifestAction _parseAction(
    String id,
    DeckManifestActionKind kind,
    YamlNode node,
  ) {
    if (node is YamlScalar && node.value is String) {
      final label = (node.value as String).trim();
      if (label.isEmpty) {
        throw _error(node, 'Action "$id" has an empty label');
      }
      return DeckManifestAction(id: id, label: label, kind: kind);
    }
    final body = _map(node, 'action "$id"');
    final labelNode = body.nodes['label'];
    if (labelNode is! YamlScalar || labelNode.value is! String) {
      throw _error(body, 'Action "$id" requires a string label');
    }
    final label = (labelNode.value as String).trim();
    if (label.isEmpty) {
      throw _error(labelNode, 'Action "$id" has an empty label');
    }
    DeckAnalogInputMode? mode;
    if (kind == DeckManifestActionKind.analog) {
      final modeNode = body.nodes['mode'];
      if (modeNode is! YamlScalar || modeNode.value is! String) {
        throw _error(body, 'Analog action "$id" requires a mode');
      }
      mode = switch (modeNode.value) {
        'joystick_move' => DeckAnalogInputMode.joystickMove,
        'absolute_mouse' => DeckAnalogInputMode.absoluteMouse,
        'trigger' => DeckAnalogInputMode.trigger,
        _ => throw _error(
          modeNode,
          'Unsupported analog mode "${modeNode.value}"',
        ),
      };
    }
    return DeckManifestAction(
      id: id,
      label: label,
      kind: kind,
      inputMode: mode,
    );
  }

  YamlMap _map(YamlNode node, String name) {
    if (node is! YamlMap) throw _error(node, '$name must be a mapping');
    return node;
  }

  String _key(YamlNode node, String name) {
    if (node is! YamlScalar || node.value is! String) {
      throw _error(node, '$name identifier must be a string');
    }
    return node.value as String;
  }

  void _validateIdentifier(String value, YamlNode node, String name) {
    if (!_identifier.hasMatch(value)) {
      throw _error(
        node,
        'Invalid $name identifier "$value"; use lower_snake_case',
      );
    }
  }

  DeckManifestException _error(YamlNode node, String message) =>
      DeckManifestException(
        message,
        line: node.span.start.line + 1,
        column: node.span.start.column + 1,
      );
}

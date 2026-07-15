import 'dart:io';

import 'package:flutter/material.dart';

import '../models.dart';
import '../runtime.dart';

class DeckActionPrompt extends StatelessWidget {
  const DeckActionPrompt({
    required this.runtime,
    required this.action,
    required this.label,
    this.glyphSize = 28,
    this.gap = 8,
    super.key,
  });

  final FlutterDeck runtime;
  final DeckActionId action;
  final String label;
  final double glyphSize;
  final double gap;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: runtime.snapshots,
    builder: (context, _, _) => FutureBuilder(
      future: runtime.glyphFor(action),
      builder: (context, snapshot) {
        final glyph = snapshot.data ?? DeckGlyph.generic;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: glyphSize,
              child: glyph.assetPath == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text(
                          glyph.label,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    )
                  : Image.file(File(glyph.assetPath!), fit: BoxFit.contain),
            ),
            SizedBox(width: gap),
            Flexible(child: Text(label)),
          ],
        );
      },
    ),
  );
}

import 'dart:io';

import 'package:path/path.dart' as p;

final class DeckPackager {
  void stage({required Directory bundle, required Directory destination}) {
    if (destination.existsSync()) destination.deleteSync(recursive: true);
    destination.createSync(recursive: true);
    final entities = bundle.listSync(recursive: true, followLinks: false)
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final entity in entities) {
      final relative = p.relative(entity.path, from: bundle.path);
      final target = p.join(destination.path, relative);
      if (entity is Directory) {
        Directory(target).createSync(recursive: true);
      } else if (entity is File) {
        File(target).parent.createSync(recursive: true);
        entity.copySync(target);
      }
    }
  }
}

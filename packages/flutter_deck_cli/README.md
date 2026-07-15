# flutter_deck_cli

Generates typed Dart actions and Steam Input VDF from `flutter_deck.yaml`,
validates Linux project and bundle prerequisites, and stages depot-ready files.

```sh
dart run flutter_deck_cli:flutter_deck generate
dart run flutter_deck_cli:flutter_deck validate
dart run flutter_deck_cli:flutter_deck package \
  --bundle build/linux/x64/release/bundle \
  --output dist/depot
```

Validation reports blocking errors separately from Deck-experience warnings.
It never assigns or predicts Valve compatibility ratings.


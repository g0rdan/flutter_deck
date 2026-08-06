# decked_out_cli

Generates typed Dart actions and Steam Input VDF from `decked_out.yaml`,
validates Linux project and bundle prerequisites, and stages depot-ready files.

```sh
dart run decked_out_cli:decked_out generate
dart run decked_out_cli:decked_out validate
dart run decked_out_cli:decked_out package \
  --bundle build/linux/x64/release/bundle \
  --output dist/depot
```

Validation reports blocking errors separately from Deck-experience warnings.
It never assigns or predicts Valve compatibility ratings.


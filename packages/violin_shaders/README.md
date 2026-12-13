## Violin Shaders

Generated fragment-shader accessor, mirroring `violin_assets` but scoped to
`.frag` files instead of images.

`lib/src/violin_shaders_shaders.g.dart` is marked "GENERATED CODE - DO NOT
MODIFY BY HAND" and is produced by `scripts/generate_sources.dart` from the
`shaders/` directory. To add a new shader:

1. Drop the `.frag` file into `shaders/`.
2. Re-run the generator: `dart run scripts/generate_sources.dart`.
3. Reference it as `ViolinShadersShaders.<generatedName>` — never hand-edit
   the generated file.

```dart
import 'package:violin_shaders/violin_shaders.dart';

FragmentProgram.fromAsset(ViolinShadersShaders.waveFrag);
```

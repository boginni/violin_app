import 'package:flutter/widgets.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:violin_l10n/violin_l10n.dart';

import '../../domain/dto/entities/violin_open_string_enum.dart';

extension PitchClassLabel on PitchClassEnum {
  String label(BuildContext context) => switch (this) {
    PitchClassEnum.c => context.l10n.pitch_class_c,
    PitchClassEnum.cSharp => context.l10n.pitch_class_c_sharp,
    PitchClassEnum.d => context.l10n.pitch_class_d,
    PitchClassEnum.dSharp => context.l10n.pitch_class_d_sharp,
    PitchClassEnum.e => context.l10n.pitch_class_e,
    PitchClassEnum.f => context.l10n.pitch_class_f,
    PitchClassEnum.fSharp => context.l10n.pitch_class_f_sharp,
    PitchClassEnum.g => context.l10n.pitch_class_g,
    PitchClassEnum.gSharp => context.l10n.pitch_class_g_sharp,
    PitchClassEnum.a => context.l10n.pitch_class_a,
    PitchClassEnum.aSharp => context.l10n.pitch_class_a_sharp,
    PitchClassEnum.b => context.l10n.pitch_class_b,
  };
}

extension ViolinOpenStringLabel on ViolinOpenStringEnum {
  String label(BuildContext context) => '${pitchClass.label(context)}$octave';
}

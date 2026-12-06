import 'package:flutter/material.dart';
import 'package:radioaktywne/resources/colors.dart';
import 'package:radioaktywne/resources/text_styles.dart';
import 'package:radioaktywne/resources/theme.dart';

extension BuildContextTheme on BuildContext {
  RAColors get colors => RAColors.of(this);
  RATextStyles get textStyles => RATextStyles(this);

  TextTheme get textTheme => RATheme.of(this).textTheme;

  ThemeData get theme => RATheme.of(this);
}

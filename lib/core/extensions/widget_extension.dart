
import 'package:flutter/cupertino.dart';

extension WidgetExtension on num {

  Widget get verticalSpacing => SizedBox(height: toDouble());
  Widget get horizontalSpacing => SizedBox(width: toDouble());
}
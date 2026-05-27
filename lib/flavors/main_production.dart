// lib/flavors/main_production.dart
import 'package:twilio_feature_app/config/app_config.dart';
import 'package:twilio_feature_app/main.dart' as entry;

void main() => entry.runWithFlavor(AppFlavor.production);


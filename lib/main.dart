import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services/feedback_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FeedbackService.instance
    ..audioEnabled = true
    ..hapticsEnabled = true;
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MissionCupidApp());
}

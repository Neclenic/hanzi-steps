import 'package:flutter/foundation.dart';

/// Whether the app runs on a phone or tablet (Android or iOS), not on a computer or in a browser.
bool get onPhone =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

/// Whether the app runs on an iPhone, iPad or Mac.
bool get onApple =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS);

/// What to call the device in texts: "phone" or "computer".
String get deviceName => onPhone ? 'phone' : 'computer';

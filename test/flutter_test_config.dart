import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:hanzi_steps/db/database.dart';
import 'package:hanzi_steps/logic/progress.dart';

/// Runs before every test file: progress is kept in memory, never in a file. Tests set up a learner
/// with SharedPreferences.setMockInitialValues, which goes through the import of older progress.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  Progress.openDatabase = () => AppDatabase(NativeDatabase.memory());
  await testMain();
}

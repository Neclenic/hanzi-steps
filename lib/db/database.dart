import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// The learner's progress, in one SQLite file on their own computer (nothing is sent anywhere).
// Only lib/db/progress_store.dart reads and writes it. After changing a table, raise
// schemaVersion, add the step to `migration`, and run:  dart run build_runner build

/// What is waiting for review. [deck] is 'word' or 'geo' (places and geography cards).
class ReviewCards extends Table {
  TextColumn get deck => text()();
  TextColumn get item => text()();
  IntColumn get box => integer()(); // 1 to 6
  IntColumn get due => integer()(); // the day it is due, in days since 1970
  @override
  Set<Column> get primaryKey => {deck, item};
}

/// Right and total answers, by kind ('toneStats', 'geoStats', …) and item ('3', 'p:yunnan').
class Scores extends Table {
  TextColumn get kind => text()();
  TextColumn get item => text()();
  IntColumn get rightAnswers => integer()();
  IntColumn get total => integer()();
  @override
  Set<Column> get primaryKey => {kind, item};
}

/// Numbers kept for each item: counters, trouble scores, best results.
class Tallies extends Table {
  TextColumn get kind => text()();
  TextColumn get item => text()();
  IntColumn get amount => integer()();
  @override
  Set<Column> get primaryKey => {kind, item};
}

/// Totals for each day ('2026-12-22'): XP, seconds in the app, new words.
class DayTotals extends Table {
  TextColumn get kind => text()();
  TextColumn get day => text()();
  IntColumn get amount => integer()();
  @override
  Set<Column> get primaryKey => {kind, day};
}

/// Lists of ids in order: finished lessons, stories read, my words, badges seen…
class ListItems extends Table {
  TextColumn get list => text()();
  TextColumn get item => text()();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {list, item};
}

/// Single values such as the XP total, stored as JSON.
class SavedValues extends Table {
  TextColumn get name => text()();
  TextColumn get json => text()();
  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [ReviewCards, Scores, Tallies, DayTotals, ListItems, SavedValues])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The learner's database file: hanzi_steps.sqlite in the app's own data folder.
  AppDatabase.onDevice()
      : super(driftDatabase(
          name: 'hanzi_steps',
          native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
          web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
        ));

  @override
  int get schemaVersion => 1;
}

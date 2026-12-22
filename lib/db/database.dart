import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../logic/srs.dart';

part 'database.g.dart';

// The learner's progress, in one SQLite file on their own computer (nothing is sent anywhere).
// Only lib/db/progress_store.dart reads and writes it. After changing a table, raise
// schemaVersion, add the step to `migration`, and run:  dart run build_runner build

/// What is on the review list. [deck] is 'word', 'geo' (places and geography cards) or 'tb'
/// (characters of the school textbook).
class ReviewCards extends Table {
  TextColumn get deck => text()();
  TextColumn get item => text()();
  // FSRS numbers, see CardState in lib/logic/srs.dart. Days are counted from 1970.
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  IntColumn get last => integer().nullable()();
  IntColumn get due => integer()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {deck, item};
}

/// Every review answer. Later, the schedule can be fitted to the learner's own memory with these.
class ReviewAnswers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get deck => text()();
  TextColumn get item => text()();
  IntColumn get day => integer()();
  BoolColumn get wasRight => boolean()();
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

/// Words the learner added that the course doesn't teach, from the dictionary or a text. The review
/// card of the same name says when they are due.
class SavedWords extends Table {
  TextColumn get item => text()(); // the word, or 只[zhī] when the course teaches another reading
  TextColumn get hanzi => text()();
  TextColumn get pinyin => text()();
  TextColumn get meaning => text()();
  TextColumn get sentence => text().nullable()(); // where the learner met it
  @override
  Set<Column> get primaryKey => {item};
}

/// Texts the learner pasted into the reader.
class ImportedTexts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  IntColumn get added => integer()(); // the day, counted from 1970
  BoolColumn get finished => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [ReviewCards, SavedWords, ImportedTexts, ReviewAnswers, Scores, Tallies, DayTotals, ListItems, SavedValues])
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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await _boxesToFsrs(m);
          if (from < 3) await m.createTable(savedWords);
          if (from < 4) await m.createTable(importedTexts);
        },
      );

  /// Version 1 kept a review box (1 to 6) for each card. Version 2 keeps FSRS numbers.
  Future<void> _boxesToFsrs(Migrator m) async {
    final old = await customSelect('SELECT c.deck, c.item, c.box, c.due, t.amount AS trouble FROM review_cards c '
            "LEFT JOIN tallies t ON c.deck = 'word' AND t.kind = 'trouble' AND t.item = c.item")
        .get();
    await m.drop(reviewCards);
    await m.createTable(reviewCards);
    await m.createTable(reviewAnswers);
    final today = dayNumber(DateTime.now());
    await batch((b) => b.insertAll(reviewCards, [
          for (final r in old)
            cardRow(
              r.read<String>('deck'),
              r.read<String>('item'),
              cardFromBox(r.read<int>('box'), r.read<int>('due'), today, trouble: r.readNullable<int>('trouble') ?? 0),
            ),
        ]));
  }

  static ReviewCardsCompanion cardRow(String deck, String item, CardState c) => ReviewCardsCompanion.insert(
        deck: deck,
        item: item,
        stability: Value(c.stability),
        difficulty: Value(c.difficulty),
        last: Value(c.last),
        due: c.due,
        reps: Value(c.reps),
        lapses: Value(c.lapses),
      );
}

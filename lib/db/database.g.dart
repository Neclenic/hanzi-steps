// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ReviewCardsTable extends ReviewCards
    with TableInfo<$ReviewCardsTable, ReviewCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deckMeta = const VerificationMeta('deck');
  @override
  late final GeneratedColumn<String> deck = GeneratedColumn<String>(
    'deck',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastMeta = const VerificationMeta('last');
  @override
  late final GeneratedColumn<int> last = GeneratedColumn<int>(
    'last',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<int> due = GeneratedColumn<int>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    deck,
    item,
    stability,
    difficulty,
    last,
    due,
    reps,
    lapses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deck')) {
      context.handle(
        _deckMeta,
        deck.isAcceptableOrUnknown(data['deck']!, _deckMeta),
      );
    } else if (isInserting) {
      context.missing(_deckMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('last')) {
      context.handle(
        _lastMeta,
        last.isAcceptableOrUnknown(data['last']!, _lastMeta),
      );
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deck, item};
  @override
  ReviewCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewCard(
      deck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      last: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last'],
      ),
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
    );
  }

  @override
  $ReviewCardsTable createAlias(String alias) {
    return $ReviewCardsTable(attachedDatabase, alias);
  }
}

class ReviewCard extends DataClass implements Insertable<ReviewCard> {
  final String deck;
  final String item;
  final double? stability;
  final double? difficulty;
  final int? last;
  final int due;
  final int reps;
  final int lapses;
  const ReviewCard({
    required this.deck,
    required this.item,
    this.stability,
    this.difficulty,
    this.last,
    required this.due,
    required this.reps,
    required this.lapses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deck'] = Variable<String>(deck);
    map['item'] = Variable<String>(item);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || last != null) {
      map['last'] = Variable<int>(last);
    }
    map['due'] = Variable<int>(due);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    return map;
  }

  ReviewCardsCompanion toCompanion(bool nullToAbsent) {
    return ReviewCardsCompanion(
      deck: Value(deck),
      item: Value(item),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      last: last == null && nullToAbsent ? const Value.absent() : Value(last),
      due: Value(due),
      reps: Value(reps),
      lapses: Value(lapses),
    );
  }

  factory ReviewCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewCard(
      deck: serializer.fromJson<String>(json['deck']),
      item: serializer.fromJson<String>(json['item']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      last: serializer.fromJson<int?>(json['last']),
      due: serializer.fromJson<int>(json['due']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deck': serializer.toJson<String>(deck),
      'item': serializer.toJson<String>(item),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'last': serializer.toJson<int?>(last),
      'due': serializer.toJson<int>(due),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
    };
  }

  ReviewCard copyWith({
    String? deck,
    String? item,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<int?> last = const Value.absent(),
    int? due,
    int? reps,
    int? lapses,
  }) => ReviewCard(
    deck: deck ?? this.deck,
    item: item ?? this.item,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    last: last.present ? last.value : this.last,
    due: due ?? this.due,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
  );
  ReviewCard copyWithCompanion(ReviewCardsCompanion data) {
    return ReviewCard(
      deck: data.deck.present ? data.deck.value : this.deck,
      item: data.item.present ? data.item.value : this.item,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      last: data.last.present ? data.last.value : this.last,
      due: data.due.present ? data.due.value : this.due,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewCard(')
          ..write('deck: $deck, ')
          ..write('item: $item, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('last: $last, ')
          ..write('due: $due, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(deck, item, stability, difficulty, last, due, reps, lapses);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewCard &&
          other.deck == this.deck &&
          other.item == this.item &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.last == this.last &&
          other.due == this.due &&
          other.reps == this.reps &&
          other.lapses == this.lapses);
}

class ReviewCardsCompanion extends UpdateCompanion<ReviewCard> {
  final Value<String> deck;
  final Value<String> item;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int?> last;
  final Value<int> due;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int> rowid;
  const ReviewCardsCompanion({
    this.deck = const Value.absent(),
    this.item = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.last = const Value.absent(),
    this.due = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewCardsCompanion.insert({
    required String deck,
    required String item,
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.last = const Value.absent(),
    required int due,
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deck = Value(deck),
       item = Value(item),
       due = Value(due);
  static Insertable<ReviewCard> custom({
    Expression<String>? deck,
    Expression<String>? item,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? last,
    Expression<int>? due,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deck != null) 'deck': deck,
      if (item != null) 'item': item,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (last != null) 'last': last,
      if (due != null) 'due': due,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewCardsCompanion copyWith({
    Value<String>? deck,
    Value<String>? item,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int?>? last,
    Value<int>? due,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int>? rowid,
  }) {
    return ReviewCardsCompanion(
      deck: deck ?? this.deck,
      item: item ?? this.item,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      last: last ?? this.last,
      due: due ?? this.due,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deck.present) {
      map['deck'] = Variable<String>(deck.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (last.present) {
      map['last'] = Variable<int>(last.value);
    }
    if (due.present) {
      map['due'] = Variable<int>(due.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewCardsCompanion(')
          ..write('deck: $deck, ')
          ..write('item: $item, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('last: $last, ')
          ..write('due: $due, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedWordsTable extends SavedWords
    with TableInfo<$SavedWordsTable, SavedWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hanziMeta = const VerificationMeta('hanzi');
  @override
  late final GeneratedColumn<String> hanzi = GeneratedColumn<String>(
    'hanzi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinyinMeta = const VerificationMeta('pinyin');
  @override
  late final GeneratedColumn<String> pinyin = GeneratedColumn<String>(
    'pinyin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'sentence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    item,
    hanzi,
    pinyin,
    meaning,
    sentence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('hanzi')) {
      context.handle(
        _hanziMeta,
        hanzi.isAcceptableOrUnknown(data['hanzi']!, _hanziMeta),
      );
    } else if (isInserting) {
      context.missing(_hanziMeta);
    }
    if (data.containsKey('pinyin')) {
      context.handle(
        _pinyinMeta,
        pinyin.isAcceptableOrUnknown(data['pinyin']!, _pinyinMeta),
      );
    } else if (isInserting) {
      context.missing(_pinyinMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('sentence')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['sentence']!, _sentenceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {item};
  @override
  SavedWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedWord(
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      hanzi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hanzi'],
      )!,
      pinyin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pinyin'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence'],
      ),
    );
  }

  @override
  $SavedWordsTable createAlias(String alias) {
    return $SavedWordsTable(attachedDatabase, alias);
  }
}

class SavedWord extends DataClass implements Insertable<SavedWord> {
  final String item;
  final String hanzi;
  final String pinyin;
  final String meaning;
  final String? sentence;
  const SavedWord({
    required this.item,
    required this.hanzi,
    required this.pinyin,
    required this.meaning,
    this.sentence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item'] = Variable<String>(item);
    map['hanzi'] = Variable<String>(hanzi);
    map['pinyin'] = Variable<String>(pinyin);
    map['meaning'] = Variable<String>(meaning);
    if (!nullToAbsent || sentence != null) {
      map['sentence'] = Variable<String>(sentence);
    }
    return map;
  }

  SavedWordsCompanion toCompanion(bool nullToAbsent) {
    return SavedWordsCompanion(
      item: Value(item),
      hanzi: Value(hanzi),
      pinyin: Value(pinyin),
      meaning: Value(meaning),
      sentence: sentence == null && nullToAbsent
          ? const Value.absent()
          : Value(sentence),
    );
  }

  factory SavedWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedWord(
      item: serializer.fromJson<String>(json['item']),
      hanzi: serializer.fromJson<String>(json['hanzi']),
      pinyin: serializer.fromJson<String>(json['pinyin']),
      meaning: serializer.fromJson<String>(json['meaning']),
      sentence: serializer.fromJson<String?>(json['sentence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'item': serializer.toJson<String>(item),
      'hanzi': serializer.toJson<String>(hanzi),
      'pinyin': serializer.toJson<String>(pinyin),
      'meaning': serializer.toJson<String>(meaning),
      'sentence': serializer.toJson<String?>(sentence),
    };
  }

  SavedWord copyWith({
    String? item,
    String? hanzi,
    String? pinyin,
    String? meaning,
    Value<String?> sentence = const Value.absent(),
  }) => SavedWord(
    item: item ?? this.item,
    hanzi: hanzi ?? this.hanzi,
    pinyin: pinyin ?? this.pinyin,
    meaning: meaning ?? this.meaning,
    sentence: sentence.present ? sentence.value : this.sentence,
  );
  SavedWord copyWithCompanion(SavedWordsCompanion data) {
    return SavedWord(
      item: data.item.present ? data.item.value : this.item,
      hanzi: data.hanzi.present ? data.hanzi.value : this.hanzi,
      pinyin: data.pinyin.present ? data.pinyin.value : this.pinyin,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedWord(')
          ..write('item: $item, ')
          ..write('hanzi: $hanzi, ')
          ..write('pinyin: $pinyin, ')
          ..write('meaning: $meaning, ')
          ..write('sentence: $sentence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(item, hanzi, pinyin, meaning, sentence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedWord &&
          other.item == this.item &&
          other.hanzi == this.hanzi &&
          other.pinyin == this.pinyin &&
          other.meaning == this.meaning &&
          other.sentence == this.sentence);
}

class SavedWordsCompanion extends UpdateCompanion<SavedWord> {
  final Value<String> item;
  final Value<String> hanzi;
  final Value<String> pinyin;
  final Value<String> meaning;
  final Value<String?> sentence;
  final Value<int> rowid;
  const SavedWordsCompanion({
    this.item = const Value.absent(),
    this.hanzi = const Value.absent(),
    this.pinyin = const Value.absent(),
    this.meaning = const Value.absent(),
    this.sentence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedWordsCompanion.insert({
    required String item,
    required String hanzi,
    required String pinyin,
    required String meaning,
    this.sentence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : item = Value(item),
       hanzi = Value(hanzi),
       pinyin = Value(pinyin),
       meaning = Value(meaning);
  static Insertable<SavedWord> custom({
    Expression<String>? item,
    Expression<String>? hanzi,
    Expression<String>? pinyin,
    Expression<String>? meaning,
    Expression<String>? sentence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (item != null) 'item': item,
      if (hanzi != null) 'hanzi': hanzi,
      if (pinyin != null) 'pinyin': pinyin,
      if (meaning != null) 'meaning': meaning,
      if (sentence != null) 'sentence': sentence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedWordsCompanion copyWith({
    Value<String>? item,
    Value<String>? hanzi,
    Value<String>? pinyin,
    Value<String>? meaning,
    Value<String?>? sentence,
    Value<int>? rowid,
  }) {
    return SavedWordsCompanion(
      item: item ?? this.item,
      hanzi: hanzi ?? this.hanzi,
      pinyin: pinyin ?? this.pinyin,
      meaning: meaning ?? this.meaning,
      sentence: sentence ?? this.sentence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (hanzi.present) {
      map['hanzi'] = Variable<String>(hanzi.value);
    }
    if (pinyin.present) {
      map['pinyin'] = Variable<String>(pinyin.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (sentence.present) {
      map['sentence'] = Variable<String>(sentence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedWordsCompanion(')
          ..write('item: $item, ')
          ..write('hanzi: $hanzi, ')
          ..write('pinyin: $pinyin, ')
          ..write('meaning: $meaning, ')
          ..write('sentence: $sentence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportedTextsTable extends ImportedTexts
    with TableInfo<$ImportedTextsTable, ImportedText> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportedTextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedMeta = const VerificationMeta('added');
  @override
  late final GeneratedColumn<int> added = GeneratedColumn<int>(
    'added',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, content, added, finished];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imported_texts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportedText> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('added')) {
      context.handle(
        _addedMeta,
        added.isAcceptableOrUnknown(data['added']!, _addedMeta),
      );
    } else if (isInserting) {
      context.missing(_addedMeta);
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportedText map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportedText(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      added: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added'],
      )!,
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
    );
  }

  @override
  $ImportedTextsTable createAlias(String alias) {
    return $ImportedTextsTable(attachedDatabase, alias);
  }
}

class ImportedText extends DataClass implements Insertable<ImportedText> {
  final int id;
  final String title;
  final String content;
  final int added;
  final bool finished;
  const ImportedText({
    required this.id,
    required this.title,
    required this.content,
    required this.added,
    required this.finished,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['added'] = Variable<int>(added);
    map['finished'] = Variable<bool>(finished);
    return map;
  }

  ImportedTextsCompanion toCompanion(bool nullToAbsent) {
    return ImportedTextsCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      added: Value(added),
      finished: Value(finished),
    );
  }

  factory ImportedText.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportedText(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      added: serializer.fromJson<int>(json['added']),
      finished: serializer.fromJson<bool>(json['finished']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'added': serializer.toJson<int>(added),
      'finished': serializer.toJson<bool>(finished),
    };
  }

  ImportedText copyWith({
    int? id,
    String? title,
    String? content,
    int? added,
    bool? finished,
  }) => ImportedText(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    added: added ?? this.added,
    finished: finished ?? this.finished,
  );
  ImportedText copyWithCompanion(ImportedTextsCompanion data) {
    return ImportedText(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      added: data.added.present ? data.added.value : this.added,
      finished: data.finished.present ? data.finished.value : this.finished,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportedText(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('added: $added, ')
          ..write('finished: $finished')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, content, added, finished);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportedText &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.added == this.added &&
          other.finished == this.finished);
}

class ImportedTextsCompanion extends UpdateCompanion<ImportedText> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<int> added;
  final Value<bool> finished;
  const ImportedTextsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.added = const Value.absent(),
    this.finished = const Value.absent(),
  });
  ImportedTextsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String content,
    required int added,
    this.finished = const Value.absent(),
  }) : title = Value(title),
       content = Value(content),
       added = Value(added);
  static Insertable<ImportedText> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<int>? added,
    Expression<bool>? finished,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (added != null) 'added': added,
      if (finished != null) 'finished': finished,
    });
  }

  ImportedTextsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<int>? added,
    Value<bool>? finished,
  }) {
    return ImportedTextsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      added: added ?? this.added,
      finished: finished ?? this.finished,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (added.present) {
      map['added'] = Variable<int>(added.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportedTextsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('added: $added, ')
          ..write('finished: $finished')
          ..write(')'))
        .toString();
  }
}

class $ReviewAnswersTable extends ReviewAnswers
    with TableInfo<$ReviewAnswersTable, ReviewAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _deckMeta = const VerificationMeta('deck');
  @override
  late final GeneratedColumn<String> deck = GeneratedColumn<String>(
    'deck',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasRightMeta = const VerificationMeta(
    'wasRight',
  );
  @override
  late final GeneratedColumn<bool> wasRight = GeneratedColumn<bool>(
    'was_right',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_right" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, deck, item, day, wasRight];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck')) {
      context.handle(
        _deckMeta,
        deck.isAcceptableOrUnknown(data['deck']!, _deckMeta),
      );
    } else if (isInserting) {
      context.missing(_deckMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('was_right')) {
      context.handle(
        _wasRightMeta,
        wasRight.isAcceptableOrUnknown(data['was_right']!, _wasRightMeta),
      );
    } else if (isInserting) {
      context.missing(_wasRightMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deck: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      wasRight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_right'],
      )!,
    );
  }

  @override
  $ReviewAnswersTable createAlias(String alias) {
    return $ReviewAnswersTable(attachedDatabase, alias);
  }
}

class ReviewAnswer extends DataClass implements Insertable<ReviewAnswer> {
  final int id;
  final String deck;
  final String item;
  final int day;
  final bool wasRight;
  const ReviewAnswer({
    required this.id,
    required this.deck,
    required this.item,
    required this.day,
    required this.wasRight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deck'] = Variable<String>(deck);
    map['item'] = Variable<String>(item);
    map['day'] = Variable<int>(day);
    map['was_right'] = Variable<bool>(wasRight);
    return map;
  }

  ReviewAnswersCompanion toCompanion(bool nullToAbsent) {
    return ReviewAnswersCompanion(
      id: Value(id),
      deck: Value(deck),
      item: Value(item),
      day: Value(day),
      wasRight: Value(wasRight),
    );
  }

  factory ReviewAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewAnswer(
      id: serializer.fromJson<int>(json['id']),
      deck: serializer.fromJson<String>(json['deck']),
      item: serializer.fromJson<String>(json['item']),
      day: serializer.fromJson<int>(json['day']),
      wasRight: serializer.fromJson<bool>(json['wasRight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deck': serializer.toJson<String>(deck),
      'item': serializer.toJson<String>(item),
      'day': serializer.toJson<int>(day),
      'wasRight': serializer.toJson<bool>(wasRight),
    };
  }

  ReviewAnswer copyWith({
    int? id,
    String? deck,
    String? item,
    int? day,
    bool? wasRight,
  }) => ReviewAnswer(
    id: id ?? this.id,
    deck: deck ?? this.deck,
    item: item ?? this.item,
    day: day ?? this.day,
    wasRight: wasRight ?? this.wasRight,
  );
  ReviewAnswer copyWithCompanion(ReviewAnswersCompanion data) {
    return ReviewAnswer(
      id: data.id.present ? data.id.value : this.id,
      deck: data.deck.present ? data.deck.value : this.deck,
      item: data.item.present ? data.item.value : this.item,
      day: data.day.present ? data.day.value : this.day,
      wasRight: data.wasRight.present ? data.wasRight.value : this.wasRight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewAnswer(')
          ..write('id: $id, ')
          ..write('deck: $deck, ')
          ..write('item: $item, ')
          ..write('day: $day, ')
          ..write('wasRight: $wasRight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deck, item, day, wasRight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewAnswer &&
          other.id == this.id &&
          other.deck == this.deck &&
          other.item == this.item &&
          other.day == this.day &&
          other.wasRight == this.wasRight);
}

class ReviewAnswersCompanion extends UpdateCompanion<ReviewAnswer> {
  final Value<int> id;
  final Value<String> deck;
  final Value<String> item;
  final Value<int> day;
  final Value<bool> wasRight;
  const ReviewAnswersCompanion({
    this.id = const Value.absent(),
    this.deck = const Value.absent(),
    this.item = const Value.absent(),
    this.day = const Value.absent(),
    this.wasRight = const Value.absent(),
  });
  ReviewAnswersCompanion.insert({
    this.id = const Value.absent(),
    required String deck,
    required String item,
    required int day,
    required bool wasRight,
  }) : deck = Value(deck),
       item = Value(item),
       day = Value(day),
       wasRight = Value(wasRight);
  static Insertable<ReviewAnswer> custom({
    Expression<int>? id,
    Expression<String>? deck,
    Expression<String>? item,
    Expression<int>? day,
    Expression<bool>? wasRight,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deck != null) 'deck': deck,
      if (item != null) 'item': item,
      if (day != null) 'day': day,
      if (wasRight != null) 'was_right': wasRight,
    });
  }

  ReviewAnswersCompanion copyWith({
    Value<int>? id,
    Value<String>? deck,
    Value<String>? item,
    Value<int>? day,
    Value<bool>? wasRight,
  }) {
    return ReviewAnswersCompanion(
      id: id ?? this.id,
      deck: deck ?? this.deck,
      item: item ?? this.item,
      day: day ?? this.day,
      wasRight: wasRight ?? this.wasRight,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deck.present) {
      map['deck'] = Variable<String>(deck.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (wasRight.present) {
      map['was_right'] = Variable<bool>(wasRight.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewAnswersCompanion(')
          ..write('id: $id, ')
          ..write('deck: $deck, ')
          ..write('item: $item, ')
          ..write('day: $day, ')
          ..write('wasRight: $wasRight')
          ..write(')'))
        .toString();
  }
}

class $ScoresTable extends Scores with TableInfo<$ScoresTable, Score> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rightAnswersMeta = const VerificationMeta(
    'rightAnswers',
  );
  @override
  late final GeneratedColumn<int> rightAnswers = GeneratedColumn<int>(
    'right_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, item, rightAnswers, total];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Score> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('right_answers')) {
      context.handle(
        _rightAnswersMeta,
        rightAnswers.isAcceptableOrUnknown(
          data['right_answers']!,
          _rightAnswersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rightAnswersMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, item};
  @override
  Score map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Score(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      rightAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_answers'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  $ScoresTable createAlias(String alias) {
    return $ScoresTable(attachedDatabase, alias);
  }
}

class Score extends DataClass implements Insertable<Score> {
  final String kind;
  final String item;
  final int rightAnswers;
  final int total;
  const Score({
    required this.kind,
    required this.item,
    required this.rightAnswers,
    required this.total,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['item'] = Variable<String>(item);
    map['right_answers'] = Variable<int>(rightAnswers);
    map['total'] = Variable<int>(total);
    return map;
  }

  ScoresCompanion toCompanion(bool nullToAbsent) {
    return ScoresCompanion(
      kind: Value(kind),
      item: Value(item),
      rightAnswers: Value(rightAnswers),
      total: Value(total),
    );
  }

  factory Score.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Score(
      kind: serializer.fromJson<String>(json['kind']),
      item: serializer.fromJson<String>(json['item']),
      rightAnswers: serializer.fromJson<int>(json['rightAnswers']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'item': serializer.toJson<String>(item),
      'rightAnswers': serializer.toJson<int>(rightAnswers),
      'total': serializer.toJson<int>(total),
    };
  }

  Score copyWith({String? kind, String? item, int? rightAnswers, int? total}) =>
      Score(
        kind: kind ?? this.kind,
        item: item ?? this.item,
        rightAnswers: rightAnswers ?? this.rightAnswers,
        total: total ?? this.total,
      );
  Score copyWithCompanion(ScoresCompanion data) {
    return Score(
      kind: data.kind.present ? data.kind.value : this.kind,
      item: data.item.present ? data.item.value : this.item,
      rightAnswers: data.rightAnswers.present
          ? data.rightAnswers.value
          : this.rightAnswers,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Score(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('rightAnswers: $rightAnswers, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, item, rightAnswers, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Score &&
          other.kind == this.kind &&
          other.item == this.item &&
          other.rightAnswers == this.rightAnswers &&
          other.total == this.total);
}

class ScoresCompanion extends UpdateCompanion<Score> {
  final Value<String> kind;
  final Value<String> item;
  final Value<int> rightAnswers;
  final Value<int> total;
  final Value<int> rowid;
  const ScoresCompanion({
    this.kind = const Value.absent(),
    this.item = const Value.absent(),
    this.rightAnswers = const Value.absent(),
    this.total = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScoresCompanion.insert({
    required String kind,
    required String item,
    required int rightAnswers,
    required int total,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       item = Value(item),
       rightAnswers = Value(rightAnswers),
       total = Value(total);
  static Insertable<Score> custom({
    Expression<String>? kind,
    Expression<String>? item,
    Expression<int>? rightAnswers,
    Expression<int>? total,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (item != null) 'item': item,
      if (rightAnswers != null) 'right_answers': rightAnswers,
      if (total != null) 'total': total,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScoresCompanion copyWith({
    Value<String>? kind,
    Value<String>? item,
    Value<int>? rightAnswers,
    Value<int>? total,
    Value<int>? rowid,
  }) {
    return ScoresCompanion(
      kind: kind ?? this.kind,
      item: item ?? this.item,
      rightAnswers: rightAnswers ?? this.rightAnswers,
      total: total ?? this.total,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (rightAnswers.present) {
      map['right_answers'] = Variable<int>(rightAnswers.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScoresCompanion(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('rightAnswers: $rightAnswers, ')
          ..write('total: $total, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TalliesTable extends Tallies with TableInfo<$TalliesTable, Tally> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TalliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, item, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tallies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tally> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, item};
  @override
  Tally map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tally(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $TalliesTable createAlias(String alias) {
    return $TalliesTable(attachedDatabase, alias);
  }
}

class Tally extends DataClass implements Insertable<Tally> {
  final String kind;
  final String item;
  final int amount;
  const Tally({required this.kind, required this.item, required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['item'] = Variable<String>(item);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  TalliesCompanion toCompanion(bool nullToAbsent) {
    return TalliesCompanion(
      kind: Value(kind),
      item: Value(item),
      amount: Value(amount),
    );
  }

  factory Tally.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tally(
      kind: serializer.fromJson<String>(json['kind']),
      item: serializer.fromJson<String>(json['item']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'item': serializer.toJson<String>(item),
      'amount': serializer.toJson<int>(amount),
    };
  }

  Tally copyWith({String? kind, String? item, int? amount}) => Tally(
    kind: kind ?? this.kind,
    item: item ?? this.item,
    amount: amount ?? this.amount,
  );
  Tally copyWithCompanion(TalliesCompanion data) {
    return Tally(
      kind: data.kind.present ? data.kind.value : this.kind,
      item: data.item.present ? data.item.value : this.item,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tally(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, item, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tally &&
          other.kind == this.kind &&
          other.item == this.item &&
          other.amount == this.amount);
}

class TalliesCompanion extends UpdateCompanion<Tally> {
  final Value<String> kind;
  final Value<String> item;
  final Value<int> amount;
  final Value<int> rowid;
  const TalliesCompanion({
    this.kind = const Value.absent(),
    this.item = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TalliesCompanion.insert({
    required String kind,
    required String item,
    required int amount,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       item = Value(item),
       amount = Value(amount);
  static Insertable<Tally> custom({
    Expression<String>? kind,
    Expression<String>? item,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (item != null) 'item': item,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TalliesCompanion copyWith({
    Value<String>? kind,
    Value<String>? item,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return TalliesCompanion(
      kind: kind ?? this.kind,
      item: item ?? this.item,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TalliesCompanion(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayTotalsTable extends DayTotals
    with TableInfo<$DayTotalsTable, DayTotal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayTotalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, day, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_totals';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayTotal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, day};
  @override
  DayTotal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayTotal(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $DayTotalsTable createAlias(String alias) {
    return $DayTotalsTable(attachedDatabase, alias);
  }
}

class DayTotal extends DataClass implements Insertable<DayTotal> {
  final String kind;
  final String day;
  final int amount;
  const DayTotal({required this.kind, required this.day, required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['day'] = Variable<String>(day);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  DayTotalsCompanion toCompanion(bool nullToAbsent) {
    return DayTotalsCompanion(
      kind: Value(kind),
      day: Value(day),
      amount: Value(amount),
    );
  }

  factory DayTotal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayTotal(
      kind: serializer.fromJson<String>(json['kind']),
      day: serializer.fromJson<String>(json['day']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'day': serializer.toJson<String>(day),
      'amount': serializer.toJson<int>(amount),
    };
  }

  DayTotal copyWith({String? kind, String? day, int? amount}) => DayTotal(
    kind: kind ?? this.kind,
    day: day ?? this.day,
    amount: amount ?? this.amount,
  );
  DayTotal copyWithCompanion(DayTotalsCompanion data) {
    return DayTotal(
      kind: data.kind.present ? data.kind.value : this.kind,
      day: data.day.present ? data.day.value : this.day,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayTotal(')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, day, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayTotal &&
          other.kind == this.kind &&
          other.day == this.day &&
          other.amount == this.amount);
}

class DayTotalsCompanion extends UpdateCompanion<DayTotal> {
  final Value<String> kind;
  final Value<String> day;
  final Value<int> amount;
  final Value<int> rowid;
  const DayTotalsCompanion({
    this.kind = const Value.absent(),
    this.day = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayTotalsCompanion.insert({
    required String kind,
    required String day,
    required int amount,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       day = Value(day),
       amount = Value(amount);
  static Insertable<DayTotal> custom({
    Expression<String>? kind,
    Expression<String>? day,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (day != null) 'day': day,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayTotalsCompanion copyWith({
    Value<String>? kind,
    Value<String>? day,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return DayTotalsCompanion(
      kind: kind ?? this.kind,
      day: day ?? this.day,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayTotalsCompanion(')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListItemsTable extends ListItems
    with TableInfo<$ListItemsTable, ListItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _listMeta = const VerificationMeta('list');
  @override
  late final GeneratedColumn<String> list = GeneratedColumn<String>(
    'list',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [list, item, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('list')) {
      context.handle(
        _listMeta,
        list.isAcceptableOrUnknown(data['list']!, _listMeta),
      );
    } else if (isInserting) {
      context.missing(_listMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {list, item};
  @override
  ListItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListItem(
      list: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ListItemsTable createAlias(String alias) {
    return $ListItemsTable(attachedDatabase, alias);
  }
}

class ListItem extends DataClass implements Insertable<ListItem> {
  final String list;
  final String item;
  final int position;
  const ListItem({
    required this.list,
    required this.item,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['list'] = Variable<String>(list);
    map['item'] = Variable<String>(item);
    map['position'] = Variable<int>(position);
    return map;
  }

  ListItemsCompanion toCompanion(bool nullToAbsent) {
    return ListItemsCompanion(
      list: Value(list),
      item: Value(item),
      position: Value(position),
    );
  }

  factory ListItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListItem(
      list: serializer.fromJson<String>(json['list']),
      item: serializer.fromJson<String>(json['item']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'list': serializer.toJson<String>(list),
      'item': serializer.toJson<String>(item),
      'position': serializer.toJson<int>(position),
    };
  }

  ListItem copyWith({String? list, String? item, int? position}) => ListItem(
    list: list ?? this.list,
    item: item ?? this.item,
    position: position ?? this.position,
  );
  ListItem copyWithCompanion(ListItemsCompanion data) {
    return ListItem(
      list: data.list.present ? data.list.value : this.list,
      item: data.item.present ? data.item.value : this.item,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListItem(')
          ..write('list: $list, ')
          ..write('item: $item, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(list, item, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListItem &&
          other.list == this.list &&
          other.item == this.item &&
          other.position == this.position);
}

class ListItemsCompanion extends UpdateCompanion<ListItem> {
  final Value<String> list;
  final Value<String> item;
  final Value<int> position;
  final Value<int> rowid;
  const ListItemsCompanion({
    this.list = const Value.absent(),
    this.item = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListItemsCompanion.insert({
    required String list,
    required String item,
    required int position,
    this.rowid = const Value.absent(),
  }) : list = Value(list),
       item = Value(item),
       position = Value(position);
  static Insertable<ListItem> custom({
    Expression<String>? list,
    Expression<String>? item,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (list != null) 'list': list,
      if (item != null) 'item': item,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListItemsCompanion copyWith({
    Value<String>? list,
    Value<String>? item,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ListItemsCompanion(
      list: list ?? this.list,
      item: item ?? this.item,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (list.present) {
      map['list'] = Variable<String>(list.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsCompanion(')
          ..write('list: $list, ')
          ..write('item: $item, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedValuesTable extends SavedValues
    with TableInfo<$SavedValuesTable, SavedValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SavedValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedValue(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $SavedValuesTable createAlias(String alias) {
    return $SavedValuesTable(attachedDatabase, alias);
  }
}

class SavedValue extends DataClass implements Insertable<SavedValue> {
  final String name;
  final String json;
  const SavedValue({required this.name, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['json'] = Variable<String>(json);
    return map;
  }

  SavedValuesCompanion toCompanion(bool nullToAbsent) {
    return SavedValuesCompanion(name: Value(name), json: Value(json));
  }

  factory SavedValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedValue(
      name: serializer.fromJson<String>(json['name']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'json': serializer.toJson<String>(json),
    };
  }

  SavedValue copyWith({String? name, String? json}) =>
      SavedValue(name: name ?? this.name, json: json ?? this.json);
  SavedValue copyWithCompanion(SavedValuesCompanion data) {
    return SavedValue(
      name: data.name.present ? data.name.value : this.name,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedValue(')
          ..write('name: $name, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedValue &&
          other.name == this.name &&
          other.json == this.json);
}

class SavedValuesCompanion extends UpdateCompanion<SavedValue> {
  final Value<String> name;
  final Value<String> json;
  final Value<int> rowid;
  const SavedValuesCompanion({
    this.name = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedValuesCompanion.insert({
    required String name,
    required String json,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       json = Value(json);
  static Insertable<SavedValue> custom({
    Expression<String>? name,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedValuesCompanion copyWith({
    Value<String>? name,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return SavedValuesCompanion(
      name: name ?? this.name,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedValuesCompanion(')
          ..write('name: $name, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ReviewCardsTable reviewCards = $ReviewCardsTable(this);
  late final $SavedWordsTable savedWords = $SavedWordsTable(this);
  late final $ImportedTextsTable importedTexts = $ImportedTextsTable(this);
  late final $ReviewAnswersTable reviewAnswers = $ReviewAnswersTable(this);
  late final $ScoresTable scores = $ScoresTable(this);
  late final $TalliesTable tallies = $TalliesTable(this);
  late final $DayTotalsTable dayTotals = $DayTotalsTable(this);
  late final $ListItemsTable listItems = $ListItemsTable(this);
  late final $SavedValuesTable savedValues = $SavedValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    reviewCards,
    savedWords,
    importedTexts,
    reviewAnswers,
    scores,
    tallies,
    dayTotals,
    listItems,
    savedValues,
  ];
}

typedef $$ReviewCardsTableCreateCompanionBuilder =
    ReviewCardsCompanion Function({
      required String deck,
      required String item,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> last,
      required int due,
      Value<int> reps,
      Value<int> lapses,
      Value<int> rowid,
    });
typedef $$ReviewCardsTableUpdateCompanionBuilder =
    ReviewCardsCompanion Function({
      Value<String> deck,
      Value<String> item,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<int?> last,
      Value<int> due,
      Value<int> reps,
      Value<int> lapses,
      Value<int> rowid,
    });

class $$ReviewCardsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewCardsTable> {
  $$ReviewCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deck =>
      $composableBuilder(column: $table.deck, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get last =>
      $composableBuilder(column: $table.last, builder: (column) => column);

  GeneratedColumn<int> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);
}

class $$ReviewCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewCardsTable,
          ReviewCard,
          $$ReviewCardsTableFilterComposer,
          $$ReviewCardsTableOrderingComposer,
          $$ReviewCardsTableAnnotationComposer,
          $$ReviewCardsTableCreateCompanionBuilder,
          $$ReviewCardsTableUpdateCompanionBuilder,
          (
            ReviewCard,
            BaseReferences<_$AppDatabase, $ReviewCardsTable, ReviewCard>,
          ),
          ReviewCard,
          PrefetchHooks Function()
        > {
  $$ReviewCardsTableTableManager(_$AppDatabase db, $ReviewCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deck = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> last = const Value.absent(),
                Value<int> due = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewCardsCompanion(
                deck: deck,
                item: item,
                stability: stability,
                difficulty: difficulty,
                last: last,
                due: due,
                reps: reps,
                lapses: lapses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deck,
                required String item,
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int?> last = const Value.absent(),
                required int due,
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewCardsCompanion.insert(
                deck: deck,
                item: item,
                stability: stability,
                difficulty: difficulty,
                last: last,
                due: due,
                reps: reps,
                lapses: lapses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewCardsTable, ReviewCard>(table),
                  BaseReferences<_$AppDatabase, $ReviewCardsTable, ReviewCard>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewCardsTable,
      ReviewCard,
      $$ReviewCardsTableFilterComposer,
      $$ReviewCardsTableOrderingComposer,
      $$ReviewCardsTableAnnotationComposer,
      $$ReviewCardsTableCreateCompanionBuilder,
      $$ReviewCardsTableUpdateCompanionBuilder,
      (
        ReviewCard,
        BaseReferences<_$AppDatabase, $ReviewCardsTable, ReviewCard>,
      ),
      ReviewCard,
      PrefetchHooks Function()
    >;
typedef $$SavedWordsTableCreateCompanionBuilder = SavedWordsCompanion Function({
  required String item,
  required String hanzi,
  required String pinyin,
  required String meaning,
  Value<String?> sentence,
  Value<int> rowid,
});
typedef $$SavedWordsTableUpdateCompanionBuilder = SavedWordsCompanion Function({
  Value<String> item,
  Value<String> hanzi,
  Value<String> pinyin,
  Value<String> meaning,
  Value<String?> sentence,
  Value<int> rowid,
});

class $$SavedWordsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hanzi => $composableBuilder(
    column: $table.hanzi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinyin => $composableBuilder(
    column: $table.pinyin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hanzi => $composableBuilder(
    column: $table.hanzi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinyin => $composableBuilder(
    column: $table.pinyin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get hanzi =>
      $composableBuilder(column: $table.hanzi, builder: (column) => column);

  GeneratedColumn<String> get pinyin =>
      $composableBuilder(column: $table.pinyin, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);
}

class $$SavedWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedWordsTable,
          SavedWord,
          $$SavedWordsTableFilterComposer,
          $$SavedWordsTableOrderingComposer,
          $$SavedWordsTableAnnotationComposer,
          $$SavedWordsTableCreateCompanionBuilder,
          $$SavedWordsTableUpdateCompanionBuilder,
          (
            SavedWord,
            BaseReferences<_$AppDatabase, $SavedWordsTable, SavedWord>,
          ),
          SavedWord,
          PrefetchHooks Function()
        > {
  $$SavedWordsTableTableManager(_$AppDatabase db, $SavedWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> item = const Value.absent(),
                Value<String> hanzi = const Value.absent(),
                Value<String> pinyin = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String?> sentence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedWordsCompanion(
                item: item,
                hanzi: hanzi,
                pinyin: pinyin,
                meaning: meaning,
                sentence: sentence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String item,
                required String hanzi,
                required String pinyin,
                required String meaning,
                Value<String?> sentence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedWordsCompanion.insert(
                item: item,
                hanzi: hanzi,
                pinyin: pinyin,
                meaning: meaning,
                sentence: sentence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedWordsTable, SavedWord>(table),
                  BaseReferences<_$AppDatabase, $SavedWordsTable, SavedWord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedWordsTable,
      SavedWord,
      $$SavedWordsTableFilterComposer,
      $$SavedWordsTableOrderingComposer,
      $$SavedWordsTableAnnotationComposer,
      $$SavedWordsTableCreateCompanionBuilder,
      $$SavedWordsTableUpdateCompanionBuilder,
      (SavedWord, BaseReferences<_$AppDatabase, $SavedWordsTable, SavedWord>),
      SavedWord,
      PrefetchHooks Function()
    >;
typedef $$ImportedTextsTableCreateCompanionBuilder =
    ImportedTextsCompanion Function({
      Value<int> id,
      required String title,
      required String content,
      required int added,
      Value<bool> finished,
    });
typedef $$ImportedTextsTableUpdateCompanionBuilder =
    ImportedTextsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<int> added,
      Value<bool> finished,
    });

class $$ImportedTextsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportedTextsTable> {
  $$ImportedTextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get added => $composableBuilder(
    column: $table.added,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportedTextsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportedTextsTable> {
  $$ImportedTextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get added => $composableBuilder(
    column: $table.added,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportedTextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportedTextsTable> {
  $$ImportedTextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get added =>
      $composableBuilder(column: $table.added, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);
}

class $$ImportedTextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportedTextsTable,
          ImportedText,
          $$ImportedTextsTableFilterComposer,
          $$ImportedTextsTableOrderingComposer,
          $$ImportedTextsTableAnnotationComposer,
          $$ImportedTextsTableCreateCompanionBuilder,
          $$ImportedTextsTableUpdateCompanionBuilder,
          (
            ImportedText,
            BaseReferences<_$AppDatabase, $ImportedTextsTable, ImportedText>,
          ),
          ImportedText,
          PrefetchHooks Function()
        > {
  $$ImportedTextsTableTableManager(_$AppDatabase db, $ImportedTextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportedTextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportedTextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportedTextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> added = const Value.absent(),
                Value<bool> finished = const Value.absent(),
              }) => ImportedTextsCompanion(
                id: id,
                title: title,
                content: content,
                added: added,
                finished: finished,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String content,
                required int added,
                Value<bool> finished = const Value.absent(),
              }) => ImportedTextsCompanion.insert(
                id: id,
                title: title,
                content: content,
                added: added,
                finished: finished,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportedTextsTable, ImportedText>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportedTextsTable,
                    ImportedText
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportedTextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportedTextsTable,
      ImportedText,
      $$ImportedTextsTableFilterComposer,
      $$ImportedTextsTableOrderingComposer,
      $$ImportedTextsTableAnnotationComposer,
      $$ImportedTextsTableCreateCompanionBuilder,
      $$ImportedTextsTableUpdateCompanionBuilder,
      (
        ImportedText,
        BaseReferences<_$AppDatabase, $ImportedTextsTable, ImportedText>,
      ),
      ImportedText,
      PrefetchHooks Function()
    >;
typedef $$ReviewAnswersTableCreateCompanionBuilder =
    ReviewAnswersCompanion Function({
      Value<int> id,
      required String deck,
      required String item,
      required int day,
      required bool wasRight,
    });
typedef $$ReviewAnswersTableUpdateCompanionBuilder =
    ReviewAnswersCompanion Function({
      Value<int> id,
      Value<String> deck,
      Value<String> item,
      Value<int> day,
      Value<bool> wasRight,
    });

class $$ReviewAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewAnswersTable> {
  $$ReviewAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasRight => $composableBuilder(
    column: $table.wasRight,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewAnswersTable> {
  $$ReviewAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deck => $composableBuilder(
    column: $table.deck,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasRight => $composableBuilder(
    column: $table.wasRight,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewAnswersTable> {
  $$ReviewAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deck =>
      $composableBuilder(column: $table.deck, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get wasRight =>
      $composableBuilder(column: $table.wasRight, builder: (column) => column);
}

class $$ReviewAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewAnswersTable,
          ReviewAnswer,
          $$ReviewAnswersTableFilterComposer,
          $$ReviewAnswersTableOrderingComposer,
          $$ReviewAnswersTableAnnotationComposer,
          $$ReviewAnswersTableCreateCompanionBuilder,
          $$ReviewAnswersTableUpdateCompanionBuilder,
          (
            ReviewAnswer,
            BaseReferences<_$AppDatabase, $ReviewAnswersTable, ReviewAnswer>,
          ),
          ReviewAnswer,
          PrefetchHooks Function()
        > {
  $$ReviewAnswersTableTableManager(_$AppDatabase db, $ReviewAnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deck = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<bool> wasRight = const Value.absent(),
              }) => ReviewAnswersCompanion(
                id: id,
                deck: deck,
                item: item,
                day: day,
                wasRight: wasRight,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deck,
                required String item,
                required int day,
                required bool wasRight,
              }) => ReviewAnswersCompanion.insert(
                id: id,
                deck: deck,
                item: item,
                day: day,
                wasRight: wasRight,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewAnswersTable, ReviewAnswer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReviewAnswersTable,
                    ReviewAnswer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewAnswersTable,
      ReviewAnswer,
      $$ReviewAnswersTableFilterComposer,
      $$ReviewAnswersTableOrderingComposer,
      $$ReviewAnswersTableAnnotationComposer,
      $$ReviewAnswersTableCreateCompanionBuilder,
      $$ReviewAnswersTableUpdateCompanionBuilder,
      (
        ReviewAnswer,
        BaseReferences<_$AppDatabase, $ReviewAnswersTable, ReviewAnswer>,
      ),
      ReviewAnswer,
      PrefetchHooks Function()
    >;
typedef $$ScoresTableCreateCompanionBuilder = ScoresCompanion Function({
  required String kind,
  required String item,
  required int rightAnswers,
  required int total,
  Value<int> rowid,
});
typedef $$ScoresTableUpdateCompanionBuilder = ScoresCompanion Function({
  Value<String> kind,
  Value<String> item,
  Value<int> rightAnswers,
  Value<int> total,
  Value<int> rowid,
});

class $$ScoresTableFilterComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightAnswers => $composableBuilder(
    column: $table.rightAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightAnswers => $composableBuilder(
    column: $table.rightAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get rightAnswers => $composableBuilder(
    column: $table.rightAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);
}

class $$ScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScoresTable,
          Score,
          $$ScoresTableFilterComposer,
          $$ScoresTableOrderingComposer,
          $$ScoresTableAnnotationComposer,
          $$ScoresTableCreateCompanionBuilder,
          $$ScoresTableUpdateCompanionBuilder,
          (Score, BaseReferences<_$AppDatabase, $ScoresTable, Score>),
          Score,
          PrefetchHooks Function()
        > {
  $$ScoresTableTableManager(_$AppDatabase db, $ScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> rightAnswers = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScoresCompanion(
                kind: kind,
                item: item,
                rightAnswers: rightAnswers,
                total: total,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String item,
                required int rightAnswers,
                required int total,
                Value<int> rowid = const Value.absent(),
              }) => ScoresCompanion.insert(
                kind: kind,
                item: item,
                rightAnswers: rightAnswers,
                total: total,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScoresTable, Score>(table),
                  BaseReferences<_$AppDatabase, $ScoresTable, Score>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScoresTable,
      Score,
      $$ScoresTableFilterComposer,
      $$ScoresTableOrderingComposer,
      $$ScoresTableAnnotationComposer,
      $$ScoresTableCreateCompanionBuilder,
      $$ScoresTableUpdateCompanionBuilder,
      (Score, BaseReferences<_$AppDatabase, $ScoresTable, Score>),
      Score,
      PrefetchHooks Function()
    >;
typedef $$TalliesTableCreateCompanionBuilder = TalliesCompanion Function({
  required String kind,
  required String item,
  required int amount,
  Value<int> rowid,
});
typedef $$TalliesTableUpdateCompanionBuilder = TalliesCompanion Function({
  Value<String> kind,
  Value<String> item,
  Value<int> amount,
  Value<int> rowid,
});

class $$TalliesTableFilterComposer
    extends Composer<_$AppDatabase, $TalliesTable> {
  $$TalliesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TalliesTableOrderingComposer
    extends Composer<_$AppDatabase, $TalliesTable> {
  $$TalliesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TalliesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TalliesTable> {
  $$TalliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$TalliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TalliesTable,
          Tally,
          $$TalliesTableFilterComposer,
          $$TalliesTableOrderingComposer,
          $$TalliesTableAnnotationComposer,
          $$TalliesTableCreateCompanionBuilder,
          $$TalliesTableUpdateCompanionBuilder,
          (Tally, BaseReferences<_$AppDatabase, $TalliesTable, Tally>),
          Tally,
          PrefetchHooks Function()
        > {
  $$TalliesTableTableManager(_$AppDatabase db, $TalliesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TalliesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TalliesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TalliesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TalliesCompanion(
                kind: kind,
                item: item,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String item,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => TalliesCompanion.insert(
                kind: kind,
                item: item,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TalliesTable, Tally>(table),
                  BaseReferences<_$AppDatabase, $TalliesTable, Tally>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TalliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TalliesTable,
      Tally,
      $$TalliesTableFilterComposer,
      $$TalliesTableOrderingComposer,
      $$TalliesTableAnnotationComposer,
      $$TalliesTableCreateCompanionBuilder,
      $$TalliesTableUpdateCompanionBuilder,
      (Tally, BaseReferences<_$AppDatabase, $TalliesTable, Tally>),
      Tally,
      PrefetchHooks Function()
    >;
typedef $$DayTotalsTableCreateCompanionBuilder = DayTotalsCompanion Function({
  required String kind,
  required String day,
  required int amount,
  Value<int> rowid,
});
typedef $$DayTotalsTableUpdateCompanionBuilder = DayTotalsCompanion Function({
  Value<String> kind,
  Value<String> day,
  Value<int> amount,
  Value<int> rowid,
});

class $$DayTotalsTableFilterComposer
    extends Composer<_$AppDatabase, $DayTotalsTable> {
  $$DayTotalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayTotalsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayTotalsTable> {
  $$DayTotalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayTotalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayTotalsTable> {
  $$DayTotalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$DayTotalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayTotalsTable,
          DayTotal,
          $$DayTotalsTableFilterComposer,
          $$DayTotalsTableOrderingComposer,
          $$DayTotalsTableAnnotationComposer,
          $$DayTotalsTableCreateCompanionBuilder,
          $$DayTotalsTableUpdateCompanionBuilder,
          (DayTotal, BaseReferences<_$AppDatabase, $DayTotalsTable, DayTotal>),
          DayTotal,
          PrefetchHooks Function()
        > {
  $$DayTotalsTableTableManager(_$AppDatabase db, $DayTotalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayTotalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayTotalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayTotalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayTotalsCompanion(
                kind: kind,
                day: day,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String day,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => DayTotalsCompanion.insert(
                kind: kind,
                day: day,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayTotalsTable, DayTotal>(table),
                  BaseReferences<_$AppDatabase, $DayTotalsTable, DayTotal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayTotalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayTotalsTable,
      DayTotal,
      $$DayTotalsTableFilterComposer,
      $$DayTotalsTableOrderingComposer,
      $$DayTotalsTableAnnotationComposer,
      $$DayTotalsTableCreateCompanionBuilder,
      $$DayTotalsTableUpdateCompanionBuilder,
      (DayTotal, BaseReferences<_$AppDatabase, $DayTotalsTable, DayTotal>),
      DayTotal,
      PrefetchHooks Function()
    >;
typedef $$ListItemsTableCreateCompanionBuilder = ListItemsCompanion Function({
  required String list,
  required String item,
  required int position,
  Value<int> rowid,
});
typedef $$ListItemsTableUpdateCompanionBuilder = ListItemsCompanion Function({
  Value<String> list,
  Value<String> item,
  Value<int> position,
  Value<int> rowid,
});

class $$ListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get list => $composableBuilder(
    column: $table.list,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get list => $composableBuilder(
    column: $table.list,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListItemsTable> {
  $$ListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get list =>
      $composableBuilder(column: $table.list, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListItemsTable,
          ListItem,
          $$ListItemsTableFilterComposer,
          $$ListItemsTableOrderingComposer,
          $$ListItemsTableAnnotationComposer,
          $$ListItemsTableCreateCompanionBuilder,
          $$ListItemsTableUpdateCompanionBuilder,
          (ListItem, BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>),
          ListItem,
          PrefetchHooks Function()
        > {
  $$ListItemsTableTableManager(_$AppDatabase db, $ListItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> list = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion(
                list: list,
                item: item,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String list,
                required String item,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => ListItemsCompanion.insert(
                list: list,
                item: item,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTable, ListItem>(table),
                  BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListItemsTable,
      ListItem,
      $$ListItemsTableFilterComposer,
      $$ListItemsTableOrderingComposer,
      $$ListItemsTableAnnotationComposer,
      $$ListItemsTableCreateCompanionBuilder,
      $$ListItemsTableUpdateCompanionBuilder,
      (ListItem, BaseReferences<_$AppDatabase, $ListItemsTable, ListItem>),
      ListItem,
      PrefetchHooks Function()
    >;
typedef $$SavedValuesTableCreateCompanionBuilder =
    SavedValuesCompanion Function({
      required String name,
      required String json,
      Value<int> rowid,
    });
typedef $$SavedValuesTableUpdateCompanionBuilder =
    SavedValuesCompanion Function({
      Value<String> name,
      Value<String> json,
      Value<int> rowid,
    });

class $$SavedValuesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedValuesTable> {
  $$SavedValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$SavedValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedValuesTable,
          SavedValue,
          $$SavedValuesTableFilterComposer,
          $$SavedValuesTableOrderingComposer,
          $$SavedValuesTableAnnotationComposer,
          $$SavedValuesTableCreateCompanionBuilder,
          $$SavedValuesTableUpdateCompanionBuilder,
          (
            SavedValue,
            BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>,
          ),
          SavedValue,
          PrefetchHooks Function()
        > {
  $$SavedValuesTableTableManager(_$AppDatabase db, $SavedValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedValuesCompanion(name: name, json: json, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => SavedValuesCompanion.insert(
                name: name,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedValuesTable, SavedValue>(table),
                  BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedValuesTable,
      SavedValue,
      $$SavedValuesTableFilterComposer,
      $$SavedValuesTableOrderingComposer,
      $$SavedValuesTableAnnotationComposer,
      $$SavedValuesTableCreateCompanionBuilder,
      $$SavedValuesTableUpdateCompanionBuilder,
      (
        SavedValue,
        BaseReferences<_$AppDatabase, $SavedValuesTable, SavedValue>,
      ),
      SavedValue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ReviewCardsTableTableManager get reviewCards =>
      $$ReviewCardsTableTableManager(_db, _db.reviewCards);
  $$SavedWordsTableTableManager get savedWords =>
      $$SavedWordsTableTableManager(_db, _db.savedWords);
  $$ImportedTextsTableTableManager get importedTexts =>
      $$ImportedTextsTableTableManager(_db, _db.importedTexts);
  $$ReviewAnswersTableTableManager get reviewAnswers =>
      $$ReviewAnswersTableTableManager(_db, _db.reviewAnswers);
  $$ScoresTableTableManager get scores =>
      $$ScoresTableTableManager(_db, _db.scores);
  $$TalliesTableTableManager get tallies =>
      $$TalliesTableTableManager(_db, _db.tallies);
  $$DayTotalsTableTableManager get dayTotals =>
      $$DayTotalsTableTableManager(_db, _db.dayTotals);
  $$ListItemsTableTableManager get listItems =>
      $$ListItemsTableTableManager(_db, _db.listItems);
  $$SavedValuesTableTableManager get savedValues =>
      $$SavedValuesTableTableManager(_db, _db.savedValues);
}

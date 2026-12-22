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
  static const VerificationMeta _boxMeta = const VerificationMeta('box');
  @override
  late final GeneratedColumn<int> box = GeneratedColumn<int>(
    'box',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [deck, item, box, due];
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
    if (data.containsKey('box')) {
      context.handle(
        _boxMeta,
        box.isAcceptableOrUnknown(data['box']!, _boxMeta),
      );
    } else if (isInserting) {
      context.missing(_boxMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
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
      box: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}box'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due'],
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
  final int box;
  final int due;
  const ReviewCard({
    required this.deck,
    required this.item,
    required this.box,
    required this.due,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deck'] = Variable<String>(deck);
    map['item'] = Variable<String>(item);
    map['box'] = Variable<int>(box);
    map['due'] = Variable<int>(due);
    return map;
  }

  ReviewCardsCompanion toCompanion(bool nullToAbsent) {
    return ReviewCardsCompanion(
      deck: Value(deck),
      item: Value(item),
      box: Value(box),
      due: Value(due),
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
      box: serializer.fromJson<int>(json['box']),
      due: serializer.fromJson<int>(json['due']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deck': serializer.toJson<String>(deck),
      'item': serializer.toJson<String>(item),
      'box': serializer.toJson<int>(box),
      'due': serializer.toJson<int>(due),
    };
  }

  ReviewCard copyWith({String? deck, String? item, int? box, int? due}) =>
      ReviewCard(
        deck: deck ?? this.deck,
        item: item ?? this.item,
        box: box ?? this.box,
        due: due ?? this.due,
      );
  ReviewCard copyWithCompanion(ReviewCardsCompanion data) {
    return ReviewCard(
      deck: data.deck.present ? data.deck.value : this.deck,
      item: data.item.present ? data.item.value : this.item,
      box: data.box.present ? data.box.value : this.box,
      due: data.due.present ? data.due.value : this.due,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewCard(')
          ..write('deck: $deck, ')
          ..write('item: $item, ')
          ..write('box: $box, ')
          ..write('due: $due')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deck, item, box, due);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewCard &&
          other.deck == this.deck &&
          other.item == this.item &&
          other.box == this.box &&
          other.due == this.due);
}

class ReviewCardsCompanion extends UpdateCompanion<ReviewCard> {
  final Value<String> deck;
  final Value<String> item;
  final Value<int> box;
  final Value<int> due;
  final Value<int> rowid;
  const ReviewCardsCompanion({
    this.deck = const Value.absent(),
    this.item = const Value.absent(),
    this.box = const Value.absent(),
    this.due = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewCardsCompanion.insert({
    required String deck,
    required String item,
    required int box,
    required int due,
    this.rowid = const Value.absent(),
  }) : deck = Value(deck),
       item = Value(item),
       box = Value(box),
       due = Value(due);
  static Insertable<ReviewCard> custom({
    Expression<String>? deck,
    Expression<String>? item,
    Expression<int>? box,
    Expression<int>? due,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deck != null) 'deck': deck,
      if (item != null) 'item': item,
      if (box != null) 'box': box,
      if (due != null) 'due': due,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewCardsCompanion copyWith({
    Value<String>? deck,
    Value<String>? item,
    Value<int>? box,
    Value<int>? due,
    Value<int>? rowid,
  }) {
    return ReviewCardsCompanion(
      deck: deck ?? this.deck,
      item: item ?? this.item,
      box: box ?? this.box,
      due: due ?? this.due,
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
    if (box.present) {
      map['box'] = Variable<int>(box.value);
    }
    if (due.present) {
      map['due'] = Variable<int>(due.value);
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
          ..write('box: $box, ')
          ..write('due: $due, ')
          ..write('rowid: $rowid')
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
      required int box,
      required int due,
      Value<int> rowid,
    });
typedef $$ReviewCardsTableUpdateCompanionBuilder =
    ReviewCardsCompanion Function({
      Value<String> deck,
      Value<String> item,
      Value<int> box,
      Value<int> due,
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

  ColumnFilters<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get due => $composableBuilder(
    column: $table.due,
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

  ColumnOrderings<int> get box => $composableBuilder(
    column: $table.box,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get due => $composableBuilder(
    column: $table.due,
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

  GeneratedColumn<int> get box =>
      $composableBuilder(column: $table.box, builder: (column) => column);

  GeneratedColumn<int> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);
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
                Value<int> box = const Value.absent(),
                Value<int> due = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewCardsCompanion(
                deck: deck,
                item: item,
                box: box,
                due: due,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deck,
                required String item,
                required int box,
                required int due,
                Value<int> rowid = const Value.absent(),
              }) => ReviewCardsCompanion.insert(
                deck: deck,
                item: item,
                box: box,
                due: due,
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

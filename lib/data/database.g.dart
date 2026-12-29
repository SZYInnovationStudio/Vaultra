// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _issuerMeta = const VerificationMeta('issuer');
  @override
  late final GeneratedColumn<String> issuer = GeneratedColumn<String>(
    'issuer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  @override
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _algorithmMeta = const VerificationMeta(
    'algorithm',
  );
  @override
  late final GeneratedColumn<String> algorithm = GeneratedColumn<String>(
    'algorithm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _digitsMeta = const VerificationMeta('digits');
  @override
  late final GeneratedColumn<int> digits = GeneratedColumn<int>(
    'digits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<int> period = GeneratedColumn<int>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sealedKeyMeta = const VerificationMeta(
    'sealedKey',
  );
  @override
  late final GeneratedColumn<String> sealedKey = GeneratedColumn<String>(
    'sealed_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    account,
    issuer,
    folder,
    algorithm,
    digits,
    period,
    favorite,
    pinned,
    uses,
    sealedKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    } else if (isInserting) {
      context.missing(_accountMeta);
    }
    if (data.containsKey('issuer')) {
      context.handle(
        _issuerMeta,
        issuer.isAcceptableOrUnknown(data['issuer']!, _issuerMeta),
      );
    } else if (isInserting) {
      context.missing(_issuerMeta);
    }
    if (data.containsKey('folder')) {
      context.handle(
        _folderMeta,
        folder.isAcceptableOrUnknown(data['folder']!, _folderMeta),
      );
    } else if (isInserting) {
      context.missing(_folderMeta);
    }
    if (data.containsKey('algorithm')) {
      context.handle(
        _algorithmMeta,
        algorithm.isAcceptableOrUnknown(data['algorithm']!, _algorithmMeta),
      );
    } else if (isInserting) {
      context.missing(_algorithmMeta);
    }
    if (data.containsKey('digits')) {
      context.handle(
        _digitsMeta,
        digits.isAcceptableOrUnknown(data['digits']!, _digitsMeta),
      );
    } else if (isInserting) {
      context.missing(_digitsMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    } else if (isInserting) {
      context.missing(_favoriteMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    } else if (isInserting) {
      context.missing(_pinnedMeta);
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    } else if (isInserting) {
      context.missing(_usesMeta);
    }
    if (data.containsKey('sealed_key')) {
      context.handle(
        _sealedKeyMeta,
        sealedKey.isAcceptableOrUnknown(data['sealed_key']!, _sealedKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sealedKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      issuer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issuer'],
      )!,
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      )!,
      algorithm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algorithm'],
      )!,
      digits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}digits'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      sealedKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sealed_key'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String account;
  final String issuer;
  final String folder;
  final String algorithm;
  final int digits;
  final int period;
  final bool favorite;
  final bool pinned;
  final int uses;
  final String sealedKey;
  const Account({
    required this.id,
    required this.account,
    required this.issuer,
    required this.folder,
    required this.algorithm,
    required this.digits,
    required this.period,
    required this.favorite,
    required this.pinned,
    required this.uses,
    required this.sealedKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account'] = Variable<String>(account);
    map['issuer'] = Variable<String>(issuer);
    map['folder'] = Variable<String>(folder);
    map['algorithm'] = Variable<String>(algorithm);
    map['digits'] = Variable<int>(digits);
    map['period'] = Variable<int>(period);
    map['favorite'] = Variable<bool>(favorite);
    map['pinned'] = Variable<bool>(pinned);
    map['uses'] = Variable<int>(uses);
    map['sealed_key'] = Variable<String>(sealedKey);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      account: Value(account),
      issuer: Value(issuer),
      folder: Value(folder),
      algorithm: Value(algorithm),
      digits: Value(digits),
      period: Value(period),
      favorite: Value(favorite),
      pinned: Value(pinned),
      uses: Value(uses),
      sealedKey: Value(sealedKey),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      account: serializer.fromJson<String>(json['account']),
      issuer: serializer.fromJson<String>(json['issuer']),
      folder: serializer.fromJson<String>(json['folder']),
      algorithm: serializer.fromJson<String>(json['algorithm']),
      digits: serializer.fromJson<int>(json['digits']),
      period: serializer.fromJson<int>(json['period']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      uses: serializer.fromJson<int>(json['uses']),
      sealedKey: serializer.fromJson<String>(json['sealedKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'account': serializer.toJson<String>(account),
      'issuer': serializer.toJson<String>(issuer),
      'folder': serializer.toJson<String>(folder),
      'algorithm': serializer.toJson<String>(algorithm),
      'digits': serializer.toJson<int>(digits),
      'period': serializer.toJson<int>(period),
      'favorite': serializer.toJson<bool>(favorite),
      'pinned': serializer.toJson<bool>(pinned),
      'uses': serializer.toJson<int>(uses),
      'sealedKey': serializer.toJson<String>(sealedKey),
    };
  }

  Account copyWith({
    String? id,
    String? account,
    String? issuer,
    String? folder,
    String? algorithm,
    int? digits,
    int? period,
    bool? favorite,
    bool? pinned,
    int? uses,
    String? sealedKey,
  }) => Account(
    id: id ?? this.id,
    account: account ?? this.account,
    issuer: issuer ?? this.issuer,
    folder: folder ?? this.folder,
    algorithm: algorithm ?? this.algorithm,
    digits: digits ?? this.digits,
    period: period ?? this.period,
    favorite: favorite ?? this.favorite,
    pinned: pinned ?? this.pinned,
    uses: uses ?? this.uses,
    sealedKey: sealedKey ?? this.sealedKey,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      account: data.account.present ? data.account.value : this.account,
      issuer: data.issuer.present ? data.issuer.value : this.issuer,
      folder: data.folder.present ? data.folder.value : this.folder,
      algorithm: data.algorithm.present ? data.algorithm.value : this.algorithm,
      digits: data.digits.present ? data.digits.value : this.digits,
      period: data.period.present ? data.period.value : this.period,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      uses: data.uses.present ? data.uses.value : this.uses,
      sealedKey: data.sealedKey.present ? data.sealedKey.value : this.sealedKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('account: $account, ')
          ..write('issuer: $issuer, ')
          ..write('folder: $folder, ')
          ..write('algorithm: $algorithm, ')
          ..write('digits: $digits, ')
          ..write('period: $period, ')
          ..write('favorite: $favorite, ')
          ..write('pinned: $pinned, ')
          ..write('uses: $uses, ')
          ..write('sealedKey: $sealedKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    account,
    issuer,
    folder,
    algorithm,
    digits,
    period,
    favorite,
    pinned,
    uses,
    sealedKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.account == this.account &&
          other.issuer == this.issuer &&
          other.folder == this.folder &&
          other.algorithm == this.algorithm &&
          other.digits == this.digits &&
          other.period == this.period &&
          other.favorite == this.favorite &&
          other.pinned == this.pinned &&
          other.uses == this.uses &&
          other.sealedKey == this.sealedKey);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> account;
  final Value<String> issuer;
  final Value<String> folder;
  final Value<String> algorithm;
  final Value<int> digits;
  final Value<int> period;
  final Value<bool> favorite;
  final Value<bool> pinned;
  final Value<int> uses;
  final Value<String> sealedKey;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.account = const Value.absent(),
    this.issuer = const Value.absent(),
    this.folder = const Value.absent(),
    this.algorithm = const Value.absent(),
    this.digits = const Value.absent(),
    this.period = const Value.absent(),
    this.favorite = const Value.absent(),
    this.pinned = const Value.absent(),
    this.uses = const Value.absent(),
    this.sealedKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String account,
    required String issuer,
    required String folder,
    required String algorithm,
    required int digits,
    required int period,
    required bool favorite,
    required bool pinned,
    required int uses,
    required String sealedKey,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       account = Value(account),
       issuer = Value(issuer),
       folder = Value(folder),
       algorithm = Value(algorithm),
       digits = Value(digits),
       period = Value(period),
       favorite = Value(favorite),
       pinned = Value(pinned),
       uses = Value(uses),
       sealedKey = Value(sealedKey);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? account,
    Expression<String>? issuer,
    Expression<String>? folder,
    Expression<String>? algorithm,
    Expression<int>? digits,
    Expression<int>? period,
    Expression<bool>? favorite,
    Expression<bool>? pinned,
    Expression<int>? uses,
    Expression<String>? sealedKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (account != null) 'account': account,
      if (issuer != null) 'issuer': issuer,
      if (folder != null) 'folder': folder,
      if (algorithm != null) 'algorithm': algorithm,
      if (digits != null) 'digits': digits,
      if (period != null) 'period': period,
      if (favorite != null) 'favorite': favorite,
      if (pinned != null) 'pinned': pinned,
      if (uses != null) 'uses': uses,
      if (sealedKey != null) 'sealed_key': sealedKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? account,
    Value<String>? issuer,
    Value<String>? folder,
    Value<String>? algorithm,
    Value<int>? digits,
    Value<int>? period,
    Value<bool>? favorite,
    Value<bool>? pinned,
    Value<int>? uses,
    Value<String>? sealedKey,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      account: account ?? this.account,
      issuer: issuer ?? this.issuer,
      folder: folder ?? this.folder,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      favorite: favorite ?? this.favorite,
      pinned: pinned ?? this.pinned,
      uses: uses ?? this.uses,
      sealedKey: sealedKey ?? this.sealedKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (issuer.present) {
      map['issuer'] = Variable<String>(issuer.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (algorithm.present) {
      map['algorithm'] = Variable<String>(algorithm.value);
    }
    if (digits.present) {
      map['digits'] = Variable<int>(digits.value);
    }
    if (period.present) {
      map['period'] = Variable<int>(period.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (sealedKey.present) {
      map['sealed_key'] = Variable<String>(sealedKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('account: $account, ')
          ..write('issuer: $issuer, ')
          ..write('folder: $folder, ')
          ..write('algorithm: $algorithm, ')
          ..write('digits: $digits, ')
          ..write('period: $period, ')
          ..write('favorite: $favorite, ')
          ..write('pinned: $pinned, ')
          ..write('uses: $uses, ')
          ..write('sealedKey: $sealedKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$VaultDb extends GeneratedDatabase {
  _$VaultDb(QueryExecutor e) : super(e);
  $VaultDbManager get managers => $VaultDbManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [accounts];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String account,
  required String issuer,
  required String folder,
  required String algorithm,
  required int digits,
  required int period,
  required bool favorite,
  required bool pinned,
  required int uses,
  required String sealedKey,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> account,
  Value<String> issuer,
  Value<String> folder,
  Value<String> algorithm,
  Value<int> digits,
  Value<int> period,
  Value<bool> favorite,
  Value<bool> pinned,
  Value<int> uses,
  Value<String> sealedKey,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer
    extends Composer<_$VaultDb, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issuer => $composableBuilder(
    column: $table.issuer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algorithm => $composableBuilder(
    column: $table.algorithm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get digits => $composableBuilder(
    column: $table.digits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sealedKey => $composableBuilder(
    column: $table.sealedKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$VaultDb, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issuer => $composableBuilder(
    column: $table.issuer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algorithm => $composableBuilder(
    column: $table.algorithm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get digits => $composableBuilder(
    column: $table.digits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sealedKey => $composableBuilder(
    column: $table.sealedKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$VaultDb, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<String> get issuer =>
      $composableBuilder(column: $table.issuer, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);

  GeneratedColumn<String> get algorithm =>
      $composableBuilder(column: $table.algorithm, builder: (column) => column);

  GeneratedColumn<int> get digits =>
      $composableBuilder(column: $table.digits, builder: (column) => column);

  GeneratedColumn<int> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<String> get sealedKey =>
      $composableBuilder(column: $table.sealedKey, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$VaultDb,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$VaultDb, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$VaultDb db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<String> issuer = const Value.absent(),
                Value<String> folder = const Value.absent(),
                Value<String> algorithm = const Value.absent(),
                Value<int> digits = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<String> sealedKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                account: account,
                issuer: issuer,
                folder: folder,
                algorithm: algorithm,
                digits: digits,
                period: period,
                favorite: favorite,
                pinned: pinned,
                uses: uses,
                sealedKey: sealedKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String account,
                required String issuer,
                required String folder,
                required String algorithm,
                required int digits,
                required int period,
                required bool favorite,
                required bool pinned,
                required int uses,
                required String sealedKey,
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                account: account,
                issuer: issuer,
                folder: folder,
                algorithm: algorithm,
                digits: digits,
                period: period,
                favorite: favorite,
                pinned: pinned,
                uses: uses,
                sealedKey: sealedKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  BaseReferences<_$VaultDb, $AccountsTable, Account>(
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

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$VaultDb,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$VaultDb, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;

class $VaultDbManager {
  final _$VaultDb _db;
  $VaultDbManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
}

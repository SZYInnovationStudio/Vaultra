import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/totp.dart';

part 'database.g.dart';

@DataClassName('Account')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get account => text()();
  TextColumn get issuer => text()();
  TextColumn get folder => text()();
  TextColumn get algorithm => text()();
  IntColumn get digits => integer()();
  IntColumn get period => integer()();
  BoolColumn get favorite => boolean()();
  BoolColumn get pinned => boolean()();
  IntColumn get uses => integer()();
  TextColumn get sealedKey => text()();

  @override
  Set<Column> get primaryKey => {id};
}

extension AccountDetails on Account {
  Spec get spec => Spec(Algorithm.values.byName(algorithm), digits, period);
  String get title => issuer.isEmpty ? account : issuer;
  void validate() {
    if (account.trim().isEmpty) throw Issue.account;
    if ([
          account,
          issuer,
          folder,
        ].any((s) => s.length > 256 || s.contains(RegExp(r'[\x00-\x1f]'))) ||
        uses < 0 ||
        !RegExp(r'^[0-9a-f]{32}$').hasMatch(id)) {
      throw Issue.parameters;
    }
    spec.validate();
  }
}

@DriftDatabase(tables: [Accounts])
class VaultDb extends _$VaultDb {
  VaultDb(super.executor);

  static Future<VaultDb> open() async {
    final root = await getApplicationSupportDirectory();
    return VaultDb(
      NativeDatabase.createInBackground(File(p.join(root.path, 'vault.db'))),
    );
  }

  @override
  int get schemaVersion => 1;

  Future<List<Account>> load() =>
      (select(accounts)..orderBy([
            (t) => OrderingTerm.desc(t.pinned),
            (t) => OrderingTerm.asc(t.issuer.lower()),
            (t) => OrderingTerm.asc(t.account.lower()),
          ]))
          .get();

  Future<void> save(Account item) async {
    item.validate();
    await into(accounts).insertOnConflictUpdate(item);
  }

  Future<void> countCopy(String id) async {
    await customUpdate(
      'UPDATE accounts SET uses = uses + 1 WHERE id = ?',
      variables: [Variable(id)],
      updates: {accounts},
    );
  }

  Future<void> remove(String id) =>
      (delete(accounts)..where((t) => t.id.equals(id))).go();

  Future<void> restore(List<Account> items, {required bool replace}) =>
      transaction(() async {
        if (replace) await delete(accounts).go();
        for (final item in items) {
          item.validate();
          await into(accounts).insert(item, mode: InsertMode.insertOrIgnore);
        }
      });
}

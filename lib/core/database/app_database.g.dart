// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WalletsTable extends Wallets with TableInfo<$WalletsTable, WalletEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialBalanceMeta = const VerificationMeta(
    'initialBalance',
  );
  @override
  late final GeneratedColumn<int> initialBalance = GeneratedColumn<int>(
    'initial_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isSavingsWalletMeta = const VerificationMeta(
    'isSavingsWallet',
  );
  @override
  late final GeneratedColumn<bool> isSavingsWallet = GeneratedColumn<bool>(
    'is_savings_wallet',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_savings_wallet" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    initialBalance,
    isArchived,
    isSavingsWallet,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('initial_balance')) {
      context.handle(
        _initialBalanceMeta,
        initialBalance.isAcceptableOrUnknown(
          data['initial_balance']!,
          _initialBalanceMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_savings_wallet')) {
      context.handle(
        _isSavingsWalletMeta,
        isSavingsWallet.isAcceptableOrUnknown(
          data['is_savings_wallet']!,
          _isSavingsWalletMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      initialBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_balance'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isSavingsWallet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_savings_wallet'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WalletsTable createAlias(String alias) {
    return $WalletsTable(attachedDatabase, alias);
  }
}

class WalletEntry extends DataClass implements Insertable<WalletEntry> {
  final int id;
  final String name;
  final String type;
  final int initialBalance;
  final bool isArchived;

  /// Designates this wallet as a dedicated Savings Wallet whose actual balance
  /// counts toward Total Savings and can receive Add Savings transfers.
  final bool isSavingsWallet;
  final DateTime createdAt;
  const WalletEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.isArchived,
    required this.isSavingsWallet,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['initial_balance'] = Variable<int>(initialBalance);
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_savings_wallet'] = Variable<bool>(isSavingsWallet);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WalletsCompanion toCompanion(bool nullToAbsent) {
    return WalletsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      initialBalance: Value(initialBalance),
      isArchived: Value(isArchived),
      isSavingsWallet: Value(isSavingsWallet),
      createdAt: Value(createdAt),
    );
  }

  factory WalletEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      initialBalance: serializer.fromJson<int>(json['initialBalance']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isSavingsWallet: serializer.fromJson<bool>(json['isSavingsWallet']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'initialBalance': serializer.toJson<int>(initialBalance),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isSavingsWallet': serializer.toJson<bool>(isSavingsWallet),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WalletEntry copyWith({
    int? id,
    String? name,
    String? type,
    int? initialBalance,
    bool? isArchived,
    bool? isSavingsWallet,
    DateTime? createdAt,
  }) => WalletEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    initialBalance: initialBalance ?? this.initialBalance,
    isArchived: isArchived ?? this.isArchived,
    isSavingsWallet: isSavingsWallet ?? this.isSavingsWallet,
    createdAt: createdAt ?? this.createdAt,
  );
  WalletEntry copyWithCompanion(WalletsCompanion data) {
    return WalletEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      initialBalance: data.initialBalance.present
          ? data.initialBalance.value
          : this.initialBalance,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isSavingsWallet: data.isSavingsWallet.present
          ? data.isSavingsWallet.value
          : this.isSavingsWallet,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('isSavingsWallet: $isSavingsWallet, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    initialBalance,
    isArchived,
    isSavingsWallet,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.initialBalance == this.initialBalance &&
          other.isArchived == this.isArchived &&
          other.isSavingsWallet == this.isSavingsWallet &&
          other.createdAt == this.createdAt);
}

class WalletsCompanion extends UpdateCompanion<WalletEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<int> initialBalance;
  final Value<bool> isArchived;
  final Value<bool> isSavingsWallet;
  final Value<DateTime> createdAt;
  const WalletsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isSavingsWallet = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WalletsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    this.initialBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isSavingsWallet = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       type = Value(type);
  static Insertable<WalletEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? initialBalance,
    Expression<bool>? isArchived,
    Expression<bool>? isSavingsWallet,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (initialBalance != null) 'initial_balance': initialBalance,
      if (isArchived != null) 'is_archived': isArchived,
      if (isSavingsWallet != null) 'is_savings_wallet': isSavingsWallet,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WalletsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<int>? initialBalance,
    Value<bool>? isArchived,
    Value<bool>? isSavingsWallet,
    Value<DateTime>? createdAt,
  }) {
    return WalletsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      isArchived: isArchived ?? this.isArchived,
      isSavingsWallet: isSavingsWallet ?? this.isSavingsWallet,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (initialBalance.present) {
      map['initial_balance'] = Variable<int>(initialBalance.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isSavingsWallet.present) {
      map['is_savings_wallet'] = Variable<bool>(isSavingsWallet.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('isSavingsWallet: $isSavingsWallet, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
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
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionDateMeta = const VerificationMeta(
    'transactionDate',
  );
  @override
  late final GeneratedColumn<DateTime> transactionDate =
      GeneratedColumn<DateTime>(
        'transaction_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  @override
  late final GeneratedColumn<int> walletId = GeneratedColumn<int>(
    'wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _rewardMonthMeta = const VerificationMeta(
    'rewardMonth',
  );
  @override
  late final GeneratedColumn<String> rewardMonth = GeneratedColumn<String>(
    'reward_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    amount,
    type,
    category,
    transactionDate,
    note,
    walletId,
    createdAt,
    rewardMonth,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionEntry> instance, {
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
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
        _transactionDateMeta,
        transactionDate.isAcceptableOrUnknown(
          data['transaction_date']!,
          _transactionDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('reward_month')) {
      context.handle(
        _rewardMonthMeta,
        rewardMonth.isAcceptableOrUnknown(
          data['reward_month']!,
          _rewardMonthMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      transactionDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}transaction_date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wallet_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      rewardMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_month'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionEntry extends DataClass
    implements Insertable<TransactionEntry> {
  final int id;
  final String title;
  final int amount;
  final String type;
  final String category;
  final DateTime transactionDate;
  final String? note;
  final int? walletId;
  final DateTime createdAt;

  /// Immutable local calendar month (`YYYY-MM`) assigned at creation time for
  /// eligible ordinary income transactions. Null for non-income transactions,
  /// pre-v13 legacy records, and imported records so backdating or restoring
  /// never manipulates EXP buckets.
  final String? rewardMonth;
  const TransactionEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.transactionDate,
    this.note,
    this.walletId,
    required this.createdAt,
    this.rewardMonth,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<int>(amount);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['transaction_date'] = Variable<DateTime>(transactionDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || walletId != null) {
      map['wallet_id'] = Variable<int>(walletId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || rewardMonth != null) {
      map['reward_month'] = Variable<String>(rewardMonth);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      title: Value(title),
      amount: Value(amount),
      type: Value(type),
      category: Value(category),
      transactionDate: Value(transactionDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      walletId: walletId == null && nullToAbsent
          ? const Value.absent()
          : Value(walletId),
      createdAt: Value(createdAt),
      rewardMonth: rewardMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(rewardMonth),
    );
  }

  factory TransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionEntry(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      transactionDate: serializer.fromJson<DateTime>(json['transactionDate']),
      note: serializer.fromJson<String?>(json['note']),
      walletId: serializer.fromJson<int?>(json['walletId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      rewardMonth: serializer.fromJson<String?>(json['rewardMonth']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<int>(amount),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(category),
      'transactionDate': serializer.toJson<DateTime>(transactionDate),
      'note': serializer.toJson<String?>(note),
      'walletId': serializer.toJson<int?>(walletId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'rewardMonth': serializer.toJson<String?>(rewardMonth),
    };
  }

  TransactionEntry copyWith({
    int? id,
    String? title,
    int? amount,
    String? type,
    String? category,
    DateTime? transactionDate,
    Value<String?> note = const Value.absent(),
    Value<int?> walletId = const Value.absent(),
    DateTime? createdAt,
    Value<String?> rewardMonth = const Value.absent(),
  }) => TransactionEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    category: category ?? this.category,
    transactionDate: transactionDate ?? this.transactionDate,
    note: note.present ? note.value : this.note,
    walletId: walletId.present ? walletId.value : this.walletId,
    createdAt: createdAt ?? this.createdAt,
    rewardMonth: rewardMonth.present ? rewardMonth.value : this.rewardMonth,
  );
  TransactionEntry copyWithCompanion(TransactionsCompanion data) {
    return TransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      transactionDate: data.transactionDate.present
          ? data.transactionDate.value
          : this.transactionDate,
      note: data.note.present ? data.note.value : this.note,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      rewardMonth: data.rewardMonth.present
          ? data.rewardMonth.value
          : this.rewardMonth,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('note: $note, ')
          ..write('walletId: $walletId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rewardMonth: $rewardMonth')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amount,
    type,
    category,
    transactionDate,
    note,
    walletId,
    createdAt,
    rewardMonth,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.category == this.category &&
          other.transactionDate == this.transactionDate &&
          other.note == this.note &&
          other.walletId == this.walletId &&
          other.createdAt == this.createdAt &&
          other.rewardMonth == this.rewardMonth);
}

class TransactionsCompanion extends UpdateCompanion<TransactionEntry> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> amount;
  final Value<String> type;
  final Value<String> category;
  final Value<DateTime> transactionDate;
  final Value<String?> note;
  final Value<int?> walletId;
  final Value<DateTime> createdAt;
  final Value<String?> rewardMonth;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.transactionDate = const Value.absent(),
    this.note = const Value.absent(),
    this.walletId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rewardMonth = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int amount,
    required String type,
    required String category,
    required DateTime transactionDate,
    this.note = const Value.absent(),
    this.walletId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rewardMonth = const Value.absent(),
  }) : title = Value(title),
       amount = Value(amount),
       type = Value(type),
       category = Value(category),
       transactionDate = Value(transactionDate);
  static Insertable<TransactionEntry> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<String>? type,
    Expression<String>? category,
    Expression<DateTime>? transactionDate,
    Expression<String>? note,
    Expression<int>? walletId,
    Expression<DateTime>? createdAt,
    Expression<String>? rewardMonth,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (transactionDate != null) 'transaction_date': transactionDate,
      if (note != null) 'note': note,
      if (walletId != null) 'wallet_id': walletId,
      if (createdAt != null) 'created_at': createdAt,
      if (rewardMonth != null) 'reward_month': rewardMonth,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? amount,
    Value<String>? type,
    Value<String>? category,
    Value<DateTime>? transactionDate,
    Value<String?>? note,
    Value<int?>? walletId,
    Value<DateTime>? createdAt,
    Value<String?>? rewardMonth,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      transactionDate: transactionDate ?? this.transactionDate,
      note: note ?? this.note,
      walletId: walletId ?? this.walletId,
      createdAt: createdAt ?? this.createdAt,
      rewardMonth: rewardMonth ?? this.rewardMonth,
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
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<DateTime>(transactionDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<int>(walletId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rewardMonth.present) {
      map['reward_month'] = Variable<String>(rewardMonth.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('transactionDate: $transactionDate, ')
          ..write('note: $note, ')
          ..write('walletId: $walletId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rewardMonth: $rewardMonth')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, BudgetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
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
  static const VerificationMeta _budgetMonthMeta = const VerificationMeta(
    'budgetMonth',
  );
  @override
  late final GeneratedColumn<DateTime> budgetMonth = GeneratedColumn<DateTime>(
    'budget_month',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    amount,
    budgetMonth,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('budget_month')) {
      context.handle(
        _budgetMonthMeta,
        budgetMonth.isAcceptableOrUnknown(
          data['budget_month']!,
          _budgetMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_budgetMonthMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {category, budgetMonth},
  ];
  @override
  BudgetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      budgetMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}budget_month'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class BudgetEntry extends DataClass implements Insertable<BudgetEntry> {
  final int id;
  final String category;
  final int amount;
  final DateTime budgetMonth;
  final DateTime createdAt;
  const BudgetEntry({
    required this.id,
    required this.category,
    required this.amount,
    required this.budgetMonth,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<int>(amount);
    map['budget_month'] = Variable<DateTime>(budgetMonth);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      category: Value(category),
      amount: Value(amount),
      budgetMonth: Value(budgetMonth),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetEntry(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<int>(json['amount']),
      budgetMonth: serializer.fromJson<DateTime>(json['budgetMonth']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<int>(amount),
      'budgetMonth': serializer.toJson<DateTime>(budgetMonth),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BudgetEntry copyWith({
    int? id,
    String? category,
    int? amount,
    DateTime? budgetMonth,
    DateTime? createdAt,
  }) => BudgetEntry(
    id: id ?? this.id,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    budgetMonth: budgetMonth ?? this.budgetMonth,
    createdAt: createdAt ?? this.createdAt,
  );
  BudgetEntry copyWithCompanion(BudgetsCompanion data) {
    return BudgetEntry(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      budgetMonth: data.budgetMonth.present
          ? data.budgetMonth.value
          : this.budgetMonth,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEntry(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('budgetMonth: $budgetMonth, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, amount, budgetMonth, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetEntry &&
          other.id == this.id &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.budgetMonth == this.budgetMonth &&
          other.createdAt == this.createdAt);
}

class BudgetsCompanion extends UpdateCompanion<BudgetEntry> {
  final Value<int> id;
  final Value<String> category;
  final Value<int> amount;
  final Value<DateTime> budgetMonth;
  final Value<DateTime> createdAt;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.budgetMonth = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required int amount,
    required DateTime budgetMonth,
    this.createdAt = const Value.absent(),
  }) : category = Value(category),
       amount = Value(amount),
       budgetMonth = Value(budgetMonth);
  static Insertable<BudgetEntry> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<int>? amount,
    Expression<DateTime>? budgetMonth,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (budgetMonth != null) 'budget_month': budgetMonth,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BudgetsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<int>? amount,
    Value<DateTime>? budgetMonth,
    Value<DateTime>? createdAt,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      budgetMonth: budgetMonth ?? this.budgetMonth,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (budgetMonth.present) {
      map['budget_month'] = Variable<DateTime>(budgetMonth.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('budgetMonth: $budgetMonth, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavingsGoalsTable extends SavingsGoals
    with TableInfo<$SavingsGoalsTable, SavingsGoalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingWalletIdMeta = const VerificationMeta(
    'fundingWalletId',
  );
  @override
  late final GeneratedColumn<int> fundingWalletId = GeneratedColumn<int>(
    'funding_wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _contributionPercentageMeta =
      const VerificationMeta('contributionPercentage');
  @override
  late final GeneratedColumn<double> contributionPercentage =
      GeneratedColumn<double>(
        'contribution_percentage',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(10.0),
      );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    targetAmount,
    fundingWalletId,
    targetDate,
    description,
    reminderEnabled,
    contributionPercentage,
    isArchived,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsGoalEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('funding_wallet_id')) {
      context.handle(
        _fundingWalletIdMeta,
        fundingWalletId.isAcceptableOrUnknown(
          data['funding_wallet_id']!,
          _fundingWalletIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fundingWalletIdMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('contribution_percentage')) {
      context.handle(
        _contributionPercentageMeta,
        contributionPercentage.isAcceptableOrUnknown(
          data['contribution_percentage']!,
          _contributionPercentageMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsGoalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsGoalEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      fundingWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}funding_wallet_id'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      contributionPercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}contribution_percentage'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavingsGoalsTable createAlias(String alias) {
    return $SavingsGoalsTable(attachedDatabase, alias);
  }
}

class SavingsGoalEntry extends DataClass
    implements Insertable<SavingsGoalEntry> {
  final int id;
  final String name;

  /// Target amount in Rupiah (> 0).
  final int targetAmount;
  final int fundingWalletId;
  final DateTime? targetDate;
  final String? description;

  /// Whether new ordinary income recorded to [fundingWalletId] triggers a
  /// contextual savings suggestion for this goal.
  final bool reminderEnabled;

  /// Percentage of new income suggested to save (> 0 and <= 100).
  final double contributionPercentage;
  final bool isArchived;

  /// Soft-delete flag so deleting a goal releases its internal allocation back
  /// to unallocated savings without losing historical financial records.
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavingsGoalEntry({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.fundingWalletId,
    this.targetDate,
    this.description,
    required this.reminderEnabled,
    required this.contributionPercentage,
    required this.isArchived,
    required this.isDeleted,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target_amount'] = Variable<int>(targetAmount);
    map['funding_wallet_id'] = Variable<int>(fundingWalletId);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<DateTime>(targetDate);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['contribution_percentage'] = Variable<double>(contributionPercentage);
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavingsGoalsCompanion toCompanion(bool nullToAbsent) {
    return SavingsGoalsCompanion(
      id: Value(id),
      name: Value(name),
      targetAmount: Value(targetAmount),
      fundingWalletId: Value(fundingWalletId),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      reminderEnabled: Value(reminderEnabled),
      contributionPercentage: Value(contributionPercentage),
      isArchived: Value(isArchived),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavingsGoalEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsGoalEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      fundingWalletId: serializer.fromJson<int>(json['fundingWalletId']),
      targetDate: serializer.fromJson<DateTime?>(json['targetDate']),
      description: serializer.fromJson<String?>(json['description']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      contributionPercentage: serializer.fromJson<double>(
        json['contributionPercentage'],
      ),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'fundingWalletId': serializer.toJson<int>(fundingWalletId),
      'targetDate': serializer.toJson<DateTime?>(targetDate),
      'description': serializer.toJson<String?>(description),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'contributionPercentage': serializer.toJson<double>(
        contributionPercentage,
      ),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavingsGoalEntry copyWith({
    int? id,
    String? name,
    int? targetAmount,
    int? fundingWalletId,
    Value<DateTime?> targetDate = const Value.absent(),
    Value<String?> description = const Value.absent(),
    bool? reminderEnabled,
    double? contributionPercentage,
    bool? isArchived,
    bool? isDeleted,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavingsGoalEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    fundingWalletId: fundingWalletId ?? this.fundingWalletId,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    description: description.present ? description.value : this.description,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    contributionPercentage:
        contributionPercentage ?? this.contributionPercentage,
    isArchived: isArchived ?? this.isArchived,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavingsGoalEntry copyWithCompanion(SavingsGoalsCompanion data) {
    return SavingsGoalEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      fundingWalletId: data.fundingWalletId.present
          ? data.fundingWalletId.value
          : this.fundingWalletId,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      description: data.description.present
          ? data.description.value
          : this.description,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      contributionPercentage: data.contributionPercentage.present
          ? data.contributionPercentage.value
          : this.contributionPercentage,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('fundingWalletId: $fundingWalletId, ')
          ..write('targetDate: $targetDate, ')
          ..write('description: $description, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('contributionPercentage: $contributionPercentage, ')
          ..write('isArchived: $isArchived, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    targetAmount,
    fundingWalletId,
    targetDate,
    description,
    reminderEnabled,
    contributionPercentage,
    isArchived,
    isDeleted,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsGoalEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetAmount == this.targetAmount &&
          other.fundingWalletId == this.fundingWalletId &&
          other.targetDate == this.targetDate &&
          other.description == this.description &&
          other.reminderEnabled == this.reminderEnabled &&
          other.contributionPercentage == this.contributionPercentage &&
          other.isArchived == this.isArchived &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavingsGoalsCompanion extends UpdateCompanion<SavingsGoalEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> targetAmount;
  final Value<int> fundingWalletId;
  final Value<DateTime?> targetDate;
  final Value<String?> description;
  final Value<bool> reminderEnabled;
  final Value<double> contributionPercentage;
  final Value<bool> isArchived;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SavingsGoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.fundingWalletId = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.description = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.contributionPercentage = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavingsGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int targetAmount,
    required int fundingWalletId,
    this.targetDate = const Value.absent(),
    this.description = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.contributionPercentage = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       targetAmount = Value(targetAmount),
       fundingWalletId = Value(fundingWalletId);
  static Insertable<SavingsGoalEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? targetAmount,
    Expression<int>? fundingWalletId,
    Expression<DateTime>? targetDate,
    Expression<String>? description,
    Expression<bool>? reminderEnabled,
    Expression<double>? contributionPercentage,
    Expression<bool>? isArchived,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (fundingWalletId != null) 'funding_wallet_id': fundingWalletId,
      if (targetDate != null) 'target_date': targetDate,
      if (description != null) 'description': description,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (contributionPercentage != null)
        'contribution_percentage': contributionPercentage,
      if (isArchived != null) 'is_archived': isArchived,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavingsGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? targetAmount,
    Value<int>? fundingWalletId,
    Value<DateTime?>? targetDate,
    Value<String?>? description,
    Value<bool>? reminderEnabled,
    Value<double>? contributionPercentage,
    Value<bool>? isArchived,
    Value<bool>? isDeleted,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return SavingsGoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      fundingWalletId: fundingWalletId ?? this.fundingWalletId,
      targetDate: targetDate ?? this.targetDate,
      description: description ?? this.description,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      contributionPercentage:
          contributionPercentage ?? this.contributionPercentage,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (fundingWalletId.present) {
      map['funding_wallet_id'] = Variable<int>(fundingWalletId.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (contributionPercentage.present) {
      map['contribution_percentage'] = Variable<double>(
        contributionPercentage.value,
      );
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('fundingWalletId: $fundingWalletId, ')
          ..write('targetDate: $targetDate, ')
          ..write('description: $description, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('contributionPercentage: $contributionPercentage, ')
          ..write('isArchived: $isArchived, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TransfersTable extends Transfers
    with TableInfo<$TransfersTable, TransferEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransfersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceWalletIdMeta = const VerificationMeta(
    'sourceWalletId',
  );
  @override
  late final GeneratedColumn<int> sourceWalletId = GeneratedColumn<int>(
    'source_wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
  );
  static const VerificationMeta _destinationWalletIdMeta =
      const VerificationMeta('destinationWalletId');
  @override
  late final GeneratedColumn<int> destinationWalletId = GeneratedColumn<int>(
    'destination_wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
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
  static const VerificationMeta _transferDateMeta = const VerificationMeta(
    'transferDate',
  );
  @override
  late final GeneratedColumn<DateTime> transferDate = GeneratedColumn<DateTime>(
    'transfer_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('standard'),
  );
  static const VerificationMeta _savingsGoalIdMeta = const VerificationMeta(
    'savingsGoalId',
  );
  @override
  late final GeneratedColumn<int> savingsGoalId = GeneratedColumn<int>(
    'savings_goal_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_goals (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _linkedIncomeTransactionIdMeta =
      const VerificationMeta('linkedIncomeTransactionId');
  @override
  late final GeneratedColumn<int> linkedIncomeTransactionId =
      GeneratedColumn<int>(
        'linked_income_transaction_id',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceWalletId,
    destinationWalletId,
    amount,
    transferDate,
    note,
    kind,
    savingsGoalId,
    linkedIncomeTransactionId,
    isVoided,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransferEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_wallet_id')) {
      context.handle(
        _sourceWalletIdMeta,
        sourceWalletId.isAcceptableOrUnknown(
          data['source_wallet_id']!,
          _sourceWalletIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceWalletIdMeta);
    }
    if (data.containsKey('destination_wallet_id')) {
      context.handle(
        _destinationWalletIdMeta,
        destinationWalletId.isAcceptableOrUnknown(
          data['destination_wallet_id']!,
          _destinationWalletIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationWalletIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('transfer_date')) {
      context.handle(
        _transferDateMeta,
        transferDate.isAcceptableOrUnknown(
          data['transfer_date']!,
          _transferDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transferDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('savings_goal_id')) {
      context.handle(
        _savingsGoalIdMeta,
        savingsGoalId.isAcceptableOrUnknown(
          data['savings_goal_id']!,
          _savingsGoalIdMeta,
        ),
      );
    }
    if (data.containsKey('linked_income_transaction_id')) {
      context.handle(
        _linkedIncomeTransactionIdMeta,
        linkedIncomeTransactionId.isAcceptableOrUnknown(
          data['linked_income_transaction_id']!,
          _linkedIncomeTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransferEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_wallet_id'],
      )!,
      destinationWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}destination_wallet_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      transferDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}transfer_date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      savingsGoalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}savings_goal_id'],
      ),
      linkedIncomeTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_income_transaction_id'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TransfersTable createAlias(String alias) {
    return $TransfersTable(attachedDatabase, alias);
  }
}

class TransferEntry extends DataClass implements Insertable<TransferEntry> {
  final int id;
  final int sourceWalletId;
  final int destinationWalletId;
  final int amount;
  final DateTime transferDate;
  final String? note;

  /// Transfer classification: 'standard', 'savings_contribution', or
  /// 'savings_withdrawal'.
  final String kind;

  /// Optional savings goal associated with a savings contribution/withdrawal.
  final int? savingsGoalId;

  /// Optional ordinary income transaction that triggered this savings transfer.
  final int? linkedIncomeTransactionId;

  /// Soft-void flag so reversed savings transfers retain full audit history.
  final bool isVoided;
  final DateTime createdAt;
  const TransferEntry({
    required this.id,
    required this.sourceWalletId,
    required this.destinationWalletId,
    required this.amount,
    required this.transferDate,
    this.note,
    required this.kind,
    this.savingsGoalId,
    this.linkedIncomeTransactionId,
    required this.isVoided,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_wallet_id'] = Variable<int>(sourceWalletId);
    map['destination_wallet_id'] = Variable<int>(destinationWalletId);
    map['amount'] = Variable<int>(amount);
    map['transfer_date'] = Variable<DateTime>(transferDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || savingsGoalId != null) {
      map['savings_goal_id'] = Variable<int>(savingsGoalId);
    }
    if (!nullToAbsent || linkedIncomeTransactionId != null) {
      map['linked_income_transaction_id'] = Variable<int>(
        linkedIncomeTransactionId,
      );
    }
    map['is_voided'] = Variable<bool>(isVoided);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransfersCompanion toCompanion(bool nullToAbsent) {
    return TransfersCompanion(
      id: Value(id),
      sourceWalletId: Value(sourceWalletId),
      destinationWalletId: Value(destinationWalletId),
      amount: Value(amount),
      transferDate: Value(transferDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      kind: Value(kind),
      savingsGoalId: savingsGoalId == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsGoalId),
      linkedIncomeTransactionId:
          linkedIncomeTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedIncomeTransactionId),
      isVoided: Value(isVoided),
      createdAt: Value(createdAt),
    );
  }

  factory TransferEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferEntry(
      id: serializer.fromJson<int>(json['id']),
      sourceWalletId: serializer.fromJson<int>(json['sourceWalletId']),
      destinationWalletId: serializer.fromJson<int>(
        json['destinationWalletId'],
      ),
      amount: serializer.fromJson<int>(json['amount']),
      transferDate: serializer.fromJson<DateTime>(json['transferDate']),
      note: serializer.fromJson<String?>(json['note']),
      kind: serializer.fromJson<String>(json['kind']),
      savingsGoalId: serializer.fromJson<int?>(json['savingsGoalId']),
      linkedIncomeTransactionId: serializer.fromJson<int?>(
        json['linkedIncomeTransactionId'],
      ),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceWalletId': serializer.toJson<int>(sourceWalletId),
      'destinationWalletId': serializer.toJson<int>(destinationWalletId),
      'amount': serializer.toJson<int>(amount),
      'transferDate': serializer.toJson<DateTime>(transferDate),
      'note': serializer.toJson<String?>(note),
      'kind': serializer.toJson<String>(kind),
      'savingsGoalId': serializer.toJson<int?>(savingsGoalId),
      'linkedIncomeTransactionId': serializer.toJson<int?>(
        linkedIncomeTransactionId,
      ),
      'isVoided': serializer.toJson<bool>(isVoided),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TransferEntry copyWith({
    int? id,
    int? sourceWalletId,
    int? destinationWalletId,
    int? amount,
    DateTime? transferDate,
    Value<String?> note = const Value.absent(),
    String? kind,
    Value<int?> savingsGoalId = const Value.absent(),
    Value<int?> linkedIncomeTransactionId = const Value.absent(),
    bool? isVoided,
    DateTime? createdAt,
  }) => TransferEntry(
    id: id ?? this.id,
    sourceWalletId: sourceWalletId ?? this.sourceWalletId,
    destinationWalletId: destinationWalletId ?? this.destinationWalletId,
    amount: amount ?? this.amount,
    transferDate: transferDate ?? this.transferDate,
    note: note.present ? note.value : this.note,
    kind: kind ?? this.kind,
    savingsGoalId: savingsGoalId.present
        ? savingsGoalId.value
        : this.savingsGoalId,
    linkedIncomeTransactionId: linkedIncomeTransactionId.present
        ? linkedIncomeTransactionId.value
        : this.linkedIncomeTransactionId,
    isVoided: isVoided ?? this.isVoided,
    createdAt: createdAt ?? this.createdAt,
  );
  TransferEntry copyWithCompanion(TransfersCompanion data) {
    return TransferEntry(
      id: data.id.present ? data.id.value : this.id,
      sourceWalletId: data.sourceWalletId.present
          ? data.sourceWalletId.value
          : this.sourceWalletId,
      destinationWalletId: data.destinationWalletId.present
          ? data.destinationWalletId.value
          : this.destinationWalletId,
      amount: data.amount.present ? data.amount.value : this.amount,
      transferDate: data.transferDate.present
          ? data.transferDate.value
          : this.transferDate,
      note: data.note.present ? data.note.value : this.note,
      kind: data.kind.present ? data.kind.value : this.kind,
      savingsGoalId: data.savingsGoalId.present
          ? data.savingsGoalId.value
          : this.savingsGoalId,
      linkedIncomeTransactionId: data.linkedIncomeTransactionId.present
          ? data.linkedIncomeTransactionId.value
          : this.linkedIncomeTransactionId,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferEntry(')
          ..write('id: $id, ')
          ..write('sourceWalletId: $sourceWalletId, ')
          ..write('destinationWalletId: $destinationWalletId, ')
          ..write('amount: $amount, ')
          ..write('transferDate: $transferDate, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('savingsGoalId: $savingsGoalId, ')
          ..write('linkedIncomeTransactionId: $linkedIncomeTransactionId, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceWalletId,
    destinationWalletId,
    amount,
    transferDate,
    note,
    kind,
    savingsGoalId,
    linkedIncomeTransactionId,
    isVoided,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferEntry &&
          other.id == this.id &&
          other.sourceWalletId == this.sourceWalletId &&
          other.destinationWalletId == this.destinationWalletId &&
          other.amount == this.amount &&
          other.transferDate == this.transferDate &&
          other.note == this.note &&
          other.kind == this.kind &&
          other.savingsGoalId == this.savingsGoalId &&
          other.linkedIncomeTransactionId == this.linkedIncomeTransactionId &&
          other.isVoided == this.isVoided &&
          other.createdAt == this.createdAt);
}

class TransfersCompanion extends UpdateCompanion<TransferEntry> {
  final Value<int> id;
  final Value<int> sourceWalletId;
  final Value<int> destinationWalletId;
  final Value<int> amount;
  final Value<DateTime> transferDate;
  final Value<String?> note;
  final Value<String> kind;
  final Value<int?> savingsGoalId;
  final Value<int?> linkedIncomeTransactionId;
  final Value<bool> isVoided;
  final Value<DateTime> createdAt;
  const TransfersCompanion({
    this.id = const Value.absent(),
    this.sourceWalletId = const Value.absent(),
    this.destinationWalletId = const Value.absent(),
    this.amount = const Value.absent(),
    this.transferDate = const Value.absent(),
    this.note = const Value.absent(),
    this.kind = const Value.absent(),
    this.savingsGoalId = const Value.absent(),
    this.linkedIncomeTransactionId = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransfersCompanion.insert({
    this.id = const Value.absent(),
    required int sourceWalletId,
    required int destinationWalletId,
    required int amount,
    required DateTime transferDate,
    this.note = const Value.absent(),
    this.kind = const Value.absent(),
    this.savingsGoalId = const Value.absent(),
    this.linkedIncomeTransactionId = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sourceWalletId = Value(sourceWalletId),
       destinationWalletId = Value(destinationWalletId),
       amount = Value(amount),
       transferDate = Value(transferDate);
  static Insertable<TransferEntry> custom({
    Expression<int>? id,
    Expression<int>? sourceWalletId,
    Expression<int>? destinationWalletId,
    Expression<int>? amount,
    Expression<DateTime>? transferDate,
    Expression<String>? note,
    Expression<String>? kind,
    Expression<int>? savingsGoalId,
    Expression<int>? linkedIncomeTransactionId,
    Expression<bool>? isVoided,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceWalletId != null) 'source_wallet_id': sourceWalletId,
      if (destinationWalletId != null)
        'destination_wallet_id': destinationWalletId,
      if (amount != null) 'amount': amount,
      if (transferDate != null) 'transfer_date': transferDate,
      if (note != null) 'note': note,
      if (kind != null) 'kind': kind,
      if (savingsGoalId != null) 'savings_goal_id': savingsGoalId,
      if (linkedIncomeTransactionId != null)
        'linked_income_transaction_id': linkedIncomeTransactionId,
      if (isVoided != null) 'is_voided': isVoided,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransfersCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceWalletId,
    Value<int>? destinationWalletId,
    Value<int>? amount,
    Value<DateTime>? transferDate,
    Value<String?>? note,
    Value<String>? kind,
    Value<int?>? savingsGoalId,
    Value<int?>? linkedIncomeTransactionId,
    Value<bool>? isVoided,
    Value<DateTime>? createdAt,
  }) {
    return TransfersCompanion(
      id: id ?? this.id,
      sourceWalletId: sourceWalletId ?? this.sourceWalletId,
      destinationWalletId: destinationWalletId ?? this.destinationWalletId,
      amount: amount ?? this.amount,
      transferDate: transferDate ?? this.transferDate,
      note: note ?? this.note,
      kind: kind ?? this.kind,
      savingsGoalId: savingsGoalId ?? this.savingsGoalId,
      linkedIncomeTransactionId:
          linkedIncomeTransactionId ?? this.linkedIncomeTransactionId,
      isVoided: isVoided ?? this.isVoided,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceWalletId.present) {
      map['source_wallet_id'] = Variable<int>(sourceWalletId.value);
    }
    if (destinationWalletId.present) {
      map['destination_wallet_id'] = Variable<int>(destinationWalletId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (transferDate.present) {
      map['transfer_date'] = Variable<DateTime>(transferDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (savingsGoalId.present) {
      map['savings_goal_id'] = Variable<int>(savingsGoalId.value);
    }
    if (linkedIncomeTransactionId.present) {
      map['linked_income_transaction_id'] = Variable<int>(
        linkedIncomeTransactionId.value,
      );
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransfersCompanion(')
          ..write('id: $id, ')
          ..write('sourceWalletId: $sourceWalletId, ')
          ..write('destinationWalletId: $destinationWalletId, ')
          ..write('amount: $amount, ')
          ..write('transferDate: $transferDate, ')
          ..write('note: $note, ')
          ..write('kind: $kind, ')
          ..write('savingsGoalId: $savingsGoalId, ')
          ..write('linkedIncomeTransactionId: $linkedIncomeTransactionId, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MikaMemoriesTable extends MikaMemories
    with TableInfo<$MikaMemoriesTable, MikaMemoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MikaMemoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _memoryKeyMeta = const VerificationMeta(
    'memoryKey',
  );
  @override
  late final GeneratedColumn<String> memoryKey = GeneratedColumn<String>(
    'memory_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sensitivityMeta = const VerificationMeta(
    'sensitivity',
  );
  @override
  late final GeneratedColumn<String> sensitivity = GeneratedColumn<String>(
    'sensitivity',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('nonSensitive'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memoryKey,
    content,
    category,
    sensitivity,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mika_memories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MikaMemoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('memory_key')) {
      context.handle(
        _memoryKeyMeta,
        memoryKey.isAcceptableOrUnknown(data['memory_key']!, _memoryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_memoryKeyMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('sensitivity')) {
      context.handle(
        _sensitivityMeta,
        sensitivity.isAcceptableOrUnknown(
          data['sensitivity']!,
          _sensitivityMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {memoryKey},
  ];
  @override
  MikaMemoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MikaMemoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memoryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memory_key'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      sensitivity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sensitivity'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MikaMemoriesTable createAlias(String alias) {
    return $MikaMemoriesTable(attachedDatabase, alias);
  }
}

class MikaMemoryEntry extends DataClass implements Insertable<MikaMemoryEntry> {
  final int id;
  final String memoryKey;
  final String content;
  final String category;
  final String sensitivity;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MikaMemoryEntry({
    required this.id,
    required this.memoryKey,
    required this.content,
    required this.category,
    required this.sensitivity,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['memory_key'] = Variable<String>(memoryKey);
    map['content'] = Variable<String>(content);
    map['category'] = Variable<String>(category);
    map['sensitivity'] = Variable<String>(sensitivity);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MikaMemoriesCompanion toCompanion(bool nullToAbsent) {
    return MikaMemoriesCompanion(
      id: Value(id),
      memoryKey: Value(memoryKey),
      content: Value(content),
      category: Value(category),
      sensitivity: Value(sensitivity),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MikaMemoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MikaMemoryEntry(
      id: serializer.fromJson<int>(json['id']),
      memoryKey: serializer.fromJson<String>(json['memoryKey']),
      content: serializer.fromJson<String>(json['content']),
      category: serializer.fromJson<String>(json['category']),
      sensitivity: serializer.fromJson<String>(json['sensitivity']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memoryKey': serializer.toJson<String>(memoryKey),
      'content': serializer.toJson<String>(content),
      'category': serializer.toJson<String>(category),
      'sensitivity': serializer.toJson<String>(sensitivity),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MikaMemoryEntry copyWith({
    int? id,
    String? memoryKey,
    String? content,
    String? category,
    String? sensitivity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MikaMemoryEntry(
    id: id ?? this.id,
    memoryKey: memoryKey ?? this.memoryKey,
    content: content ?? this.content,
    category: category ?? this.category,
    sensitivity: sensitivity ?? this.sensitivity,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MikaMemoryEntry copyWithCompanion(MikaMemoriesCompanion data) {
    return MikaMemoryEntry(
      id: data.id.present ? data.id.value : this.id,
      memoryKey: data.memoryKey.present ? data.memoryKey.value : this.memoryKey,
      content: data.content.present ? data.content.value : this.content,
      category: data.category.present ? data.category.value : this.category,
      sensitivity: data.sensitivity.present
          ? data.sensitivity.value
          : this.sensitivity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MikaMemoryEntry(')
          ..write('id: $id, ')
          ..write('memoryKey: $memoryKey, ')
          ..write('content: $content, ')
          ..write('category: $category, ')
          ..write('sensitivity: $sensitivity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    memoryKey,
    content,
    category,
    sensitivity,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MikaMemoryEntry &&
          other.id == this.id &&
          other.memoryKey == this.memoryKey &&
          other.content == this.content &&
          other.category == this.category &&
          other.sensitivity == this.sensitivity &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MikaMemoriesCompanion extends UpdateCompanion<MikaMemoryEntry> {
  final Value<int> id;
  final Value<String> memoryKey;
  final Value<String> content;
  final Value<String> category;
  final Value<String> sensitivity;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MikaMemoriesCompanion({
    this.id = const Value.absent(),
    this.memoryKey = const Value.absent(),
    this.content = const Value.absent(),
    this.category = const Value.absent(),
    this.sensitivity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MikaMemoriesCompanion.insert({
    this.id = const Value.absent(),
    required String memoryKey,
    required String content,
    required String category,
    this.sensitivity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : memoryKey = Value(memoryKey),
       content = Value(content),
       category = Value(category);
  static Insertable<MikaMemoryEntry> custom({
    Expression<int>? id,
    Expression<String>? memoryKey,
    Expression<String>? content,
    Expression<String>? category,
    Expression<String>? sensitivity,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memoryKey != null) 'memory_key': memoryKey,
      if (content != null) 'content': content,
      if (category != null) 'category': category,
      if (sensitivity != null) 'sensitivity': sensitivity,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MikaMemoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? memoryKey,
    Value<String>? content,
    Value<String>? category,
    Value<String>? sensitivity,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MikaMemoriesCompanion(
      id: id ?? this.id,
      memoryKey: memoryKey ?? this.memoryKey,
      content: content ?? this.content,
      category: category ?? this.category,
      sensitivity: sensitivity ?? this.sensitivity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memoryKey.present) {
      map['memory_key'] = Variable<String>(memoryKey.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (sensitivity.present) {
      map['sensitivity'] = Variable<String>(sensitivity.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MikaMemoriesCompanion(')
          ..write('id: $id, ')
          ..write('memoryKey: $memoryKey, ')
          ..write('content: $content, ')
          ..write('category: $category, ')
          ..write('sensitivity: $sensitivity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MikaConversationsTable extends MikaConversations
    with TableInfo<$MikaConversationsTable, MikaStoredConversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MikaConversationsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Percakapan baru'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mika_conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<MikaStoredConversation> instance, {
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
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MikaStoredConversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MikaStoredConversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MikaConversationsTable createAlias(String alias) {
    return $MikaConversationsTable(attachedDatabase, alias);
  }
}

class MikaStoredConversation extends DataClass
    implements Insertable<MikaStoredConversation> {
  final int id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MikaStoredConversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MikaConversationsCompanion toCompanion(bool nullToAbsent) {
    return MikaConversationsCompanion(
      id: Value(id),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MikaStoredConversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MikaStoredConversation(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MikaStoredConversation copyWith({
    int? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MikaStoredConversation(
    id: id ?? this.id,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MikaStoredConversation copyWithCompanion(MikaConversationsCompanion data) {
    return MikaStoredConversation(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MikaStoredConversation(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MikaStoredConversation &&
          other.id == this.id &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MikaConversationsCompanion
    extends UpdateCompanion<MikaStoredConversation> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MikaConversationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MikaConversationsCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<MikaStoredConversation> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MikaConversationsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MikaConversationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MikaConversationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MikaConversationMessagesTable extends MikaConversationMessages
    with TableInfo<$MikaConversationMessagesTable, MikaStoredMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MikaConversationMessagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<int> conversationId = GeneratedColumn<int>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mika_conversations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isUserMeta = const VerificationMeta('isUser');
  @override
  late final GeneratedColumn<bool> isUser = GeneratedColumn<bool>(
    'is_user',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_user" IN (0, 1))',
    ),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    isUser,
    content,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mika_conversation_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MikaStoredMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('is_user')) {
      context.handle(
        _isUserMeta,
        isUser.isAcceptableOrUnknown(data['is_user']!, _isUserMeta),
      );
    } else if (isInserting) {
      context.missing(_isUserMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MikaStoredMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MikaStoredMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conversation_id'],
      )!,
      isUser: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_user'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MikaConversationMessagesTable createAlias(String alias) {
    return $MikaConversationMessagesTable(attachedDatabase, alias);
  }
}

class MikaStoredMessage extends DataClass
    implements Insertable<MikaStoredMessage> {
  final int id;
  final int conversationId;
  final bool isUser;
  final String content;
  final DateTime createdAt;
  const MikaStoredMessage({
    required this.id,
    required this.conversationId,
    required this.isUser,
    required this.content,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['conversation_id'] = Variable<int>(conversationId);
    map['is_user'] = Variable<bool>(isUser);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MikaConversationMessagesCompanion toCompanion(bool nullToAbsent) {
    return MikaConversationMessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      isUser: Value(isUser),
      content: Value(content),
      createdAt: Value(createdAt),
    );
  }

  factory MikaStoredMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MikaStoredMessage(
      id: serializer.fromJson<int>(json['id']),
      conversationId: serializer.fromJson<int>(json['conversationId']),
      isUser: serializer.fromJson<bool>(json['isUser']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'conversationId': serializer.toJson<int>(conversationId),
      'isUser': serializer.toJson<bool>(isUser),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MikaStoredMessage copyWith({
    int? id,
    int? conversationId,
    bool? isUser,
    String? content,
    DateTime? createdAt,
  }) => MikaStoredMessage(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    isUser: isUser ?? this.isUser,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
  );
  MikaStoredMessage copyWithCompanion(MikaConversationMessagesCompanion data) {
    return MikaStoredMessage(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      isUser: data.isUser.present ? data.isUser.value : this.isUser,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MikaStoredMessage(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('isUser: $isUser, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, conversationId, isUser, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MikaStoredMessage &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.isUser == this.isUser &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class MikaConversationMessagesCompanion
    extends UpdateCompanion<MikaStoredMessage> {
  final Value<int> id;
  final Value<int> conversationId;
  final Value<bool> isUser;
  final Value<String> content;
  final Value<DateTime> createdAt;
  const MikaConversationMessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.isUser = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MikaConversationMessagesCompanion.insert({
    this.id = const Value.absent(),
    required int conversationId,
    required bool isUser,
    required String content,
    this.createdAt = const Value.absent(),
  }) : conversationId = Value(conversationId),
       isUser = Value(isUser),
       content = Value(content);
  static Insertable<MikaStoredMessage> custom({
    Expression<int>? id,
    Expression<int>? conversationId,
    Expression<bool>? isUser,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (isUser != null) 'is_user': isUser,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MikaConversationMessagesCompanion copyWith({
    Value<int>? id,
    Value<int>? conversationId,
    Value<bool>? isUser,
    Value<String>? content,
    Value<DateTime>? createdAt,
  }) {
    return MikaConversationMessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      isUser: isUser ?? this.isUser,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<int>(conversationId.value);
    }
    if (isUser.present) {
      map['is_user'] = Variable<bool>(isUser.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MikaConversationMessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('isUser: $isUser, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppNotificationsTable extends AppNotifications
    with TableInfo<$AppNotificationsTable, AppNotificationEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppNotificationsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deduplicationKeyMeta = const VerificationMeta(
    'deduplicationKey',
  );
  @override
  late final GeneratedColumn<String> deduplicationKey = GeneratedColumn<String>(
    'deduplication_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    message,
    type,
    deduplicationKey,
    isRead,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppNotificationEntry> instance, {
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
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('deduplication_key')) {
      context.handle(
        _deduplicationKeyMeta,
        deduplicationKey.isAcceptableOrUnknown(
          data['deduplication_key']!,
          _deduplicationKeyMeta,
        ),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppNotificationEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppNotificationEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      deduplicationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deduplication_key'],
      ),
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AppNotificationsTable createAlias(String alias) {
    return $AppNotificationsTable(attachedDatabase, alias);
  }
}

class AppNotificationEntry extends DataClass
    implements Insertable<AppNotificationEntry> {
  final int id;
  final String title;
  final String message;
  final String type;
  final String? deduplicationKey;
  final bool isRead;
  final DateTime createdAt;
  const AppNotificationEntry({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.deduplicationKey,
    required this.isRead,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || deduplicationKey != null) {
      map['deduplication_key'] = Variable<String>(deduplicationKey);
    }
    map['is_read'] = Variable<bool>(isRead);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AppNotificationsCompanion toCompanion(bool nullToAbsent) {
    return AppNotificationsCompanion(
      id: Value(id),
      title: Value(title),
      message: Value(message),
      type: Value(type),
      deduplicationKey: deduplicationKey == null && nullToAbsent
          ? const Value.absent()
          : Value(deduplicationKey),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
    );
  }

  factory AppNotificationEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppNotificationEntry(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      type: serializer.fromJson<String>(json['type']),
      deduplicationKey: serializer.fromJson<String?>(json['deduplicationKey']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'type': serializer.toJson<String>(type),
      'deduplicationKey': serializer.toJson<String?>(deduplicationKey),
      'isRead': serializer.toJson<bool>(isRead),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AppNotificationEntry copyWith({
    int? id,
    String? title,
    String? message,
    String? type,
    Value<String?> deduplicationKey = const Value.absent(),
    bool? isRead,
    DateTime? createdAt,
  }) => AppNotificationEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    message: message ?? this.message,
    type: type ?? this.type,
    deduplicationKey: deduplicationKey.present
        ? deduplicationKey.value
        : this.deduplicationKey,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt ?? this.createdAt,
  );
  AppNotificationEntry copyWithCompanion(AppNotificationsCompanion data) {
    return AppNotificationEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      type: data.type.present ? data.type.value : this.type,
      deduplicationKey: data.deduplicationKey.present
          ? data.deduplicationKey.value
          : this.deduplicationKey,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('deduplicationKey: $deduplicationKey, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    message,
    type,
    deduplicationKey,
    isRead,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppNotificationEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.message == this.message &&
          other.type == this.type &&
          other.deduplicationKey == this.deduplicationKey &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt);
}

class AppNotificationsCompanion extends UpdateCompanion<AppNotificationEntry> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> message;
  final Value<String> type;
  final Value<String?> deduplicationKey;
  final Value<bool> isRead;
  final Value<DateTime> createdAt;
  const AppNotificationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.type = const Value.absent(),
    this.deduplicationKey = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AppNotificationsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String message,
    required String type,
    this.deduplicationKey = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       message = Value(message),
       type = Value(type);
  static Insertable<AppNotificationEntry> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? type,
    Expression<String>? deduplicationKey,
    Expression<bool>? isRead,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (type != null) 'type': type,
      if (deduplicationKey != null) 'deduplication_key': deduplicationKey,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AppNotificationsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? message,
    Value<String>? type,
    Value<String?>? deduplicationKey,
    Value<bool>? isRead,
    Value<DateTime>? createdAt,
  }) {
    return AppNotificationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      deduplicationKey: deduplicationKey ?? this.deduplicationKey,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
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
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (deduplicationKey.present) {
      map['deduplication_key'] = Variable<String>(deduplicationKey.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('deduplicationKey: $deduplicationKey, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppProfilesTable extends AppProfiles
    with TableInfo<$AppProfilesTable, AppProfileEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 0,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayName, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppProfileEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppProfileEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppProfileEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppProfilesTable createAlias(String alias) {
    return $AppProfilesTable(attachedDatabase, alias);
  }
}

class AppProfileEntry extends DataClass implements Insertable<AppProfileEntry> {
  final int id;
  final String displayName;
  final DateTime updatedAt;
  const AppProfileEntry({
    required this.id,
    required this.displayName,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_name'] = Variable<String>(displayName);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppProfilesCompanion toCompanion(bool nullToAbsent) {
    return AppProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppProfileEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppProfileEntry(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String>(displayName),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppProfileEntry copyWith({
    int? id,
    String? displayName,
    DateTime? updatedAt,
  }) => AppProfileEntry(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppProfileEntry copyWithCompanion(AppProfilesCompanion data) {
    return AppProfileEntry(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppProfileEntry(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppProfileEntry &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.updatedAt == this.updatedAt);
}

class AppProfilesCompanion extends UpdateCompanion<AppProfileEntry> {
  final Value<int> id;
  final Value<String> displayName;
  final Value<DateTime> updatedAt;
  const AppProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<AppProfileEntry> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? displayName,
    Value<DateTime>? updatedAt,
  }) {
    return AppProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, LoanEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _borrowerNameMeta = const VerificationMeta(
    'borrowerName',
  );
  @override
  late final GeneratedColumn<String> borrowerName = GeneratedColumn<String>(
    'borrower_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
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
  static const VerificationMeta _sourceWalletIdMeta = const VerificationMeta(
    'sourceWalletId',
  );
  @override
  late final GeneratedColumn<int> sourceWalletId = GeneratedColumn<int>(
    'source_wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
  );
  static const VerificationMeta _loanDateMeta = const VerificationMeta(
    'loanDate',
  );
  @override
  late final GeneratedColumn<DateTime> loanDate = GeneratedColumn<DateTime>(
    'loan_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderDateTimeMeta = const VerificationMeta(
    'reminderDateTime',
  );
  @override
  late final GeneratedColumn<DateTime> reminderDateTime =
      GeneratedColumn<DateTime>(
        'reminder_date_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _reminderRecurrenceMeta =
      const VerificationMeta('reminderRecurrence');
  @override
  late final GeneratedColumn<String> reminderRecurrence =
      GeneratedColumn<String>(
        'reminder_recurrence',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('once'),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    borrowerName,
    amount,
    sourceWalletId,
    loanDate,
    dueDate,
    note,
    isVoided,
    reminderEnabled,
    reminderDateTime,
    reminderRecurrence,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('borrower_name')) {
      context.handle(
        _borrowerNameMeta,
        borrowerName.isAcceptableOrUnknown(
          data['borrower_name']!,
          _borrowerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_borrowerNameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('source_wallet_id')) {
      context.handle(
        _sourceWalletIdMeta,
        sourceWalletId.isAcceptableOrUnknown(
          data['source_wallet_id']!,
          _sourceWalletIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceWalletIdMeta);
    }
    if (data.containsKey('loan_date')) {
      context.handle(
        _loanDateMeta,
        loanDate.isAcceptableOrUnknown(data['loan_date']!, _loanDateMeta),
      );
    } else if (isInserting) {
      context.missing(_loanDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_date_time')) {
      context.handle(
        _reminderDateTimeMeta,
        reminderDateTime.isAcceptableOrUnknown(
          data['reminder_date_time']!,
          _reminderDateTimeMeta,
        ),
      );
    }
    if (data.containsKey('reminder_recurrence')) {
      context.handle(
        _reminderRecurrenceMeta,
        reminderRecurrence.isAcceptableOrUnknown(
          data['reminder_recurrence']!,
          _reminderRecurrenceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      borrowerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}borrower_name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      sourceWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_wallet_id'],
      )!,
      loanDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loan_date'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminder_date_time'],
      ),
      reminderRecurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_recurrence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }
}

class LoanEntry extends DataClass implements Insertable<LoanEntry> {
  final int id;
  final String borrowerName;

  /// Original principal amount lent in Rupiah (> 0).
  final int amount;
  final int sourceWalletId;
  final DateTime loanDate;
  final DateTime? dueDate;
  final String? note;

  /// Soft-void flag so cancelled/reversed loans retain audit history without
  /// contributing to wallet balances or outstanding receivables.
  final bool isVoided;
  final bool reminderEnabled;
  final DateTime? reminderDateTime;

  /// One of: 'once', 'daily', 'weekly', 'monthly'.
  final String reminderRecurrence;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LoanEntry({
    required this.id,
    required this.borrowerName,
    required this.amount,
    required this.sourceWalletId,
    required this.loanDate,
    this.dueDate,
    this.note,
    required this.isVoided,
    required this.reminderEnabled,
    this.reminderDateTime,
    required this.reminderRecurrence,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['borrower_name'] = Variable<String>(borrowerName);
    map['amount'] = Variable<int>(amount);
    map['source_wallet_id'] = Variable<int>(sourceWalletId);
    map['loan_date'] = Variable<DateTime>(loanDate);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_voided'] = Variable<bool>(isVoided);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    if (!nullToAbsent || reminderDateTime != null) {
      map['reminder_date_time'] = Variable<DateTime>(reminderDateTime);
    }
    map['reminder_recurrence'] = Variable<String>(reminderRecurrence);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      id: Value(id),
      borrowerName: Value(borrowerName),
      amount: Value(amount),
      sourceWalletId: Value(sourceWalletId),
      loanDate: Value(loanDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isVoided: Value(isVoided),
      reminderEnabled: Value(reminderEnabled),
      reminderDateTime: reminderDateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderDateTime),
      reminderRecurrence: Value(reminderRecurrence),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LoanEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanEntry(
      id: serializer.fromJson<int>(json['id']),
      borrowerName: serializer.fromJson<String>(json['borrowerName']),
      amount: serializer.fromJson<int>(json['amount']),
      sourceWalletId: serializer.fromJson<int>(json['sourceWalletId']),
      loanDate: serializer.fromJson<DateTime>(json['loanDate']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      note: serializer.fromJson<String?>(json['note']),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderDateTime: serializer.fromJson<DateTime?>(
        json['reminderDateTime'],
      ),
      reminderRecurrence: serializer.fromJson<String>(
        json['reminderRecurrence'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'borrowerName': serializer.toJson<String>(borrowerName),
      'amount': serializer.toJson<int>(amount),
      'sourceWalletId': serializer.toJson<int>(sourceWalletId),
      'loanDate': serializer.toJson<DateTime>(loanDate),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'note': serializer.toJson<String?>(note),
      'isVoided': serializer.toJson<bool>(isVoided),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderDateTime': serializer.toJson<DateTime?>(reminderDateTime),
      'reminderRecurrence': serializer.toJson<String>(reminderRecurrence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LoanEntry copyWith({
    int? id,
    String? borrowerName,
    int? amount,
    int? sourceWalletId,
    DateTime? loanDate,
    Value<DateTime?> dueDate = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? isVoided,
    bool? reminderEnabled,
    Value<DateTime?> reminderDateTime = const Value.absent(),
    String? reminderRecurrence,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LoanEntry(
    id: id ?? this.id,
    borrowerName: borrowerName ?? this.borrowerName,
    amount: amount ?? this.amount,
    sourceWalletId: sourceWalletId ?? this.sourceWalletId,
    loanDate: loanDate ?? this.loanDate,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    note: note.present ? note.value : this.note,
    isVoided: isVoided ?? this.isVoided,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderDateTime: reminderDateTime.present
        ? reminderDateTime.value
        : this.reminderDateTime,
    reminderRecurrence: reminderRecurrence ?? this.reminderRecurrence,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LoanEntry copyWithCompanion(LoansCompanion data) {
    return LoanEntry(
      id: data.id.present ? data.id.value : this.id,
      borrowerName: data.borrowerName.present
          ? data.borrowerName.value
          : this.borrowerName,
      amount: data.amount.present ? data.amount.value : this.amount,
      sourceWalletId: data.sourceWalletId.present
          ? data.sourceWalletId.value
          : this.sourceWalletId,
      loanDate: data.loanDate.present ? data.loanDate.value : this.loanDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      note: data.note.present ? data.note.value : this.note,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderDateTime: data.reminderDateTime.present
          ? data.reminderDateTime.value
          : this.reminderDateTime,
      reminderRecurrence: data.reminderRecurrence.present
          ? data.reminderRecurrence.value
          : this.reminderRecurrence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanEntry(')
          ..write('id: $id, ')
          ..write('borrowerName: $borrowerName, ')
          ..write('amount: $amount, ')
          ..write('sourceWalletId: $sourceWalletId, ')
          ..write('loanDate: $loanDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDateTime: $reminderDateTime, ')
          ..write('reminderRecurrence: $reminderRecurrence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    borrowerName,
    amount,
    sourceWalletId,
    loanDate,
    dueDate,
    note,
    isVoided,
    reminderEnabled,
    reminderDateTime,
    reminderRecurrence,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanEntry &&
          other.id == this.id &&
          other.borrowerName == this.borrowerName &&
          other.amount == this.amount &&
          other.sourceWalletId == this.sourceWalletId &&
          other.loanDate == this.loanDate &&
          other.dueDate == this.dueDate &&
          other.note == this.note &&
          other.isVoided == this.isVoided &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderDateTime == this.reminderDateTime &&
          other.reminderRecurrence == this.reminderRecurrence &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LoansCompanion extends UpdateCompanion<LoanEntry> {
  final Value<int> id;
  final Value<String> borrowerName;
  final Value<int> amount;
  final Value<int> sourceWalletId;
  final Value<DateTime> loanDate;
  final Value<DateTime?> dueDate;
  final Value<String?> note;
  final Value<bool> isVoided;
  final Value<bool> reminderEnabled;
  final Value<DateTime?> reminderDateTime;
  final Value<String> reminderRecurrence;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.borrowerName = const Value.absent(),
    this.amount = const Value.absent(),
    this.sourceWalletId = const Value.absent(),
    this.loanDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDateTime = const Value.absent(),
    this.reminderRecurrence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LoansCompanion.insert({
    this.id = const Value.absent(),
    required String borrowerName,
    required int amount,
    required int sourceWalletId,
    required DateTime loanDate,
    this.dueDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDateTime = const Value.absent(),
    this.reminderRecurrence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : borrowerName = Value(borrowerName),
       amount = Value(amount),
       sourceWalletId = Value(sourceWalletId),
       loanDate = Value(loanDate);
  static Insertable<LoanEntry> custom({
    Expression<int>? id,
    Expression<String>? borrowerName,
    Expression<int>? amount,
    Expression<int>? sourceWalletId,
    Expression<DateTime>? loanDate,
    Expression<DateTime>? dueDate,
    Expression<String>? note,
    Expression<bool>? isVoided,
    Expression<bool>? reminderEnabled,
    Expression<DateTime>? reminderDateTime,
    Expression<String>? reminderRecurrence,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (borrowerName != null) 'borrower_name': borrowerName,
      if (amount != null) 'amount': amount,
      if (sourceWalletId != null) 'source_wallet_id': sourceWalletId,
      if (loanDate != null) 'loan_date': loanDate,
      if (dueDate != null) 'due_date': dueDate,
      if (note != null) 'note': note,
      if (isVoided != null) 'is_voided': isVoided,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderDateTime != null) 'reminder_date_time': reminderDateTime,
      if (reminderRecurrence != null) 'reminder_recurrence': reminderRecurrence,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LoansCompanion copyWith({
    Value<int>? id,
    Value<String>? borrowerName,
    Value<int>? amount,
    Value<int>? sourceWalletId,
    Value<DateTime>? loanDate,
    Value<DateTime?>? dueDate,
    Value<String?>? note,
    Value<bool>? isVoided,
    Value<bool>? reminderEnabled,
    Value<DateTime?>? reminderDateTime,
    Value<String>? reminderRecurrence,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return LoansCompanion(
      id: id ?? this.id,
      borrowerName: borrowerName ?? this.borrowerName,
      amount: amount ?? this.amount,
      sourceWalletId: sourceWalletId ?? this.sourceWalletId,
      loanDate: loanDate ?? this.loanDate,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      isVoided: isVoided ?? this.isVoided,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDateTime: reminderDateTime ?? this.reminderDateTime,
      reminderRecurrence: reminderRecurrence ?? this.reminderRecurrence,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (borrowerName.present) {
      map['borrower_name'] = Variable<String>(borrowerName.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (sourceWalletId.present) {
      map['source_wallet_id'] = Variable<int>(sourceWalletId.value);
    }
    if (loanDate.present) {
      map['loan_date'] = Variable<DateTime>(loanDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderDateTime.present) {
      map['reminder_date_time'] = Variable<DateTime>(reminderDateTime.value);
    }
    if (reminderRecurrence.present) {
      map['reminder_recurrence'] = Variable<String>(reminderRecurrence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('id: $id, ')
          ..write('borrowerName: $borrowerName, ')
          ..write('amount: $amount, ')
          ..write('sourceWalletId: $sourceWalletId, ')
          ..write('loanDate: $loanDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDateTime: $reminderDateTime, ')
          ..write('reminderRecurrence: $reminderRecurrence, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LoanRepaymentsTable extends LoanRepayments
    with TableInfo<$LoanRepaymentsTable, LoanRepaymentEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanRepaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id)',
    ),
  );
  static const VerificationMeta _destinationWalletIdMeta =
      const VerificationMeta('destinationWalletId');
  @override
  late final GeneratedColumn<int> destinationWalletId = GeneratedColumn<int>(
    'destination_wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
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
  static const VerificationMeta _repaymentDateMeta = const VerificationMeta(
    'repaymentDate',
  );
  @override
  late final GeneratedColumn<DateTime> repaymentDate =
      GeneratedColumn<DateTime>(
        'repayment_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loanId,
    destinationWalletId,
    amount,
    repaymentDate,
    note,
    isVoided,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_repayments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanRepaymentEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('destination_wallet_id')) {
      context.handle(
        _destinationWalletIdMeta,
        destinationWalletId.isAcceptableOrUnknown(
          data['destination_wallet_id']!,
          _destinationWalletIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationWalletIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('repayment_date')) {
      context.handle(
        _repaymentDateMeta,
        repaymentDate.isAcceptableOrUnknown(
          data['repayment_date']!,
          _repaymentDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repaymentDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanRepaymentEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanRepaymentEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      destinationWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}destination_wallet_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      repaymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}repayment_date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LoanRepaymentsTable createAlias(String alias) {
    return $LoanRepaymentsTable(attachedDatabase, alias);
  }
}

class LoanRepaymentEntry extends DataClass
    implements Insertable<LoanRepaymentEntry> {
  final int id;
  final int loanId;
  final int destinationWalletId;

  /// Repayment amount received in Rupiah (> 0).
  final int amount;
  final DateTime repaymentDate;
  final String? note;

  /// Soft-void flag so reversed repayments retain audit history without
  /// affecting wallet balances or loan outstanding amounts.
  final bool isVoided;
  final DateTime createdAt;
  const LoanRepaymentEntry({
    required this.id,
    required this.loanId,
    required this.destinationWalletId,
    required this.amount,
    required this.repaymentDate,
    this.note,
    required this.isVoided,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['destination_wallet_id'] = Variable<int>(destinationWalletId);
    map['amount'] = Variable<int>(amount);
    map['repayment_date'] = Variable<DateTime>(repaymentDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_voided'] = Variable<bool>(isVoided);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoanRepaymentsCompanion toCompanion(bool nullToAbsent) {
    return LoanRepaymentsCompanion(
      id: Value(id),
      loanId: Value(loanId),
      destinationWalletId: Value(destinationWalletId),
      amount: Value(amount),
      repaymentDate: Value(repaymentDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isVoided: Value(isVoided),
      createdAt: Value(createdAt),
    );
  }

  factory LoanRepaymentEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanRepaymentEntry(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      destinationWalletId: serializer.fromJson<int>(
        json['destinationWalletId'],
      ),
      amount: serializer.fromJson<int>(json['amount']),
      repaymentDate: serializer.fromJson<DateTime>(json['repaymentDate']),
      note: serializer.fromJson<String?>(json['note']),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'destinationWalletId': serializer.toJson<int>(destinationWalletId),
      'amount': serializer.toJson<int>(amount),
      'repaymentDate': serializer.toJson<DateTime>(repaymentDate),
      'note': serializer.toJson<String?>(note),
      'isVoided': serializer.toJson<bool>(isVoided),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LoanRepaymentEntry copyWith({
    int? id,
    int? loanId,
    int? destinationWalletId,
    int? amount,
    DateTime? repaymentDate,
    Value<String?> note = const Value.absent(),
    bool? isVoided,
    DateTime? createdAt,
  }) => LoanRepaymentEntry(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    destinationWalletId: destinationWalletId ?? this.destinationWalletId,
    amount: amount ?? this.amount,
    repaymentDate: repaymentDate ?? this.repaymentDate,
    note: note.present ? note.value : this.note,
    isVoided: isVoided ?? this.isVoided,
    createdAt: createdAt ?? this.createdAt,
  );
  LoanRepaymentEntry copyWithCompanion(LoanRepaymentsCompanion data) {
    return LoanRepaymentEntry(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      destinationWalletId: data.destinationWalletId.present
          ? data.destinationWalletId.value
          : this.destinationWalletId,
      amount: data.amount.present ? data.amount.value : this.amount,
      repaymentDate: data.repaymentDate.present
          ? data.repaymentDate.value
          : this.repaymentDate,
      note: data.note.present ? data.note.value : this.note,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanRepaymentEntry(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('destinationWalletId: $destinationWalletId, ')
          ..write('amount: $amount, ')
          ..write('repaymentDate: $repaymentDate, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    destinationWalletId,
    amount,
    repaymentDate,
    note,
    isVoided,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanRepaymentEntry &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.destinationWalletId == this.destinationWalletId &&
          other.amount == this.amount &&
          other.repaymentDate == this.repaymentDate &&
          other.note == this.note &&
          other.isVoided == this.isVoided &&
          other.createdAt == this.createdAt);
}

class LoanRepaymentsCompanion extends UpdateCompanion<LoanRepaymentEntry> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<int> destinationWalletId;
  final Value<int> amount;
  final Value<DateTime> repaymentDate;
  final Value<String?> note;
  final Value<bool> isVoided;
  final Value<DateTime> createdAt;
  const LoanRepaymentsCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.destinationWalletId = const Value.absent(),
    this.amount = const Value.absent(),
    this.repaymentDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LoanRepaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required int destinationWalletId,
    required int amount,
    required DateTime repaymentDate,
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : loanId = Value(loanId),
       destinationWalletId = Value(destinationWalletId),
       amount = Value(amount),
       repaymentDate = Value(repaymentDate);
  static Insertable<LoanRepaymentEntry> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<int>? destinationWalletId,
    Expression<int>? amount,
    Expression<DateTime>? repaymentDate,
    Expression<String>? note,
    Expression<bool>? isVoided,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (destinationWalletId != null)
        'destination_wallet_id': destinationWalletId,
      if (amount != null) 'amount': amount,
      if (repaymentDate != null) 'repayment_date': repaymentDate,
      if (note != null) 'note': note,
      if (isVoided != null) 'is_voided': isVoided,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LoanRepaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<int>? destinationWalletId,
    Value<int>? amount,
    Value<DateTime>? repaymentDate,
    Value<String?>? note,
    Value<bool>? isVoided,
    Value<DateTime>? createdAt,
  }) {
    return LoanRepaymentsCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      destinationWalletId: destinationWalletId ?? this.destinationWalletId,
      amount: amount ?? this.amount,
      repaymentDate: repaymentDate ?? this.repaymentDate,
      note: note ?? this.note,
      isVoided: isVoided ?? this.isVoided,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (destinationWalletId.present) {
      map['destination_wallet_id'] = Variable<int>(destinationWalletId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (repaymentDate.present) {
      map['repayment_date'] = Variable<DateTime>(repaymentDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanRepaymentsCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('destinationWalletId: $destinationWalletId, ')
          ..write('amount: $amount, ')
          ..write('repaymentDate: $repaymentDate, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavingsMovementsTable extends SavingsMovements
    with TableInfo<$SavingsMovementsTable, SavingsMovementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_goals (id)',
    ),
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  @override
  late final GeneratedColumn<int> walletId = GeneratedColumn<int>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wallets (id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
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
  static const VerificationMeta _movementDateMeta = const VerificationMeta(
    'movementDate',
  );
  @override
  late final GeneratedColumn<DateTime> movementDate = GeneratedColumn<DateTime>(
    'movement_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transferIdMeta = const VerificationMeta(
    'transferId',
  );
  @override
  late final GeneratedColumn<int> transferId = GeneratedColumn<int>(
    'transfer_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transfers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _isLegacyVirtualMeta = const VerificationMeta(
    'isLegacyVirtual',
  );
  @override
  late final GeneratedColumn<bool> isLegacyVirtual = GeneratedColumn<bool>(
    'is_legacy_virtual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_legacy_virtual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _linkedIncomeTransactionIdMeta =
      const VerificationMeta('linkedIncomeTransactionId');
  @override
  late final GeneratedColumn<int> linkedIncomeTransactionId =
      GeneratedColumn<int>(
        'linked_income_transaction_id',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES transactions (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVoidedMeta = const VerificationMeta(
    'isVoided',
  );
  @override
  late final GeneratedColumn<bool> isVoided = GeneratedColumn<bool>(
    'is_voided',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_voided" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    walletId,
    type,
    amount,
    movementDate,
    transferId,
    isLegacyVirtual,
    linkedIncomeTransactionId,
    note,
    isVoided,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsMovementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('movement_date')) {
      context.handle(
        _movementDateMeta,
        movementDate.isAcceptableOrUnknown(
          data['movement_date']!,
          _movementDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementDateMeta);
    }
    if (data.containsKey('transfer_id')) {
      context.handle(
        _transferIdMeta,
        transferId.isAcceptableOrUnknown(data['transfer_id']!, _transferIdMeta),
      );
    }
    if (data.containsKey('is_legacy_virtual')) {
      context.handle(
        _isLegacyVirtualMeta,
        isLegacyVirtual.isAcceptableOrUnknown(
          data['is_legacy_virtual']!,
          _isLegacyVirtualMeta,
        ),
      );
    }
    if (data.containsKey('linked_income_transaction_id')) {
      context.handle(
        _linkedIncomeTransactionIdMeta,
        linkedIncomeTransactionId.isAcceptableOrUnknown(
          data['linked_income_transaction_id']!,
          _linkedIncomeTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_voided')) {
      context.handle(
        _isVoidedMeta,
        isVoided.isAcceptableOrUnknown(data['is_voided']!, _isVoidedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsMovementEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsMovementEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wallet_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      movementDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}movement_date'],
      )!,
      transferId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transfer_id'],
      ),
      isLegacyVirtual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_legacy_virtual'],
      )!,
      linkedIncomeTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_income_transaction_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isVoided: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_voided'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavingsMovementsTable createAlias(String alias) {
    return $SavingsMovementsTable(attachedDatabase, alias);
  }
}

class SavingsMovementEntry extends DataClass
    implements Insertable<SavingsMovementEntry> {
  final int id;
  final int goalId;

  /// Associated wallet: Savings Wallet for contribution/allocation, or
  /// destination wallet for withdrawal.
  final int walletId;

  /// One of: 'contribution', 'withdrawal', or 'allocation'.
  final String type;

  /// Movement amount in Rupiah (> 0).
  final int amount;
  final DateTime movementDate;

  /// Optional link to the logical wallet-to-wallet [Transfers] record backing
  /// this real savings transfer. Null for unallocated internal allocations or
  /// legacy v10 virtual entries.
  final int? transferId;

  /// Marks records migrated from the legacy v10 virtual allocation ledger so
  /// they remain preserved and distinguishable from confirmed wallet transfers.
  final bool isLegacyVirtual;

  /// Optional link to the ordinary income transaction that triggered this
  /// savings contribution. Set to null if the income transaction is deleted.
  final int? linkedIncomeTransactionId;
  final String? note;

  /// Soft-void flag so reversed entries retain audit history without affecting
  /// wallet balances or savings totals.
  final bool isVoided;
  final DateTime createdAt;
  const SavingsMovementEntry({
    required this.id,
    required this.goalId,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.movementDate,
    this.transferId,
    required this.isLegacyVirtual,
    this.linkedIncomeTransactionId,
    this.note,
    required this.isVoided,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['wallet_id'] = Variable<int>(walletId);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['movement_date'] = Variable<DateTime>(movementDate);
    if (!nullToAbsent || transferId != null) {
      map['transfer_id'] = Variable<int>(transferId);
    }
    map['is_legacy_virtual'] = Variable<bool>(isLegacyVirtual);
    if (!nullToAbsent || linkedIncomeTransactionId != null) {
      map['linked_income_transaction_id'] = Variable<int>(
        linkedIncomeTransactionId,
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_voided'] = Variable<bool>(isVoided);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavingsMovementsCompanion toCompanion(bool nullToAbsent) {
    return SavingsMovementsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      walletId: Value(walletId),
      type: Value(type),
      amount: Value(amount),
      movementDate: Value(movementDate),
      transferId: transferId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferId),
      isLegacyVirtual: Value(isLegacyVirtual),
      linkedIncomeTransactionId:
          linkedIncomeTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedIncomeTransactionId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isVoided: Value(isVoided),
      createdAt: Value(createdAt),
    );
  }

  factory SavingsMovementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsMovementEntry(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      walletId: serializer.fromJson<int>(json['walletId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      movementDate: serializer.fromJson<DateTime>(json['movementDate']),
      transferId: serializer.fromJson<int?>(json['transferId']),
      isLegacyVirtual: serializer.fromJson<bool>(json['isLegacyVirtual']),
      linkedIncomeTransactionId: serializer.fromJson<int?>(
        json['linkedIncomeTransactionId'],
      ),
      note: serializer.fromJson<String?>(json['note']),
      isVoided: serializer.fromJson<bool>(json['isVoided']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'walletId': serializer.toJson<int>(walletId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'movementDate': serializer.toJson<DateTime>(movementDate),
      'transferId': serializer.toJson<int?>(transferId),
      'isLegacyVirtual': serializer.toJson<bool>(isLegacyVirtual),
      'linkedIncomeTransactionId': serializer.toJson<int?>(
        linkedIncomeTransactionId,
      ),
      'note': serializer.toJson<String?>(note),
      'isVoided': serializer.toJson<bool>(isVoided),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavingsMovementEntry copyWith({
    int? id,
    int? goalId,
    int? walletId,
    String? type,
    int? amount,
    DateTime? movementDate,
    Value<int?> transferId = const Value.absent(),
    bool? isLegacyVirtual,
    Value<int?> linkedIncomeTransactionId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? isVoided,
    DateTime? createdAt,
  }) => SavingsMovementEntry(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    walletId: walletId ?? this.walletId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    movementDate: movementDate ?? this.movementDate,
    transferId: transferId.present ? transferId.value : this.transferId,
    isLegacyVirtual: isLegacyVirtual ?? this.isLegacyVirtual,
    linkedIncomeTransactionId: linkedIncomeTransactionId.present
        ? linkedIncomeTransactionId.value
        : this.linkedIncomeTransactionId,
    note: note.present ? note.value : this.note,
    isVoided: isVoided ?? this.isVoided,
    createdAt: createdAt ?? this.createdAt,
  );
  SavingsMovementEntry copyWithCompanion(SavingsMovementsCompanion data) {
    return SavingsMovementEntry(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      movementDate: data.movementDate.present
          ? data.movementDate.value
          : this.movementDate,
      transferId: data.transferId.present
          ? data.transferId.value
          : this.transferId,
      isLegacyVirtual: data.isLegacyVirtual.present
          ? data.isLegacyVirtual.value
          : this.isLegacyVirtual,
      linkedIncomeTransactionId: data.linkedIncomeTransactionId.present
          ? data.linkedIncomeTransactionId.value
          : this.linkedIncomeTransactionId,
      note: data.note.present ? data.note.value : this.note,
      isVoided: data.isVoided.present ? data.isVoided.value : this.isVoided,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsMovementEntry(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('walletId: $walletId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('movementDate: $movementDate, ')
          ..write('transferId: $transferId, ')
          ..write('isLegacyVirtual: $isLegacyVirtual, ')
          ..write('linkedIncomeTransactionId: $linkedIncomeTransactionId, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goalId,
    walletId,
    type,
    amount,
    movementDate,
    transferId,
    isLegacyVirtual,
    linkedIncomeTransactionId,
    note,
    isVoided,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsMovementEntry &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.walletId == this.walletId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.movementDate == this.movementDate &&
          other.transferId == this.transferId &&
          other.isLegacyVirtual == this.isLegacyVirtual &&
          other.linkedIncomeTransactionId == this.linkedIncomeTransactionId &&
          other.note == this.note &&
          other.isVoided == this.isVoided &&
          other.createdAt == this.createdAt);
}

class SavingsMovementsCompanion extends UpdateCompanion<SavingsMovementEntry> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<int> walletId;
  final Value<String> type;
  final Value<int> amount;
  final Value<DateTime> movementDate;
  final Value<int?> transferId;
  final Value<bool> isLegacyVirtual;
  final Value<int?> linkedIncomeTransactionId;
  final Value<String?> note;
  final Value<bool> isVoided;
  final Value<DateTime> createdAt;
  const SavingsMovementsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.movementDate = const Value.absent(),
    this.transferId = const Value.absent(),
    this.isLegacyVirtual = const Value.absent(),
    this.linkedIncomeTransactionId = const Value.absent(),
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavingsMovementsCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required int walletId,
    required String type,
    required int amount,
    required DateTime movementDate,
    this.transferId = const Value.absent(),
    this.isLegacyVirtual = const Value.absent(),
    this.linkedIncomeTransactionId = const Value.absent(),
    this.note = const Value.absent(),
    this.isVoided = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : goalId = Value(goalId),
       walletId = Value(walletId),
       type = Value(type),
       amount = Value(amount),
       movementDate = Value(movementDate);
  static Insertable<SavingsMovementEntry> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<int>? walletId,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<DateTime>? movementDate,
    Expression<int>? transferId,
    Expression<bool>? isLegacyVirtual,
    Expression<int>? linkedIncomeTransactionId,
    Expression<String>? note,
    Expression<bool>? isVoided,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (walletId != null) 'wallet_id': walletId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (movementDate != null) 'movement_date': movementDate,
      if (transferId != null) 'transfer_id': transferId,
      if (isLegacyVirtual != null) 'is_legacy_virtual': isLegacyVirtual,
      if (linkedIncomeTransactionId != null)
        'linked_income_transaction_id': linkedIncomeTransactionId,
      if (note != null) 'note': note,
      if (isVoided != null) 'is_voided': isVoided,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavingsMovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<int>? walletId,
    Value<String>? type,
    Value<int>? amount,
    Value<DateTime>? movementDate,
    Value<int?>? transferId,
    Value<bool>? isLegacyVirtual,
    Value<int?>? linkedIncomeTransactionId,
    Value<String?>? note,
    Value<bool>? isVoided,
    Value<DateTime>? createdAt,
  }) {
    return SavingsMovementsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      walletId: walletId ?? this.walletId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      movementDate: movementDate ?? this.movementDate,
      transferId: transferId ?? this.transferId,
      isLegacyVirtual: isLegacyVirtual ?? this.isLegacyVirtual,
      linkedIncomeTransactionId:
          linkedIncomeTransactionId ?? this.linkedIncomeTransactionId,
      note: note ?? this.note,
      isVoided: isVoided ?? this.isVoided,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<int>(walletId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (movementDate.present) {
      map['movement_date'] = Variable<DateTime>(movementDate.value);
    }
    if (transferId.present) {
      map['transfer_id'] = Variable<int>(transferId.value);
    }
    if (isLegacyVirtual.present) {
      map['is_legacy_virtual'] = Variable<bool>(isLegacyVirtual.value);
    }
    if (linkedIncomeTransactionId.present) {
      map['linked_income_transaction_id'] = Variable<int>(
        linkedIncomeTransactionId.value,
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isVoided.present) {
      map['is_voided'] = Variable<bool>(isVoided.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsMovementsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('walletId: $walletId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('movementDate: $movementDate, ')
          ..write('transferId: $transferId, ')
          ..write('isLegacyVirtual: $isLegacyVirtual, ')
          ..write('linkedIncomeTransactionId: $linkedIncomeTransactionId, ')
          ..write('note: $note, ')
          ..write('isVoided: $isVoided, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavingsIncomeReminderEventsTable extends SavingsIncomeReminderEvents
    with
        TableInfo<
          $SavingsIncomeReminderEventsTable,
          SavingsIncomeReminderEventEntry
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsIncomeReminderEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _incomeTransactionIdMeta =
      const VerificationMeta('incomeTransactionId');
  @override
  late final GeneratedColumn<int> incomeTransactionId = GeneratedColumn<int>(
    'income_transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES transactions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsMovementIdMeta = const VerificationMeta(
    'savingsMovementId',
  );
  @override
  late final GeneratedColumn<int> savingsMovementId = GeneratedColumn<int>(
    'savings_movement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_movements (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _handledAtMeta = const VerificationMeta(
    'handledAt',
  );
  @override
  late final GeneratedColumn<DateTime> handledAt = GeneratedColumn<DateTime>(
    'handled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    incomeTransactionId,
    outcome,
    savingsMovementId,
    handledAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_income_reminder_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsIncomeReminderEventEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('income_transaction_id')) {
      context.handle(
        _incomeTransactionIdMeta,
        incomeTransactionId.isAcceptableOrUnknown(
          data['income_transaction_id']!,
          _incomeTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incomeTransactionIdMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('savings_movement_id')) {
      context.handle(
        _savingsMovementIdMeta,
        savingsMovementId.isAcceptableOrUnknown(
          data['savings_movement_id']!,
          _savingsMovementIdMeta,
        ),
      );
    }
    if (data.containsKey('handled_at')) {
      context.handle(
        _handledAtMeta,
        handledAt.isAcceptableOrUnknown(data['handled_at']!, _handledAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsIncomeReminderEventEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsIncomeReminderEventEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      incomeTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}income_transaction_id'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      savingsMovementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}savings_movement_id'],
      ),
      handledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}handled_at'],
      )!,
    );
  }

  @override
  $SavingsIncomeReminderEventsTable createAlias(String alias) {
    return $SavingsIncomeReminderEventsTable(attachedDatabase, alias);
  }
}

class SavingsIncomeReminderEventEntry extends DataClass
    implements Insertable<SavingsIncomeReminderEventEntry> {
  final int id;
  final int incomeTransactionId;

  /// Either 'contributed' or 'skipped'.
  final String outcome;
  final int? savingsMovementId;
  final DateTime handledAt;
  const SavingsIncomeReminderEventEntry({
    required this.id,
    required this.incomeTransactionId,
    required this.outcome,
    this.savingsMovementId,
    required this.handledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['income_transaction_id'] = Variable<int>(incomeTransactionId);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || savingsMovementId != null) {
      map['savings_movement_id'] = Variable<int>(savingsMovementId);
    }
    map['handled_at'] = Variable<DateTime>(handledAt);
    return map;
  }

  SavingsIncomeReminderEventsCompanion toCompanion(bool nullToAbsent) {
    return SavingsIncomeReminderEventsCompanion(
      id: Value(id),
      incomeTransactionId: Value(incomeTransactionId),
      outcome: Value(outcome),
      savingsMovementId: savingsMovementId == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsMovementId),
      handledAt: Value(handledAt),
    );
  }

  factory SavingsIncomeReminderEventEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsIncomeReminderEventEntry(
      id: serializer.fromJson<int>(json['id']),
      incomeTransactionId: serializer.fromJson<int>(
        json['incomeTransactionId'],
      ),
      outcome: serializer.fromJson<String>(json['outcome']),
      savingsMovementId: serializer.fromJson<int?>(json['savingsMovementId']),
      handledAt: serializer.fromJson<DateTime>(json['handledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'incomeTransactionId': serializer.toJson<int>(incomeTransactionId),
      'outcome': serializer.toJson<String>(outcome),
      'savingsMovementId': serializer.toJson<int?>(savingsMovementId),
      'handledAt': serializer.toJson<DateTime>(handledAt),
    };
  }

  SavingsIncomeReminderEventEntry copyWith({
    int? id,
    int? incomeTransactionId,
    String? outcome,
    Value<int?> savingsMovementId = const Value.absent(),
    DateTime? handledAt,
  }) => SavingsIncomeReminderEventEntry(
    id: id ?? this.id,
    incomeTransactionId: incomeTransactionId ?? this.incomeTransactionId,
    outcome: outcome ?? this.outcome,
    savingsMovementId: savingsMovementId.present
        ? savingsMovementId.value
        : this.savingsMovementId,
    handledAt: handledAt ?? this.handledAt,
  );
  SavingsIncomeReminderEventEntry copyWithCompanion(
    SavingsIncomeReminderEventsCompanion data,
  ) {
    return SavingsIncomeReminderEventEntry(
      id: data.id.present ? data.id.value : this.id,
      incomeTransactionId: data.incomeTransactionId.present
          ? data.incomeTransactionId.value
          : this.incomeTransactionId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      savingsMovementId: data.savingsMovementId.present
          ? data.savingsMovementId.value
          : this.savingsMovementId,
      handledAt: data.handledAt.present ? data.handledAt.value : this.handledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsIncomeReminderEventEntry(')
          ..write('id: $id, ')
          ..write('incomeTransactionId: $incomeTransactionId, ')
          ..write('outcome: $outcome, ')
          ..write('savingsMovementId: $savingsMovementId, ')
          ..write('handledAt: $handledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    incomeTransactionId,
    outcome,
    savingsMovementId,
    handledAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsIncomeReminderEventEntry &&
          other.id == this.id &&
          other.incomeTransactionId == this.incomeTransactionId &&
          other.outcome == this.outcome &&
          other.savingsMovementId == this.savingsMovementId &&
          other.handledAt == this.handledAt);
}

class SavingsIncomeReminderEventsCompanion
    extends UpdateCompanion<SavingsIncomeReminderEventEntry> {
  final Value<int> id;
  final Value<int> incomeTransactionId;
  final Value<String> outcome;
  final Value<int?> savingsMovementId;
  final Value<DateTime> handledAt;
  const SavingsIncomeReminderEventsCompanion({
    this.id = const Value.absent(),
    this.incomeTransactionId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.savingsMovementId = const Value.absent(),
    this.handledAt = const Value.absent(),
  });
  SavingsIncomeReminderEventsCompanion.insert({
    this.id = const Value.absent(),
    required int incomeTransactionId,
    required String outcome,
    this.savingsMovementId = const Value.absent(),
    this.handledAt = const Value.absent(),
  }) : incomeTransactionId = Value(incomeTransactionId),
       outcome = Value(outcome);
  static Insertable<SavingsIncomeReminderEventEntry> custom({
    Expression<int>? id,
    Expression<int>? incomeTransactionId,
    Expression<String>? outcome,
    Expression<int>? savingsMovementId,
    Expression<DateTime>? handledAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (incomeTransactionId != null)
        'income_transaction_id': incomeTransactionId,
      if (outcome != null) 'outcome': outcome,
      if (savingsMovementId != null) 'savings_movement_id': savingsMovementId,
      if (handledAt != null) 'handled_at': handledAt,
    });
  }

  SavingsIncomeReminderEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? incomeTransactionId,
    Value<String>? outcome,
    Value<int?>? savingsMovementId,
    Value<DateTime>? handledAt,
  }) {
    return SavingsIncomeReminderEventsCompanion(
      id: id ?? this.id,
      incomeTransactionId: incomeTransactionId ?? this.incomeTransactionId,
      outcome: outcome ?? this.outcome,
      savingsMovementId: savingsMovementId ?? this.savingsMovementId,
      handledAt: handledAt ?? this.handledAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (incomeTransactionId.present) {
      map['income_transaction_id'] = Variable<int>(incomeTransactionId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (savingsMovementId.present) {
      map['savings_movement_id'] = Variable<int>(savingsMovementId.value);
    }
    if (handledAt.present) {
      map['handled_at'] = Variable<DateTime>(handledAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsIncomeReminderEventsCompanion(')
          ..write('id: $id, ')
          ..write('incomeTransactionId: $incomeTransactionId, ')
          ..write('outcome: $outcome, ')
          ..write('savingsMovementId: $savingsMovementId, ')
          ..write('handledAt: $handledAt')
          ..write(')'))
        .toString();
  }
}

class $ExpLedgerTable extends ExpLedger
    with TableInfo<$ExpLedgerTable, ExpLedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpLedgerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventKeyMeta = const VerificationMeta(
    'eventKey',
  );
  @override
  late final GeneratedColumn<String> eventKey = GeneratedColumn<String>(
    'event_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourceEventTypeMeta = const VerificationMeta(
    'sourceEventType',
  );
  @override
  late final GeneratedColumn<String> sourceEventType = GeneratedColumn<String>(
    'source_event_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRecordIdMeta = const VerificationMeta(
    'sourceRecordId',
  );
  @override
  late final GeneratedColumn<int> sourceRecordId = GeneratedColumn<int>(
    'source_record_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expAmountMeta = const VerificationMeta(
    'expAmount',
  );
  @override
  late final GeneratedColumn<int> expAmount = GeneratedColumn<int>(
    'exp_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardCategoryMeta = const VerificationMeta(
    'rewardCategory',
  );
  @override
  late final GeneratedColumn<String> rewardCategory = GeneratedColumn<String>(
    'reward_category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardMonthMeta = const VerificationMeta(
    'rewardMonth',
  );
  @override
  late final GeneratedColumn<String> rewardMonth = GeneratedColumn<String>(
    'reward_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventKey,
    sourceEventType,
    sourceRecordId,
    expAmount,
    rewardCategory,
    rewardMonth,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exp_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpLedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_key')) {
      context.handle(
        _eventKeyMeta,
        eventKey.isAcceptableOrUnknown(data['event_key']!, _eventKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_eventKeyMeta);
    }
    if (data.containsKey('source_event_type')) {
      context.handle(
        _sourceEventTypeMeta,
        sourceEventType.isAcceptableOrUnknown(
          data['source_event_type']!,
          _sourceEventTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEventTypeMeta);
    }
    if (data.containsKey('source_record_id')) {
      context.handle(
        _sourceRecordIdMeta,
        sourceRecordId.isAcceptableOrUnknown(
          data['source_record_id']!,
          _sourceRecordIdMeta,
        ),
      );
    }
    if (data.containsKey('exp_amount')) {
      context.handle(
        _expAmountMeta,
        expAmount.isAcceptableOrUnknown(data['exp_amount']!, _expAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_expAmountMeta);
    }
    if (data.containsKey('reward_category')) {
      context.handle(
        _rewardCategoryMeta,
        rewardCategory.isAcceptableOrUnknown(
          data['reward_category']!,
          _rewardCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rewardCategoryMeta);
    }
    if (data.containsKey('reward_month')) {
      context.handle(
        _rewardMonthMeta,
        rewardMonth.isAcceptableOrUnknown(
          data['reward_month']!,
          _rewardMonthMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpLedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpLedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_key'],
      )!,
      sourceEventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_type'],
      )!,
      sourceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_record_id'],
      ),
      expAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exp_amount'],
      )!,
      rewardCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_category'],
      )!,
      rewardMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_month'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpLedgerTable createAlias(String alias) {
    return $ExpLedgerTable(attachedDatabase, alias);
  }
}

class ExpLedgerEntry extends DataClass implements Insertable<ExpLedgerEntry> {
  final int id;

  /// Globally unique idempotency key (e.g. `expense:42`, `loan:7`,
  /// `repayment:12`, `income_month:2026-12:seq:1`).
  final String eventKey;

  /// Source event type (`expense`, `income`, `income_adjustment`,
  /// `loan_disbursement`, `loan_repayment`, `expense_reversal`,
  /// `loan_reversal`, `repayment_reversal`).
  final String sourceEventType;

  /// Primary key of the originating financial record when applicable.
  final int? sourceRecordId;

  /// EXP delta (positive for awards, negative for compensating adjustments).
  final int expAmount;

  /// Category (`non_income_fixed`, `monthly_income_progressive`,
  /// `compensating_adjustment`).
  final String rewardCategory;

  /// Local calendar month (`YYYY-MM`) for monthly progressive income entries.
  final String? rewardMonth;
  final DateTime createdAt;
  const ExpLedgerEntry({
    required this.id,
    required this.eventKey,
    required this.sourceEventType,
    this.sourceRecordId,
    required this.expAmount,
    required this.rewardCategory,
    this.rewardMonth,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_key'] = Variable<String>(eventKey);
    map['source_event_type'] = Variable<String>(sourceEventType);
    if (!nullToAbsent || sourceRecordId != null) {
      map['source_record_id'] = Variable<int>(sourceRecordId);
    }
    map['exp_amount'] = Variable<int>(expAmount);
    map['reward_category'] = Variable<String>(rewardCategory);
    if (!nullToAbsent || rewardMonth != null) {
      map['reward_month'] = Variable<String>(rewardMonth);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpLedgerCompanion toCompanion(bool nullToAbsent) {
    return ExpLedgerCompanion(
      id: Value(id),
      eventKey: Value(eventKey),
      sourceEventType: Value(sourceEventType),
      sourceRecordId: sourceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRecordId),
      expAmount: Value(expAmount),
      rewardCategory: Value(rewardCategory),
      rewardMonth: rewardMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(rewardMonth),
      createdAt: Value(createdAt),
    );
  }

  factory ExpLedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpLedgerEntry(
      id: serializer.fromJson<int>(json['id']),
      eventKey: serializer.fromJson<String>(json['eventKey']),
      sourceEventType: serializer.fromJson<String>(json['sourceEventType']),
      sourceRecordId: serializer.fromJson<int?>(json['sourceRecordId']),
      expAmount: serializer.fromJson<int>(json['expAmount']),
      rewardCategory: serializer.fromJson<String>(json['rewardCategory']),
      rewardMonth: serializer.fromJson<String?>(json['rewardMonth']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventKey': serializer.toJson<String>(eventKey),
      'sourceEventType': serializer.toJson<String>(sourceEventType),
      'sourceRecordId': serializer.toJson<int?>(sourceRecordId),
      'expAmount': serializer.toJson<int>(expAmount),
      'rewardCategory': serializer.toJson<String>(rewardCategory),
      'rewardMonth': serializer.toJson<String?>(rewardMonth),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpLedgerEntry copyWith({
    int? id,
    String? eventKey,
    String? sourceEventType,
    Value<int?> sourceRecordId = const Value.absent(),
    int? expAmount,
    String? rewardCategory,
    Value<String?> rewardMonth = const Value.absent(),
    DateTime? createdAt,
  }) => ExpLedgerEntry(
    id: id ?? this.id,
    eventKey: eventKey ?? this.eventKey,
    sourceEventType: sourceEventType ?? this.sourceEventType,
    sourceRecordId: sourceRecordId.present
        ? sourceRecordId.value
        : this.sourceRecordId,
    expAmount: expAmount ?? this.expAmount,
    rewardCategory: rewardCategory ?? this.rewardCategory,
    rewardMonth: rewardMonth.present ? rewardMonth.value : this.rewardMonth,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpLedgerEntry copyWithCompanion(ExpLedgerCompanion data) {
    return ExpLedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      eventKey: data.eventKey.present ? data.eventKey.value : this.eventKey,
      sourceEventType: data.sourceEventType.present
          ? data.sourceEventType.value
          : this.sourceEventType,
      sourceRecordId: data.sourceRecordId.present
          ? data.sourceRecordId.value
          : this.sourceRecordId,
      expAmount: data.expAmount.present ? data.expAmount.value : this.expAmount,
      rewardCategory: data.rewardCategory.present
          ? data.rewardCategory.value
          : this.rewardCategory,
      rewardMonth: data.rewardMonth.present
          ? data.rewardMonth.value
          : this.rewardMonth,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpLedgerEntry(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('sourceEventType: $sourceEventType, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('expAmount: $expAmount, ')
          ..write('rewardCategory: $rewardCategory, ')
          ..write('rewardMonth: $rewardMonth, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventKey,
    sourceEventType,
    sourceRecordId,
    expAmount,
    rewardCategory,
    rewardMonth,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpLedgerEntry &&
          other.id == this.id &&
          other.eventKey == this.eventKey &&
          other.sourceEventType == this.sourceEventType &&
          other.sourceRecordId == this.sourceRecordId &&
          other.expAmount == this.expAmount &&
          other.rewardCategory == this.rewardCategory &&
          other.rewardMonth == this.rewardMonth &&
          other.createdAt == this.createdAt);
}

class ExpLedgerCompanion extends UpdateCompanion<ExpLedgerEntry> {
  final Value<int> id;
  final Value<String> eventKey;
  final Value<String> sourceEventType;
  final Value<int?> sourceRecordId;
  final Value<int> expAmount;
  final Value<String> rewardCategory;
  final Value<String?> rewardMonth;
  final Value<DateTime> createdAt;
  const ExpLedgerCompanion({
    this.id = const Value.absent(),
    this.eventKey = const Value.absent(),
    this.sourceEventType = const Value.absent(),
    this.sourceRecordId = const Value.absent(),
    this.expAmount = const Value.absent(),
    this.rewardCategory = const Value.absent(),
    this.rewardMonth = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpLedgerCompanion.insert({
    this.id = const Value.absent(),
    required String eventKey,
    required String sourceEventType,
    this.sourceRecordId = const Value.absent(),
    required int expAmount,
    required String rewardCategory,
    this.rewardMonth = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : eventKey = Value(eventKey),
       sourceEventType = Value(sourceEventType),
       expAmount = Value(expAmount),
       rewardCategory = Value(rewardCategory);
  static Insertable<ExpLedgerEntry> custom({
    Expression<int>? id,
    Expression<String>? eventKey,
    Expression<String>? sourceEventType,
    Expression<int>? sourceRecordId,
    Expression<int>? expAmount,
    Expression<String>? rewardCategory,
    Expression<String>? rewardMonth,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventKey != null) 'event_key': eventKey,
      if (sourceEventType != null) 'source_event_type': sourceEventType,
      if (sourceRecordId != null) 'source_record_id': sourceRecordId,
      if (expAmount != null) 'exp_amount': expAmount,
      if (rewardCategory != null) 'reward_category': rewardCategory,
      if (rewardMonth != null) 'reward_month': rewardMonth,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpLedgerCompanion copyWith({
    Value<int>? id,
    Value<String>? eventKey,
    Value<String>? sourceEventType,
    Value<int?>? sourceRecordId,
    Value<int>? expAmount,
    Value<String>? rewardCategory,
    Value<String?>? rewardMonth,
    Value<DateTime>? createdAt,
  }) {
    return ExpLedgerCompanion(
      id: id ?? this.id,
      eventKey: eventKey ?? this.eventKey,
      sourceEventType: sourceEventType ?? this.sourceEventType,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      expAmount: expAmount ?? this.expAmount,
      rewardCategory: rewardCategory ?? this.rewardCategory,
      rewardMonth: rewardMonth ?? this.rewardMonth,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventKey.present) {
      map['event_key'] = Variable<String>(eventKey.value);
    }
    if (sourceEventType.present) {
      map['source_event_type'] = Variable<String>(sourceEventType.value);
    }
    if (sourceRecordId.present) {
      map['source_record_id'] = Variable<int>(sourceRecordId.value);
    }
    if (expAmount.present) {
      map['exp_amount'] = Variable<int>(expAmount.value);
    }
    if (rewardCategory.present) {
      map['reward_category'] = Variable<String>(rewardCategory.value);
    }
    if (rewardMonth.present) {
      map['reward_month'] = Variable<String>(rewardMonth.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpLedgerCompanion(')
          ..write('id: $id, ')
          ..write('eventKey: $eventKey, ')
          ..write('sourceEventType: $sourceEventType, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('expAmount: $expAmount, ')
          ..write('rewardCategory: $rewardCategory, ')
          ..write('rewardMonth: $rewardMonth, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MonthlyIncomeExpBucketsTable extends MonthlyIncomeExpBuckets
    with TableInfo<$MonthlyIncomeExpBucketsTable, MonthlyIncomeExpBucketEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyIncomeExpBucketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rewardMonthMeta = const VerificationMeta(
    'rewardMonth',
  );
  @override
  late final GeneratedColumn<String> rewardMonth = GeneratedColumn<String>(
    'reward_month',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 7,
      maxTextLength: 7,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eligibleIncomeTotalMeta =
      const VerificationMeta('eligibleIncomeTotal');
  @override
  late final GeneratedColumn<int> eligibleIncomeTotal = GeneratedColumn<int>(
    'eligible_income_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _grantedExpMeta = const VerificationMeta(
    'grantedExp',
  );
  @override
  late final GeneratedColumn<int> grantedExp = GeneratedColumn<int>(
    'granted_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _adjustmentSeqMeta = const VerificationMeta(
    'adjustmentSeq',
  );
  @override
  late final GeneratedColumn<int> adjustmentSeq = GeneratedColumn<int>(
    'adjustment_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rewardMonth,
    eligibleIncomeTotal,
    grantedExp,
    adjustmentSeq,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_income_exp_buckets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyIncomeExpBucketEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reward_month')) {
      context.handle(
        _rewardMonthMeta,
        rewardMonth.isAcceptableOrUnknown(
          data['reward_month']!,
          _rewardMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rewardMonthMeta);
    }
    if (data.containsKey('eligible_income_total')) {
      context.handle(
        _eligibleIncomeTotalMeta,
        eligibleIncomeTotal.isAcceptableOrUnknown(
          data['eligible_income_total']!,
          _eligibleIncomeTotalMeta,
        ),
      );
    }
    if (data.containsKey('granted_exp')) {
      context.handle(
        _grantedExpMeta,
        grantedExp.isAcceptableOrUnknown(data['granted_exp']!, _grantedExpMeta),
      );
    }
    if (data.containsKey('adjustment_seq')) {
      context.handle(
        _adjustmentSeqMeta,
        adjustmentSeq.isAcceptableOrUnknown(
          data['adjustment_seq']!,
          _adjustmentSeqMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rewardMonth};
  @override
  MonthlyIncomeExpBucketEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyIncomeExpBucketEntry(
      rewardMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_month'],
      )!,
      eligibleIncomeTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eligible_income_total'],
      )!,
      grantedExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}granted_exp'],
      )!,
      adjustmentSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adjustment_seq'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MonthlyIncomeExpBucketsTable createAlias(String alias) {
    return $MonthlyIncomeExpBucketsTable(attachedDatabase, alias);
  }
}

class MonthlyIncomeExpBucketEntry extends DataClass
    implements Insertable<MonthlyIncomeExpBucketEntry> {
  /// Local calendar month key formatted as `YYYY-MM`.
  final String rewardMonth;

  /// Cumulative eligible ordinary income in IDR for [rewardMonth].
  final int eligibleIncomeTotal;

  /// Net monthly income EXP granted so far for [rewardMonth].
  final int grantedExp;

  /// Monotonic per-month ledger sequence counter for deterministic event keys.
  final int adjustmentSeq;
  final DateTime updatedAt;
  const MonthlyIncomeExpBucketEntry({
    required this.rewardMonth,
    required this.eligibleIncomeTotal,
    required this.grantedExp,
    required this.adjustmentSeq,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['reward_month'] = Variable<String>(rewardMonth);
    map['eligible_income_total'] = Variable<int>(eligibleIncomeTotal);
    map['granted_exp'] = Variable<int>(grantedExp);
    map['adjustment_seq'] = Variable<int>(adjustmentSeq);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MonthlyIncomeExpBucketsCompanion toCompanion(bool nullToAbsent) {
    return MonthlyIncomeExpBucketsCompanion(
      rewardMonth: Value(rewardMonth),
      eligibleIncomeTotal: Value(eligibleIncomeTotal),
      grantedExp: Value(grantedExp),
      adjustmentSeq: Value(adjustmentSeq),
      updatedAt: Value(updatedAt),
    );
  }

  factory MonthlyIncomeExpBucketEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyIncomeExpBucketEntry(
      rewardMonth: serializer.fromJson<String>(json['rewardMonth']),
      eligibleIncomeTotal: serializer.fromJson<int>(
        json['eligibleIncomeTotal'],
      ),
      grantedExp: serializer.fromJson<int>(json['grantedExp']),
      adjustmentSeq: serializer.fromJson<int>(json['adjustmentSeq']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rewardMonth': serializer.toJson<String>(rewardMonth),
      'eligibleIncomeTotal': serializer.toJson<int>(eligibleIncomeTotal),
      'grantedExp': serializer.toJson<int>(grantedExp),
      'adjustmentSeq': serializer.toJson<int>(adjustmentSeq),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MonthlyIncomeExpBucketEntry copyWith({
    String? rewardMonth,
    int? eligibleIncomeTotal,
    int? grantedExp,
    int? adjustmentSeq,
    DateTime? updatedAt,
  }) => MonthlyIncomeExpBucketEntry(
    rewardMonth: rewardMonth ?? this.rewardMonth,
    eligibleIncomeTotal: eligibleIncomeTotal ?? this.eligibleIncomeTotal,
    grantedExp: grantedExp ?? this.grantedExp,
    adjustmentSeq: adjustmentSeq ?? this.adjustmentSeq,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MonthlyIncomeExpBucketEntry copyWithCompanion(
    MonthlyIncomeExpBucketsCompanion data,
  ) {
    return MonthlyIncomeExpBucketEntry(
      rewardMonth: data.rewardMonth.present
          ? data.rewardMonth.value
          : this.rewardMonth,
      eligibleIncomeTotal: data.eligibleIncomeTotal.present
          ? data.eligibleIncomeTotal.value
          : this.eligibleIncomeTotal,
      grantedExp: data.grantedExp.present
          ? data.grantedExp.value
          : this.grantedExp,
      adjustmentSeq: data.adjustmentSeq.present
          ? data.adjustmentSeq.value
          : this.adjustmentSeq,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyIncomeExpBucketEntry(')
          ..write('rewardMonth: $rewardMonth, ')
          ..write('eligibleIncomeTotal: $eligibleIncomeTotal, ')
          ..write('grantedExp: $grantedExp, ')
          ..write('adjustmentSeq: $adjustmentSeq, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    rewardMonth,
    eligibleIncomeTotal,
    grantedExp,
    adjustmentSeq,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyIncomeExpBucketEntry &&
          other.rewardMonth == this.rewardMonth &&
          other.eligibleIncomeTotal == this.eligibleIncomeTotal &&
          other.grantedExp == this.grantedExp &&
          other.adjustmentSeq == this.adjustmentSeq &&
          other.updatedAt == this.updatedAt);
}

class MonthlyIncomeExpBucketsCompanion
    extends UpdateCompanion<MonthlyIncomeExpBucketEntry> {
  final Value<String> rewardMonth;
  final Value<int> eligibleIncomeTotal;
  final Value<int> grantedExp;
  final Value<int> adjustmentSeq;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MonthlyIncomeExpBucketsCompanion({
    this.rewardMonth = const Value.absent(),
    this.eligibleIncomeTotal = const Value.absent(),
    this.grantedExp = const Value.absent(),
    this.adjustmentSeq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyIncomeExpBucketsCompanion.insert({
    required String rewardMonth,
    this.eligibleIncomeTotal = const Value.absent(),
    this.grantedExp = const Value.absent(),
    this.adjustmentSeq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : rewardMonth = Value(rewardMonth);
  static Insertable<MonthlyIncomeExpBucketEntry> custom({
    Expression<String>? rewardMonth,
    Expression<int>? eligibleIncomeTotal,
    Expression<int>? grantedExp,
    Expression<int>? adjustmentSeq,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rewardMonth != null) 'reward_month': rewardMonth,
      if (eligibleIncomeTotal != null)
        'eligible_income_total': eligibleIncomeTotal,
      if (grantedExp != null) 'granted_exp': grantedExp,
      if (adjustmentSeq != null) 'adjustment_seq': adjustmentSeq,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyIncomeExpBucketsCompanion copyWith({
    Value<String>? rewardMonth,
    Value<int>? eligibleIncomeTotal,
    Value<int>? grantedExp,
    Value<int>? adjustmentSeq,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MonthlyIncomeExpBucketsCompanion(
      rewardMonth: rewardMonth ?? this.rewardMonth,
      eligibleIncomeTotal: eligibleIncomeTotal ?? this.eligibleIncomeTotal,
      grantedExp: grantedExp ?? this.grantedExp,
      adjustmentSeq: adjustmentSeq ?? this.adjustmentSeq,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rewardMonth.present) {
      map['reward_month'] = Variable<String>(rewardMonth.value);
    }
    if (eligibleIncomeTotal.present) {
      map['eligible_income_total'] = Variable<int>(eligibleIncomeTotal.value);
    }
    if (grantedExp.present) {
      map['granted_exp'] = Variable<int>(grantedExp.value);
    }
    if (adjustmentSeq.present) {
      map['adjustment_seq'] = Variable<int>(adjustmentSeq.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyIncomeExpBucketsCompanion(')
          ..write('rewardMonth: $rewardMonth, ')
          ..write('eligibleIncomeTotal: $eligibleIncomeTotal, ')
          ..write('grantedExp: $grantedExp, ')
          ..write('adjustmentSeq: $adjustmentSeq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtBadgeUnlocksTable extends DemonCourtBadgeUnlocks
    with TableInfo<$DemonCourtBadgeUnlocksTable, DemonCourtBadgeUnlockEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtBadgeUnlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rankLevelMeta = const VerificationMeta(
    'rankLevel',
  );
  @override
  late final GeneratedColumn<int> rankLevel = GeneratedColumn<int>(
    'rank_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankSlugMeta = const VerificationMeta(
    'rankSlug',
  );
  @override
  late final GeneratedColumn<String> rankSlug = GeneratedColumn<String>(
    'rank_slug',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtExpMeta = const VerificationMeta(
    'unlockedAtExp',
  );
  @override
  late final GeneratedColumn<int> unlockedAtExp = GeneratedColumn<int>(
    'unlocked_at_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _popupShownAtMeta = const VerificationMeta(
    'popupShownAt',
  );
  @override
  late final GeneratedColumn<DateTime> popupShownAt = GeneratedColumn<DateTime>(
    'popup_shown_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rankLevel,
    rankSlug,
    unlockedAt,
    unlockedAtExp,
    popupShownAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_badge_unlocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtBadgeUnlockEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rank_level')) {
      context.handle(
        _rankLevelMeta,
        rankLevel.isAcceptableOrUnknown(data['rank_level']!, _rankLevelMeta),
      );
    }
    if (data.containsKey('rank_slug')) {
      context.handle(
        _rankSlugMeta,
        rankSlug.isAcceptableOrUnknown(data['rank_slug']!, _rankSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_rankSlugMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('unlocked_at_exp')) {
      context.handle(
        _unlockedAtExpMeta,
        unlockedAtExp.isAcceptableOrUnknown(
          data['unlocked_at_exp']!,
          _unlockedAtExpMeta,
        ),
      );
    }
    if (data.containsKey('popup_shown_at')) {
      context.handle(
        _popupShownAtMeta,
        popupShownAt.isAcceptableOrUnknown(
          data['popup_shown_at']!,
          _popupShownAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rankLevel};
  @override
  DemonCourtBadgeUnlockEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtBadgeUnlockEntry(
      rankLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_level'],
      )!,
      rankSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rank_slug'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
      unlockedAtExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at_exp'],
      )!,
      popupShownAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}popup_shown_at'],
      ),
    );
  }

  @override
  $DemonCourtBadgeUnlocksTable createAlias(String alias) {
    return $DemonCourtBadgeUnlocksTable(attachedDatabase, alias);
  }
}

class DemonCourtBadgeUnlockEntry extends DataClass
    implements Insertable<DemonCourtBadgeUnlockEntry> {
  /// Demon Court rank level (1..10).
  final int rankLevel;

  /// Stable rank slug (e.g. `imp`, `fiend`, `abyssal_monarch`).
  final String rankSlug;

  /// Timestamp when the rank was first unlocked.
  final DateTime unlockedAt;

  /// Lifetime EXP at the moment the rank was unlocked.
  final int unlockedAtExp;

  /// Non-null once the Level-Up popup has been presented (or suppressed for
  /// the initial rank). Null indicates a pending Level-Up celebration.
  final DateTime? popupShownAt;
  const DemonCourtBadgeUnlockEntry({
    required this.rankLevel,
    required this.rankSlug,
    required this.unlockedAt,
    required this.unlockedAtExp,
    this.popupShownAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rank_level'] = Variable<int>(rankLevel);
    map['rank_slug'] = Variable<String>(rankSlug);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    map['unlocked_at_exp'] = Variable<int>(unlockedAtExp);
    if (!nullToAbsent || popupShownAt != null) {
      map['popup_shown_at'] = Variable<DateTime>(popupShownAt);
    }
    return map;
  }

  DemonCourtBadgeUnlocksCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtBadgeUnlocksCompanion(
      rankLevel: Value(rankLevel),
      rankSlug: Value(rankSlug),
      unlockedAt: Value(unlockedAt),
      unlockedAtExp: Value(unlockedAtExp),
      popupShownAt: popupShownAt == null && nullToAbsent
          ? const Value.absent()
          : Value(popupShownAt),
    );
  }

  factory DemonCourtBadgeUnlockEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtBadgeUnlockEntry(
      rankLevel: serializer.fromJson<int>(json['rankLevel']),
      rankSlug: serializer.fromJson<String>(json['rankSlug']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      unlockedAtExp: serializer.fromJson<int>(json['unlockedAtExp']),
      popupShownAt: serializer.fromJson<DateTime?>(json['popupShownAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rankLevel': serializer.toJson<int>(rankLevel),
      'rankSlug': serializer.toJson<String>(rankSlug),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'unlockedAtExp': serializer.toJson<int>(unlockedAtExp),
      'popupShownAt': serializer.toJson<DateTime?>(popupShownAt),
    };
  }

  DemonCourtBadgeUnlockEntry copyWith({
    int? rankLevel,
    String? rankSlug,
    DateTime? unlockedAt,
    int? unlockedAtExp,
    Value<DateTime?> popupShownAt = const Value.absent(),
  }) => DemonCourtBadgeUnlockEntry(
    rankLevel: rankLevel ?? this.rankLevel,
    rankSlug: rankSlug ?? this.rankSlug,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    unlockedAtExp: unlockedAtExp ?? this.unlockedAtExp,
    popupShownAt: popupShownAt.present ? popupShownAt.value : this.popupShownAt,
  );
  DemonCourtBadgeUnlockEntry copyWithCompanion(
    DemonCourtBadgeUnlocksCompanion data,
  ) {
    return DemonCourtBadgeUnlockEntry(
      rankLevel: data.rankLevel.present ? data.rankLevel.value : this.rankLevel,
      rankSlug: data.rankSlug.present ? data.rankSlug.value : this.rankSlug,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      unlockedAtExp: data.unlockedAtExp.present
          ? data.unlockedAtExp.value
          : this.unlockedAtExp,
      popupShownAt: data.popupShownAt.present
          ? data.popupShownAt.value
          : this.popupShownAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtBadgeUnlockEntry(')
          ..write('rankLevel: $rankLevel, ')
          ..write('rankSlug: $rankSlug, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('unlockedAtExp: $unlockedAtExp, ')
          ..write('popupShownAt: $popupShownAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rankLevel, rankSlug, unlockedAt, unlockedAtExp, popupShownAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtBadgeUnlockEntry &&
          other.rankLevel == this.rankLevel &&
          other.rankSlug == this.rankSlug &&
          other.unlockedAt == this.unlockedAt &&
          other.unlockedAtExp == this.unlockedAtExp &&
          other.popupShownAt == this.popupShownAt);
}

class DemonCourtBadgeUnlocksCompanion
    extends UpdateCompanion<DemonCourtBadgeUnlockEntry> {
  final Value<int> rankLevel;
  final Value<String> rankSlug;
  final Value<DateTime> unlockedAt;
  final Value<int> unlockedAtExp;
  final Value<DateTime?> popupShownAt;
  const DemonCourtBadgeUnlocksCompanion({
    this.rankLevel = const Value.absent(),
    this.rankSlug = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.unlockedAtExp = const Value.absent(),
    this.popupShownAt = const Value.absent(),
  });
  DemonCourtBadgeUnlocksCompanion.insert({
    this.rankLevel = const Value.absent(),
    required String rankSlug,
    required DateTime unlockedAt,
    this.unlockedAtExp = const Value.absent(),
    this.popupShownAt = const Value.absent(),
  }) : rankSlug = Value(rankSlug),
       unlockedAt = Value(unlockedAt);
  static Insertable<DemonCourtBadgeUnlockEntry> custom({
    Expression<int>? rankLevel,
    Expression<String>? rankSlug,
    Expression<DateTime>? unlockedAt,
    Expression<int>? unlockedAtExp,
    Expression<DateTime>? popupShownAt,
  }) {
    return RawValuesInsertable({
      if (rankLevel != null) 'rank_level': rankLevel,
      if (rankSlug != null) 'rank_slug': rankSlug,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (unlockedAtExp != null) 'unlocked_at_exp': unlockedAtExp,
      if (popupShownAt != null) 'popup_shown_at': popupShownAt,
    });
  }

  DemonCourtBadgeUnlocksCompanion copyWith({
    Value<int>? rankLevel,
    Value<String>? rankSlug,
    Value<DateTime>? unlockedAt,
    Value<int>? unlockedAtExp,
    Value<DateTime?>? popupShownAt,
  }) {
    return DemonCourtBadgeUnlocksCompanion(
      rankLevel: rankLevel ?? this.rankLevel,
      rankSlug: rankSlug ?? this.rankSlug,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      unlockedAtExp: unlockedAtExp ?? this.unlockedAtExp,
      popupShownAt: popupShownAt ?? this.popupShownAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rankLevel.present) {
      map['rank_level'] = Variable<int>(rankLevel.value);
    }
    if (rankSlug.present) {
      map['rank_slug'] = Variable<String>(rankSlug.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (unlockedAtExp.present) {
      map['unlocked_at_exp'] = Variable<int>(unlockedAtExp.value);
    }
    if (popupShownAt.present) {
      map['popup_shown_at'] = Variable<DateTime>(popupShownAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtBadgeUnlocksCompanion(')
          ..write('rankLevel: $rankLevel, ')
          ..write('rankSlug: $rankSlug, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('unlockedAtExp: $unlockedAtExp, ')
          ..write('popupShownAt: $popupShownAt')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtBackfillRunsTable extends DemonCourtBackfillRuns
    with TableInfo<$DemonCourtBackfillRunsTable, DemonCourtBackfillRunEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtBackfillRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _backfillVersionMeta = const VerificationMeta(
    'backfillVersion',
  );
  @override
  late final GeneratedColumn<String> backfillVersion = GeneratedColumn<String>(
    'backfill_version',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _historicalExpEarnedMeta =
      const VerificationMeta('historicalExpEarned');
  @override
  late final GeneratedColumn<int> historicalExpEarned = GeneratedColumn<int>(
    'historical_exp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fixedExpEarnedMeta = const VerificationMeta(
    'fixedExpEarned',
  );
  @override
  late final GeneratedColumn<int> fixedExpEarned = GeneratedColumn<int>(
    'fixed_exp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _incomeExpEarnedMeta = const VerificationMeta(
    'incomeExpEarned',
  );
  @override
  late final GeneratedColumn<int> incomeExpEarned = GeneratedColumn<int>(
    'income_exp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _previousLifetimeExpMeta =
      const VerificationMeta('previousLifetimeExp');
  @override
  late final GeneratedColumn<int> previousLifetimeExp = GeneratedColumn<int>(
    'previous_lifetime_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _finalLifetimeExpMeta = const VerificationMeta(
    'finalLifetimeExp',
  );
  @override
  late final GeneratedColumn<int> finalLifetimeExp = GeneratedColumn<int>(
    'final_lifetime_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _previousRankLevelMeta = const VerificationMeta(
    'previousRankLevel',
  );
  @override
  late final GeneratedColumn<int> previousRankLevel = GeneratedColumn<int>(
    'previous_rank_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _newRankLevelMeta = const VerificationMeta(
    'newRankLevel',
  );
  @override
  late final GeneratedColumn<int> newRankLevel = GeneratedColumn<int>(
    'new_rank_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _newlyUnlockedLevelsCsvMeta =
      const VerificationMeta('newlyUnlockedLevelsCsv');
  @override
  late final GeneratedColumn<String> newlyUnlockedLevelsCsv =
      GeneratedColumn<String>(
        'newly_unlocked_levels_csv',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _processedEligibleCountMeta =
      const VerificationMeta('processedEligibleCount');
  @override
  late final GeneratedColumn<int> processedEligibleCount = GeneratedColumn<int>(
    'processed_eligible_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acknowledgedAtMeta = const VerificationMeta(
    'acknowledgedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acknowledgedAt =
      GeneratedColumn<DateTime>(
        'acknowledged_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    backfillVersion,
    status,
    historicalExpEarned,
    fixedExpEarned,
    incomeExpEarned,
    previousLifetimeExp,
    finalLifetimeExp,
    previousRankLevel,
    newRankLevel,
    newlyUnlockedLevelsCsv,
    processedEligibleCount,
    completedAt,
    acknowledgedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_backfill_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtBackfillRunEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('backfill_version')) {
      context.handle(
        _backfillVersionMeta,
        backfillVersion.isAcceptableOrUnknown(
          data['backfill_version']!,
          _backfillVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_backfillVersionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('historical_exp_earned')) {
      context.handle(
        _historicalExpEarnedMeta,
        historicalExpEarned.isAcceptableOrUnknown(
          data['historical_exp_earned']!,
          _historicalExpEarnedMeta,
        ),
      );
    }
    if (data.containsKey('fixed_exp_earned')) {
      context.handle(
        _fixedExpEarnedMeta,
        fixedExpEarned.isAcceptableOrUnknown(
          data['fixed_exp_earned']!,
          _fixedExpEarnedMeta,
        ),
      );
    }
    if (data.containsKey('income_exp_earned')) {
      context.handle(
        _incomeExpEarnedMeta,
        incomeExpEarned.isAcceptableOrUnknown(
          data['income_exp_earned']!,
          _incomeExpEarnedMeta,
        ),
      );
    }
    if (data.containsKey('previous_lifetime_exp')) {
      context.handle(
        _previousLifetimeExpMeta,
        previousLifetimeExp.isAcceptableOrUnknown(
          data['previous_lifetime_exp']!,
          _previousLifetimeExpMeta,
        ),
      );
    }
    if (data.containsKey('final_lifetime_exp')) {
      context.handle(
        _finalLifetimeExpMeta,
        finalLifetimeExp.isAcceptableOrUnknown(
          data['final_lifetime_exp']!,
          _finalLifetimeExpMeta,
        ),
      );
    }
    if (data.containsKey('previous_rank_level')) {
      context.handle(
        _previousRankLevelMeta,
        previousRankLevel.isAcceptableOrUnknown(
          data['previous_rank_level']!,
          _previousRankLevelMeta,
        ),
      );
    }
    if (data.containsKey('new_rank_level')) {
      context.handle(
        _newRankLevelMeta,
        newRankLevel.isAcceptableOrUnknown(
          data['new_rank_level']!,
          _newRankLevelMeta,
        ),
      );
    }
    if (data.containsKey('newly_unlocked_levels_csv')) {
      context.handle(
        _newlyUnlockedLevelsCsvMeta,
        newlyUnlockedLevelsCsv.isAcceptableOrUnknown(
          data['newly_unlocked_levels_csv']!,
          _newlyUnlockedLevelsCsvMeta,
        ),
      );
    }
    if (data.containsKey('processed_eligible_count')) {
      context.handle(
        _processedEligibleCountMeta,
        processedEligibleCount.isAcceptableOrUnknown(
          data['processed_eligible_count']!,
          _processedEligibleCountMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('acknowledged_at')) {
      context.handle(
        _acknowledgedAtMeta,
        acknowledgedAt.isAcceptableOrUnknown(
          data['acknowledged_at']!,
          _acknowledgedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {backfillVersion};
  @override
  DemonCourtBackfillRunEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtBackfillRunEntry(
      backfillVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backfill_version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      historicalExpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}historical_exp_earned'],
      )!,
      fixedExpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_exp_earned'],
      )!,
      incomeExpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}income_exp_earned'],
      )!,
      previousLifetimeExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_lifetime_exp'],
      )!,
      finalLifetimeExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}final_lifetime_exp'],
      )!,
      previousRankLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_rank_level'],
      )!,
      newRankLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_rank_level'],
      )!,
      newlyUnlockedLevelsCsv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}newly_unlocked_levels_csv'],
      )!,
      processedEligibleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}processed_eligible_count'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      acknowledgedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acknowledged_at'],
      ),
    );
  }

  @override
  $DemonCourtBackfillRunsTable createAlias(String alias) {
    return $DemonCourtBackfillRunsTable(attachedDatabase, alias);
  }
}

class DemonCourtBackfillRunEntry extends DataClass
    implements Insertable<DemonCourtBackfillRunEntry> {
  final String backfillVersion;

  /// Execution status (`completed`). Only persisted after full atomic commit.
  final String status;

  /// Net historical EXP added by this backfill run.
  final int historicalExpEarned;

  /// Historical fixed (+10) EXP added by this backfill run.
  final int fixedExpEarned;

  /// Historical progressive monthly income EXP added by this backfill run.
  final int incomeExpEarned;

  /// Lifetime EXP before backfill started.
  final int previousLifetimeExp;

  /// Final reconciled lifetime EXP after backfill completed.
  final int finalLifetimeExp;

  /// Demon Court rank level before backfill (1..10).
  final int previousRankLevel;

  /// Demon Court rank level after backfill (1..10).
  final int newRankLevel;

  /// Comma-separated newly unlocked rank levels (e.g. `2,3,4`), empty if none.
  final String newlyUnlockedLevelsCsv;

  /// Number of eligible records processed during backfill.
  final int processedEligibleCount;
  final DateTime completedAt;

  /// Non-null once the consolidated historical catch-up presentation has been
  /// acknowledged (or suppressed when [historicalExpEarned] == 0).
  final DateTime? acknowledgedAt;
  const DemonCourtBackfillRunEntry({
    required this.backfillVersion,
    required this.status,
    required this.historicalExpEarned,
    required this.fixedExpEarned,
    required this.incomeExpEarned,
    required this.previousLifetimeExp,
    required this.finalLifetimeExp,
    required this.previousRankLevel,
    required this.newRankLevel,
    required this.newlyUnlockedLevelsCsv,
    required this.processedEligibleCount,
    required this.completedAt,
    this.acknowledgedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['backfill_version'] = Variable<String>(backfillVersion);
    map['status'] = Variable<String>(status);
    map['historical_exp_earned'] = Variable<int>(historicalExpEarned);
    map['fixed_exp_earned'] = Variable<int>(fixedExpEarned);
    map['income_exp_earned'] = Variable<int>(incomeExpEarned);
    map['previous_lifetime_exp'] = Variable<int>(previousLifetimeExp);
    map['final_lifetime_exp'] = Variable<int>(finalLifetimeExp);
    map['previous_rank_level'] = Variable<int>(previousRankLevel);
    map['new_rank_level'] = Variable<int>(newRankLevel);
    map['newly_unlocked_levels_csv'] = Variable<String>(newlyUnlockedLevelsCsv);
    map['processed_eligible_count'] = Variable<int>(processedEligibleCount);
    map['completed_at'] = Variable<DateTime>(completedAt);
    if (!nullToAbsent || acknowledgedAt != null) {
      map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt);
    }
    return map;
  }

  DemonCourtBackfillRunsCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtBackfillRunsCompanion(
      backfillVersion: Value(backfillVersion),
      status: Value(status),
      historicalExpEarned: Value(historicalExpEarned),
      fixedExpEarned: Value(fixedExpEarned),
      incomeExpEarned: Value(incomeExpEarned),
      previousLifetimeExp: Value(previousLifetimeExp),
      finalLifetimeExp: Value(finalLifetimeExp),
      previousRankLevel: Value(previousRankLevel),
      newRankLevel: Value(newRankLevel),
      newlyUnlockedLevelsCsv: Value(newlyUnlockedLevelsCsv),
      processedEligibleCount: Value(processedEligibleCount),
      completedAt: Value(completedAt),
      acknowledgedAt: acknowledgedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedAt),
    );
  }

  factory DemonCourtBackfillRunEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtBackfillRunEntry(
      backfillVersion: serializer.fromJson<String>(json['backfillVersion']),
      status: serializer.fromJson<String>(json['status']),
      historicalExpEarned: serializer.fromJson<int>(
        json['historicalExpEarned'],
      ),
      fixedExpEarned: serializer.fromJson<int>(json['fixedExpEarned']),
      incomeExpEarned: serializer.fromJson<int>(json['incomeExpEarned']),
      previousLifetimeExp: serializer.fromJson<int>(
        json['previousLifetimeExp'],
      ),
      finalLifetimeExp: serializer.fromJson<int>(json['finalLifetimeExp']),
      previousRankLevel: serializer.fromJson<int>(json['previousRankLevel']),
      newRankLevel: serializer.fromJson<int>(json['newRankLevel']),
      newlyUnlockedLevelsCsv: serializer.fromJson<String>(
        json['newlyUnlockedLevelsCsv'],
      ),
      processedEligibleCount: serializer.fromJson<int>(
        json['processedEligibleCount'],
      ),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      acknowledgedAt: serializer.fromJson<DateTime?>(json['acknowledgedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'backfillVersion': serializer.toJson<String>(backfillVersion),
      'status': serializer.toJson<String>(status),
      'historicalExpEarned': serializer.toJson<int>(historicalExpEarned),
      'fixedExpEarned': serializer.toJson<int>(fixedExpEarned),
      'incomeExpEarned': serializer.toJson<int>(incomeExpEarned),
      'previousLifetimeExp': serializer.toJson<int>(previousLifetimeExp),
      'finalLifetimeExp': serializer.toJson<int>(finalLifetimeExp),
      'previousRankLevel': serializer.toJson<int>(previousRankLevel),
      'newRankLevel': serializer.toJson<int>(newRankLevel),
      'newlyUnlockedLevelsCsv': serializer.toJson<String>(
        newlyUnlockedLevelsCsv,
      ),
      'processedEligibleCount': serializer.toJson<int>(processedEligibleCount),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'acknowledgedAt': serializer.toJson<DateTime?>(acknowledgedAt),
    };
  }

  DemonCourtBackfillRunEntry copyWith({
    String? backfillVersion,
    String? status,
    int? historicalExpEarned,
    int? fixedExpEarned,
    int? incomeExpEarned,
    int? previousLifetimeExp,
    int? finalLifetimeExp,
    int? previousRankLevel,
    int? newRankLevel,
    String? newlyUnlockedLevelsCsv,
    int? processedEligibleCount,
    DateTime? completedAt,
    Value<DateTime?> acknowledgedAt = const Value.absent(),
  }) => DemonCourtBackfillRunEntry(
    backfillVersion: backfillVersion ?? this.backfillVersion,
    status: status ?? this.status,
    historicalExpEarned: historicalExpEarned ?? this.historicalExpEarned,
    fixedExpEarned: fixedExpEarned ?? this.fixedExpEarned,
    incomeExpEarned: incomeExpEarned ?? this.incomeExpEarned,
    previousLifetimeExp: previousLifetimeExp ?? this.previousLifetimeExp,
    finalLifetimeExp: finalLifetimeExp ?? this.finalLifetimeExp,
    previousRankLevel: previousRankLevel ?? this.previousRankLevel,
    newRankLevel: newRankLevel ?? this.newRankLevel,
    newlyUnlockedLevelsCsv:
        newlyUnlockedLevelsCsv ?? this.newlyUnlockedLevelsCsv,
    processedEligibleCount:
        processedEligibleCount ?? this.processedEligibleCount,
    completedAt: completedAt ?? this.completedAt,
    acknowledgedAt: acknowledgedAt.present
        ? acknowledgedAt.value
        : this.acknowledgedAt,
  );
  DemonCourtBackfillRunEntry copyWithCompanion(
    DemonCourtBackfillRunsCompanion data,
  ) {
    return DemonCourtBackfillRunEntry(
      backfillVersion: data.backfillVersion.present
          ? data.backfillVersion.value
          : this.backfillVersion,
      status: data.status.present ? data.status.value : this.status,
      historicalExpEarned: data.historicalExpEarned.present
          ? data.historicalExpEarned.value
          : this.historicalExpEarned,
      fixedExpEarned: data.fixedExpEarned.present
          ? data.fixedExpEarned.value
          : this.fixedExpEarned,
      incomeExpEarned: data.incomeExpEarned.present
          ? data.incomeExpEarned.value
          : this.incomeExpEarned,
      previousLifetimeExp: data.previousLifetimeExp.present
          ? data.previousLifetimeExp.value
          : this.previousLifetimeExp,
      finalLifetimeExp: data.finalLifetimeExp.present
          ? data.finalLifetimeExp.value
          : this.finalLifetimeExp,
      previousRankLevel: data.previousRankLevel.present
          ? data.previousRankLevel.value
          : this.previousRankLevel,
      newRankLevel: data.newRankLevel.present
          ? data.newRankLevel.value
          : this.newRankLevel,
      newlyUnlockedLevelsCsv: data.newlyUnlockedLevelsCsv.present
          ? data.newlyUnlockedLevelsCsv.value
          : this.newlyUnlockedLevelsCsv,
      processedEligibleCount: data.processedEligibleCount.present
          ? data.processedEligibleCount.value
          : this.processedEligibleCount,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      acknowledgedAt: data.acknowledgedAt.present
          ? data.acknowledgedAt.value
          : this.acknowledgedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtBackfillRunEntry(')
          ..write('backfillVersion: $backfillVersion, ')
          ..write('status: $status, ')
          ..write('historicalExpEarned: $historicalExpEarned, ')
          ..write('fixedExpEarned: $fixedExpEarned, ')
          ..write('incomeExpEarned: $incomeExpEarned, ')
          ..write('previousLifetimeExp: $previousLifetimeExp, ')
          ..write('finalLifetimeExp: $finalLifetimeExp, ')
          ..write('previousRankLevel: $previousRankLevel, ')
          ..write('newRankLevel: $newRankLevel, ')
          ..write('newlyUnlockedLevelsCsv: $newlyUnlockedLevelsCsv, ')
          ..write('processedEligibleCount: $processedEligibleCount, ')
          ..write('completedAt: $completedAt, ')
          ..write('acknowledgedAt: $acknowledgedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    backfillVersion,
    status,
    historicalExpEarned,
    fixedExpEarned,
    incomeExpEarned,
    previousLifetimeExp,
    finalLifetimeExp,
    previousRankLevel,
    newRankLevel,
    newlyUnlockedLevelsCsv,
    processedEligibleCount,
    completedAt,
    acknowledgedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtBackfillRunEntry &&
          other.backfillVersion == this.backfillVersion &&
          other.status == this.status &&
          other.historicalExpEarned == this.historicalExpEarned &&
          other.fixedExpEarned == this.fixedExpEarned &&
          other.incomeExpEarned == this.incomeExpEarned &&
          other.previousLifetimeExp == this.previousLifetimeExp &&
          other.finalLifetimeExp == this.finalLifetimeExp &&
          other.previousRankLevel == this.previousRankLevel &&
          other.newRankLevel == this.newRankLevel &&
          other.newlyUnlockedLevelsCsv == this.newlyUnlockedLevelsCsv &&
          other.processedEligibleCount == this.processedEligibleCount &&
          other.completedAt == this.completedAt &&
          other.acknowledgedAt == this.acknowledgedAt);
}

class DemonCourtBackfillRunsCompanion
    extends UpdateCompanion<DemonCourtBackfillRunEntry> {
  final Value<String> backfillVersion;
  final Value<String> status;
  final Value<int> historicalExpEarned;
  final Value<int> fixedExpEarned;
  final Value<int> incomeExpEarned;
  final Value<int> previousLifetimeExp;
  final Value<int> finalLifetimeExp;
  final Value<int> previousRankLevel;
  final Value<int> newRankLevel;
  final Value<String> newlyUnlockedLevelsCsv;
  final Value<int> processedEligibleCount;
  final Value<DateTime> completedAt;
  final Value<DateTime?> acknowledgedAt;
  final Value<int> rowid;
  const DemonCourtBackfillRunsCompanion({
    this.backfillVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.historicalExpEarned = const Value.absent(),
    this.fixedExpEarned = const Value.absent(),
    this.incomeExpEarned = const Value.absent(),
    this.previousLifetimeExp = const Value.absent(),
    this.finalLifetimeExp = const Value.absent(),
    this.previousRankLevel = const Value.absent(),
    this.newRankLevel = const Value.absent(),
    this.newlyUnlockedLevelsCsv = const Value.absent(),
    this.processedEligibleCount = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.acknowledgedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemonCourtBackfillRunsCompanion.insert({
    required String backfillVersion,
    required String status,
    this.historicalExpEarned = const Value.absent(),
    this.fixedExpEarned = const Value.absent(),
    this.incomeExpEarned = const Value.absent(),
    this.previousLifetimeExp = const Value.absent(),
    this.finalLifetimeExp = const Value.absent(),
    this.previousRankLevel = const Value.absent(),
    this.newRankLevel = const Value.absent(),
    this.newlyUnlockedLevelsCsv = const Value.absent(),
    this.processedEligibleCount = const Value.absent(),
    required DateTime completedAt,
    this.acknowledgedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : backfillVersion = Value(backfillVersion),
       status = Value(status),
       completedAt = Value(completedAt);
  static Insertable<DemonCourtBackfillRunEntry> custom({
    Expression<String>? backfillVersion,
    Expression<String>? status,
    Expression<int>? historicalExpEarned,
    Expression<int>? fixedExpEarned,
    Expression<int>? incomeExpEarned,
    Expression<int>? previousLifetimeExp,
    Expression<int>? finalLifetimeExp,
    Expression<int>? previousRankLevel,
    Expression<int>? newRankLevel,
    Expression<String>? newlyUnlockedLevelsCsv,
    Expression<int>? processedEligibleCount,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? acknowledgedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (backfillVersion != null) 'backfill_version': backfillVersion,
      if (status != null) 'status': status,
      if (historicalExpEarned != null)
        'historical_exp_earned': historicalExpEarned,
      if (fixedExpEarned != null) 'fixed_exp_earned': fixedExpEarned,
      if (incomeExpEarned != null) 'income_exp_earned': incomeExpEarned,
      if (previousLifetimeExp != null)
        'previous_lifetime_exp': previousLifetimeExp,
      if (finalLifetimeExp != null) 'final_lifetime_exp': finalLifetimeExp,
      if (previousRankLevel != null) 'previous_rank_level': previousRankLevel,
      if (newRankLevel != null) 'new_rank_level': newRankLevel,
      if (newlyUnlockedLevelsCsv != null)
        'newly_unlocked_levels_csv': newlyUnlockedLevelsCsv,
      if (processedEligibleCount != null)
        'processed_eligible_count': processedEligibleCount,
      if (completedAt != null) 'completed_at': completedAt,
      if (acknowledgedAt != null) 'acknowledged_at': acknowledgedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemonCourtBackfillRunsCompanion copyWith({
    Value<String>? backfillVersion,
    Value<String>? status,
    Value<int>? historicalExpEarned,
    Value<int>? fixedExpEarned,
    Value<int>? incomeExpEarned,
    Value<int>? previousLifetimeExp,
    Value<int>? finalLifetimeExp,
    Value<int>? previousRankLevel,
    Value<int>? newRankLevel,
    Value<String>? newlyUnlockedLevelsCsv,
    Value<int>? processedEligibleCount,
    Value<DateTime>? completedAt,
    Value<DateTime?>? acknowledgedAt,
    Value<int>? rowid,
  }) {
    return DemonCourtBackfillRunsCompanion(
      backfillVersion: backfillVersion ?? this.backfillVersion,
      status: status ?? this.status,
      historicalExpEarned: historicalExpEarned ?? this.historicalExpEarned,
      fixedExpEarned: fixedExpEarned ?? this.fixedExpEarned,
      incomeExpEarned: incomeExpEarned ?? this.incomeExpEarned,
      previousLifetimeExp: previousLifetimeExp ?? this.previousLifetimeExp,
      finalLifetimeExp: finalLifetimeExp ?? this.finalLifetimeExp,
      previousRankLevel: previousRankLevel ?? this.previousRankLevel,
      newRankLevel: newRankLevel ?? this.newRankLevel,
      newlyUnlockedLevelsCsv:
          newlyUnlockedLevelsCsv ?? this.newlyUnlockedLevelsCsv,
      processedEligibleCount:
          processedEligibleCount ?? this.processedEligibleCount,
      completedAt: completedAt ?? this.completedAt,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (backfillVersion.present) {
      map['backfill_version'] = Variable<String>(backfillVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (historicalExpEarned.present) {
      map['historical_exp_earned'] = Variable<int>(historicalExpEarned.value);
    }
    if (fixedExpEarned.present) {
      map['fixed_exp_earned'] = Variable<int>(fixedExpEarned.value);
    }
    if (incomeExpEarned.present) {
      map['income_exp_earned'] = Variable<int>(incomeExpEarned.value);
    }
    if (previousLifetimeExp.present) {
      map['previous_lifetime_exp'] = Variable<int>(previousLifetimeExp.value);
    }
    if (finalLifetimeExp.present) {
      map['final_lifetime_exp'] = Variable<int>(finalLifetimeExp.value);
    }
    if (previousRankLevel.present) {
      map['previous_rank_level'] = Variable<int>(previousRankLevel.value);
    }
    if (newRankLevel.present) {
      map['new_rank_level'] = Variable<int>(newRankLevel.value);
    }
    if (newlyUnlockedLevelsCsv.present) {
      map['newly_unlocked_levels_csv'] = Variable<String>(
        newlyUnlockedLevelsCsv.value,
      );
    }
    if (processedEligibleCount.present) {
      map['processed_eligible_count'] = Variable<int>(
        processedEligibleCount.value,
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (acknowledgedAt.present) {
      map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtBackfillRunsCompanion(')
          ..write('backfillVersion: $backfillVersion, ')
          ..write('status: $status, ')
          ..write('historicalExpEarned: $historicalExpEarned, ')
          ..write('fixedExpEarned: $fixedExpEarned, ')
          ..write('incomeExpEarned: $incomeExpEarned, ')
          ..write('previousLifetimeExp: $previousLifetimeExp, ')
          ..write('finalLifetimeExp: $finalLifetimeExp, ')
          ..write('previousRankLevel: $previousRankLevel, ')
          ..write('newRankLevel: $newRankLevel, ')
          ..write('newlyUnlockedLevelsCsv: $newlyUnlockedLevelsCsv, ')
          ..write('processedEligibleCount: $processedEligibleCount, ')
          ..write('completedAt: $completedAt, ')
          ..write('acknowledgedAt: $acknowledgedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtQuestRecordsTable extends DemonCourtQuestRecords
    with TableInfo<$DemonCourtQuestRecordsTable, DemonCourtQuestRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtQuestRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _instanceKeyMeta = const VerificationMeta(
    'instanceKey',
  );
  @override
  late final GeneratedColumn<String> instanceKey = GeneratedColumn<String>(
    'instance_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 96,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questIdMeta = const VerificationMeta(
    'questId',
  );
  @override
  late final GeneratedColumn<String> questId = GeneratedColumn<String>(
    'quest_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 48,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodTypeMeta = const VerificationMeta(
    'periodType',
  );
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
    'period_type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodKeyMeta = const VerificationMeta(
    'periodKey',
  );
  @override
  late final GeneratedColumn<String> periodKey = GeneratedColumn<String>(
    'period_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardExpMeta = const VerificationMeta(
    'rewardExp',
  );
  @override
  late final GeneratedColumn<int> rewardExp = GeneratedColumn<int>(
    'reward_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimedAtMeta = const VerificationMeta(
    'claimedAt',
  );
  @override
  late final GeneratedColumn<DateTime> claimedAt = GeneratedColumn<DateTime>(
    'claimed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    instanceKey,
    questId,
    periodType,
    periodKey,
    progress,
    target,
    rewardExp,
    completedAt,
    claimedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_quest_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtQuestRecordEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('instance_key')) {
      context.handle(
        _instanceKeyMeta,
        instanceKey.isAcceptableOrUnknown(
          data['instance_key']!,
          _instanceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instanceKeyMeta);
    }
    if (data.containsKey('quest_id')) {
      context.handle(
        _questIdMeta,
        questId.isAcceptableOrUnknown(data['quest_id']!, _questIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questIdMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
        _periodTypeMeta,
        periodType.isAcceptableOrUnknown(data['period_type']!, _periodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_periodTypeMeta);
    }
    if (data.containsKey('period_key')) {
      context.handle(
        _periodKeyMeta,
        periodKey.isAcceptableOrUnknown(data['period_key']!, _periodKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_periodKeyMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('reward_exp')) {
      context.handle(
        _rewardExpMeta,
        rewardExp.isAcceptableOrUnknown(data['reward_exp']!, _rewardExpMeta),
      );
    } else if (isInserting) {
      context.missing(_rewardExpMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('claimed_at')) {
      context.handle(
        _claimedAtMeta,
        claimedAt.isAcceptableOrUnknown(data['claimed_at']!, _claimedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {instanceKey};
  @override
  DemonCourtQuestRecordEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtQuestRecordEntry(
      instanceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instance_key'],
      )!,
      questId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quest_id'],
      )!,
      periodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_type'],
      )!,
      periodKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_key'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      rewardExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_exp'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      claimedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}claimed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DemonCourtQuestRecordsTable createAlias(String alias) {
    return $DemonCourtQuestRecordsTable(attachedDatabase, alias);
  }
}

class DemonCourtQuestRecordEntry extends DataClass
    implements Insertable<DemonCourtQuestRecordEntry> {
  final String instanceKey;
  final String questId;

  /// `daily` or `weekly`.
  final String periodType;

  /// Local calendar period identifier (`YYYY-MM-DD` for daily,
  /// `week:YYYY-MM-DD` anchored to local Monday for weekly).
  final String periodKey;
  final int progress;
  final int target;
  final int rewardExp;
  final DateTime? completedAt;
  final DateTime? claimedAt;
  final DateTime updatedAt;
  const DemonCourtQuestRecordEntry({
    required this.instanceKey,
    required this.questId,
    required this.periodType,
    required this.periodKey,
    required this.progress,
    required this.target,
    required this.rewardExp,
    this.completedAt,
    this.claimedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['instance_key'] = Variable<String>(instanceKey);
    map['quest_id'] = Variable<String>(questId);
    map['period_type'] = Variable<String>(periodType);
    map['period_key'] = Variable<String>(periodKey);
    map['progress'] = Variable<int>(progress);
    map['target'] = Variable<int>(target);
    map['reward_exp'] = Variable<int>(rewardExp);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || claimedAt != null) {
      map['claimed_at'] = Variable<DateTime>(claimedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DemonCourtQuestRecordsCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtQuestRecordsCompanion(
      instanceKey: Value(instanceKey),
      questId: Value(questId),
      periodType: Value(periodType),
      periodKey: Value(periodKey),
      progress: Value(progress),
      target: Value(target),
      rewardExp: Value(rewardExp),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      claimedAt: claimedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DemonCourtQuestRecordEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtQuestRecordEntry(
      instanceKey: serializer.fromJson<String>(json['instanceKey']),
      questId: serializer.fromJson<String>(json['questId']),
      periodType: serializer.fromJson<String>(json['periodType']),
      periodKey: serializer.fromJson<String>(json['periodKey']),
      progress: serializer.fromJson<int>(json['progress']),
      target: serializer.fromJson<int>(json['target']),
      rewardExp: serializer.fromJson<int>(json['rewardExp']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      claimedAt: serializer.fromJson<DateTime?>(json['claimedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'instanceKey': serializer.toJson<String>(instanceKey),
      'questId': serializer.toJson<String>(questId),
      'periodType': serializer.toJson<String>(periodType),
      'periodKey': serializer.toJson<String>(periodKey),
      'progress': serializer.toJson<int>(progress),
      'target': serializer.toJson<int>(target),
      'rewardExp': serializer.toJson<int>(rewardExp),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'claimedAt': serializer.toJson<DateTime?>(claimedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DemonCourtQuestRecordEntry copyWith({
    String? instanceKey,
    String? questId,
    String? periodType,
    String? periodKey,
    int? progress,
    int? target,
    int? rewardExp,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> claimedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => DemonCourtQuestRecordEntry(
    instanceKey: instanceKey ?? this.instanceKey,
    questId: questId ?? this.questId,
    periodType: periodType ?? this.periodType,
    periodKey: periodKey ?? this.periodKey,
    progress: progress ?? this.progress,
    target: target ?? this.target,
    rewardExp: rewardExp ?? this.rewardExp,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    claimedAt: claimedAt.present ? claimedAt.value : this.claimedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DemonCourtQuestRecordEntry copyWithCompanion(
    DemonCourtQuestRecordsCompanion data,
  ) {
    return DemonCourtQuestRecordEntry(
      instanceKey: data.instanceKey.present
          ? data.instanceKey.value
          : this.instanceKey,
      questId: data.questId.present ? data.questId.value : this.questId,
      periodType: data.periodType.present
          ? data.periodType.value
          : this.periodType,
      periodKey: data.periodKey.present ? data.periodKey.value : this.periodKey,
      progress: data.progress.present ? data.progress.value : this.progress,
      target: data.target.present ? data.target.value : this.target,
      rewardExp: data.rewardExp.present ? data.rewardExp.value : this.rewardExp,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      claimedAt: data.claimedAt.present ? data.claimedAt.value : this.claimedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtQuestRecordEntry(')
          ..write('instanceKey: $instanceKey, ')
          ..write('questId: $questId, ')
          ..write('periodType: $periodType, ')
          ..write('periodKey: $periodKey, ')
          ..write('progress: $progress, ')
          ..write('target: $target, ')
          ..write('rewardExp: $rewardExp, ')
          ..write('completedAt: $completedAt, ')
          ..write('claimedAt: $claimedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    instanceKey,
    questId,
    periodType,
    periodKey,
    progress,
    target,
    rewardExp,
    completedAt,
    claimedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtQuestRecordEntry &&
          other.instanceKey == this.instanceKey &&
          other.questId == this.questId &&
          other.periodType == this.periodType &&
          other.periodKey == this.periodKey &&
          other.progress == this.progress &&
          other.target == this.target &&
          other.rewardExp == this.rewardExp &&
          other.completedAt == this.completedAt &&
          other.claimedAt == this.claimedAt &&
          other.updatedAt == this.updatedAt);
}

class DemonCourtQuestRecordsCompanion
    extends UpdateCompanion<DemonCourtQuestRecordEntry> {
  final Value<String> instanceKey;
  final Value<String> questId;
  final Value<String> periodType;
  final Value<String> periodKey;
  final Value<int> progress;
  final Value<int> target;
  final Value<int> rewardExp;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> claimedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DemonCourtQuestRecordsCompanion({
    this.instanceKey = const Value.absent(),
    this.questId = const Value.absent(),
    this.periodType = const Value.absent(),
    this.periodKey = const Value.absent(),
    this.progress = const Value.absent(),
    this.target = const Value.absent(),
    this.rewardExp = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.claimedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemonCourtQuestRecordsCompanion.insert({
    required String instanceKey,
    required String questId,
    required String periodType,
    required String periodKey,
    this.progress = const Value.absent(),
    required int target,
    required int rewardExp,
    this.completedAt = const Value.absent(),
    this.claimedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : instanceKey = Value(instanceKey),
       questId = Value(questId),
       periodType = Value(periodType),
       periodKey = Value(periodKey),
       target = Value(target),
       rewardExp = Value(rewardExp);
  static Insertable<DemonCourtQuestRecordEntry> custom({
    Expression<String>? instanceKey,
    Expression<String>? questId,
    Expression<String>? periodType,
    Expression<String>? periodKey,
    Expression<int>? progress,
    Expression<int>? target,
    Expression<int>? rewardExp,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? claimedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (instanceKey != null) 'instance_key': instanceKey,
      if (questId != null) 'quest_id': questId,
      if (periodType != null) 'period_type': periodType,
      if (periodKey != null) 'period_key': periodKey,
      if (progress != null) 'progress': progress,
      if (target != null) 'target': target,
      if (rewardExp != null) 'reward_exp': rewardExp,
      if (completedAt != null) 'completed_at': completedAt,
      if (claimedAt != null) 'claimed_at': claimedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemonCourtQuestRecordsCompanion copyWith({
    Value<String>? instanceKey,
    Value<String>? questId,
    Value<String>? periodType,
    Value<String>? periodKey,
    Value<int>? progress,
    Value<int>? target,
    Value<int>? rewardExp,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? claimedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DemonCourtQuestRecordsCompanion(
      instanceKey: instanceKey ?? this.instanceKey,
      questId: questId ?? this.questId,
      periodType: periodType ?? this.periodType,
      periodKey: periodKey ?? this.periodKey,
      progress: progress ?? this.progress,
      target: target ?? this.target,
      rewardExp: rewardExp ?? this.rewardExp,
      completedAt: completedAt ?? this.completedAt,
      claimedAt: claimedAt ?? this.claimedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (instanceKey.present) {
      map['instance_key'] = Variable<String>(instanceKey.value);
    }
    if (questId.present) {
      map['quest_id'] = Variable<String>(questId.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (periodKey.present) {
      map['period_key'] = Variable<String>(periodKey.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (rewardExp.present) {
      map['reward_exp'] = Variable<int>(rewardExp.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (claimedAt.present) {
      map['claimed_at'] = Variable<DateTime>(claimedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtQuestRecordsCompanion(')
          ..write('instanceKey: $instanceKey, ')
          ..write('questId: $questId, ')
          ..write('periodType: $periodType, ')
          ..write('periodKey: $periodKey, ')
          ..write('progress: $progress, ')
          ..write('target: $target, ')
          ..write('rewardExp: $rewardExp, ')
          ..write('completedAt: $completedAt, ')
          ..write('claimedAt: $claimedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtAchievementsTable extends DemonCourtAchievements
    with TableInfo<$DemonCourtAchievementsTable, DemonCourtAchievementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardExpMeta = const VerificationMeta(
    'rewardExp',
  );
  @override
  late final GeneratedColumn<int> rewardExp = GeneratedColumn<int>(
    'reward_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressValueMeta = const VerificationMeta(
    'progressValue',
  );
  @override
  late final GeneratedColumn<int> progressValue = GeneratedColumn<int>(
    'progress_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    achievementId,
    category,
    rewardExp,
    progressValue,
    unlockedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtAchievementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('reward_exp')) {
      context.handle(
        _rewardExpMeta,
        rewardExp.isAcceptableOrUnknown(data['reward_exp']!, _rewardExpMeta),
      );
    }
    if (data.containsKey('progress_value')) {
      context.handle(
        _progressValueMeta,
        progressValue.isAcceptableOrUnknown(
          data['progress_value']!,
          _progressValueMeta,
        ),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  DemonCourtAchievementEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtAchievementEntry(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      rewardExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_exp'],
      )!,
      progressValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress_value'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
    );
  }

  @override
  $DemonCourtAchievementsTable createAlias(String alias) {
    return $DemonCourtAchievementsTable(attachedDatabase, alias);
  }
}

class DemonCourtAchievementEntry extends DataClass
    implements Insertable<DemonCourtAchievementEntry> {
  final String achievementId;
  final String category;
  final int rewardExp;
  final int progressValue;
  final DateTime unlockedAt;
  const DemonCourtAchievementEntry({
    required this.achievementId,
    required this.category,
    required this.rewardExp,
    required this.progressValue,
    required this.unlockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['category'] = Variable<String>(category);
    map['reward_exp'] = Variable<int>(rewardExp);
    map['progress_value'] = Variable<int>(progressValue);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    return map;
  }

  DemonCourtAchievementsCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtAchievementsCompanion(
      achievementId: Value(achievementId),
      category: Value(category),
      rewardExp: Value(rewardExp),
      progressValue: Value(progressValue),
      unlockedAt: Value(unlockedAt),
    );
  }

  factory DemonCourtAchievementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtAchievementEntry(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      category: serializer.fromJson<String>(json['category']),
      rewardExp: serializer.fromJson<int>(json['rewardExp']),
      progressValue: serializer.fromJson<int>(json['progressValue']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'category': serializer.toJson<String>(category),
      'rewardExp': serializer.toJson<int>(rewardExp),
      'progressValue': serializer.toJson<int>(progressValue),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
    };
  }

  DemonCourtAchievementEntry copyWith({
    String? achievementId,
    String? category,
    int? rewardExp,
    int? progressValue,
    DateTime? unlockedAt,
  }) => DemonCourtAchievementEntry(
    achievementId: achievementId ?? this.achievementId,
    category: category ?? this.category,
    rewardExp: rewardExp ?? this.rewardExp,
    progressValue: progressValue ?? this.progressValue,
    unlockedAt: unlockedAt ?? this.unlockedAt,
  );
  DemonCourtAchievementEntry copyWithCompanion(
    DemonCourtAchievementsCompanion data,
  ) {
    return DemonCourtAchievementEntry(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      category: data.category.present ? data.category.value : this.category,
      rewardExp: data.rewardExp.present ? data.rewardExp.value : this.rewardExp,
      progressValue: data.progressValue.present
          ? data.progressValue.value
          : this.progressValue,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtAchievementEntry(')
          ..write('achievementId: $achievementId, ')
          ..write('category: $category, ')
          ..write('rewardExp: $rewardExp, ')
          ..write('progressValue: $progressValue, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    achievementId,
    category,
    rewardExp,
    progressValue,
    unlockedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtAchievementEntry &&
          other.achievementId == this.achievementId &&
          other.category == this.category &&
          other.rewardExp == this.rewardExp &&
          other.progressValue == this.progressValue &&
          other.unlockedAt == this.unlockedAt);
}

class DemonCourtAchievementsCompanion
    extends UpdateCompanion<DemonCourtAchievementEntry> {
  final Value<String> achievementId;
  final Value<String> category;
  final Value<int> rewardExp;
  final Value<int> progressValue;
  final Value<DateTime> unlockedAt;
  final Value<int> rowid;
  const DemonCourtAchievementsCompanion({
    this.achievementId = const Value.absent(),
    this.category = const Value.absent(),
    this.rewardExp = const Value.absent(),
    this.progressValue = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemonCourtAchievementsCompanion.insert({
    required String achievementId,
    required String category,
    this.rewardExp = const Value.absent(),
    this.progressValue = const Value.absent(),
    required DateTime unlockedAt,
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       category = Value(category),
       unlockedAt = Value(unlockedAt);
  static Insertable<DemonCourtAchievementEntry> custom({
    Expression<String>? achievementId,
    Expression<String>? category,
    Expression<int>? rewardExp,
    Expression<int>? progressValue,
    Expression<DateTime>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (category != null) 'category': category,
      if (rewardExp != null) 'reward_exp': rewardExp,
      if (progressValue != null) 'progress_value': progressValue,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemonCourtAchievementsCompanion copyWith({
    Value<String>? achievementId,
    Value<String>? category,
    Value<int>? rewardExp,
    Value<int>? progressValue,
    Value<DateTime>? unlockedAt,
    Value<int>? rowid,
  }) {
    return DemonCourtAchievementsCompanion(
      achievementId: achievementId ?? this.achievementId,
      category: category ?? this.category,
      rewardExp: rewardExp ?? this.rewardExp,
      progressValue: progressValue ?? this.progressValue,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (rewardExp.present) {
      map['reward_exp'] = Variable<int>(rewardExp.value);
    }
    if (progressValue.present) {
      map['progress_value'] = Variable<int>(progressValue.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtAchievementsCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('category: $category, ')
          ..write('rewardExp: $rewardExp, ')
          ..write('progressValue: $progressValue, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtStreakDaysTable extends DemonCourtStreakDays
    with TableInfo<$DemonCourtStreakDaysTable, DemonCourtStreakDayEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtStreakDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerSourceMeta = const VerificationMeta(
    'triggerSource',
  );
  @override
  late final GeneratedColumn<String> triggerSource = GeneratedColumn<String>(
    'trigger_source',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualifiedAtMeta = const VerificationMeta(
    'qualifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> qualifiedAt = GeneratedColumn<DateTime>(
    'qualified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dateKey, triggerSource, qualifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_streak_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtStreakDayEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('trigger_source')) {
      context.handle(
        _triggerSourceMeta,
        triggerSource.isAcceptableOrUnknown(
          data['trigger_source']!,
          _triggerSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerSourceMeta);
    }
    if (data.containsKey('qualified_at')) {
      context.handle(
        _qualifiedAtMeta,
        qualifiedAt.isAcceptableOrUnknown(
          data['qualified_at']!,
          _qualifiedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qualifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DemonCourtStreakDayEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtStreakDayEntry(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      triggerSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_source'],
      )!,
      qualifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}qualified_at'],
      )!,
    );
  }

  @override
  $DemonCourtStreakDaysTable createAlias(String alias) {
    return $DemonCourtStreakDaysTable(attachedDatabase, alias);
  }
}

class DemonCourtStreakDayEntry extends DataClass
    implements Insertable<DemonCourtStreakDayEntry> {
  final String dateKey;

  /// Meaningful trigger source (`transaction`, `loan`, `repayment`,
  /// `savings_contribution`, `daily_review`, `weekly_review`).
  final String triggerSource;
  final DateTime qualifiedAt;
  const DemonCourtStreakDayEntry({
    required this.dateKey,
    required this.triggerSource,
    required this.qualifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['trigger_source'] = Variable<String>(triggerSource);
    map['qualified_at'] = Variable<DateTime>(qualifiedAt);
    return map;
  }

  DemonCourtStreakDaysCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtStreakDaysCompanion(
      dateKey: Value(dateKey),
      triggerSource: Value(triggerSource),
      qualifiedAt: Value(qualifiedAt),
    );
  }

  factory DemonCourtStreakDayEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtStreakDayEntry(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      triggerSource: serializer.fromJson<String>(json['triggerSource']),
      qualifiedAt: serializer.fromJson<DateTime>(json['qualifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'triggerSource': serializer.toJson<String>(triggerSource),
      'qualifiedAt': serializer.toJson<DateTime>(qualifiedAt),
    };
  }

  DemonCourtStreakDayEntry copyWith({
    String? dateKey,
    String? triggerSource,
    DateTime? qualifiedAt,
  }) => DemonCourtStreakDayEntry(
    dateKey: dateKey ?? this.dateKey,
    triggerSource: triggerSource ?? this.triggerSource,
    qualifiedAt: qualifiedAt ?? this.qualifiedAt,
  );
  DemonCourtStreakDayEntry copyWithCompanion(
    DemonCourtStreakDaysCompanion data,
  ) {
    return DemonCourtStreakDayEntry(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      triggerSource: data.triggerSource.present
          ? data.triggerSource.value
          : this.triggerSource,
      qualifiedAt: data.qualifiedAt.present
          ? data.qualifiedAt.value
          : this.qualifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtStreakDayEntry(')
          ..write('dateKey: $dateKey, ')
          ..write('triggerSource: $triggerSource, ')
          ..write('qualifiedAt: $qualifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dateKey, triggerSource, qualifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtStreakDayEntry &&
          other.dateKey == this.dateKey &&
          other.triggerSource == this.triggerSource &&
          other.qualifiedAt == this.qualifiedAt);
}

class DemonCourtStreakDaysCompanion
    extends UpdateCompanion<DemonCourtStreakDayEntry> {
  final Value<String> dateKey;
  final Value<String> triggerSource;
  final Value<DateTime> qualifiedAt;
  final Value<int> rowid;
  const DemonCourtStreakDaysCompanion({
    this.dateKey = const Value.absent(),
    this.triggerSource = const Value.absent(),
    this.qualifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemonCourtStreakDaysCompanion.insert({
    required String dateKey,
    required String triggerSource,
    required DateTime qualifiedAt,
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       triggerSource = Value(triggerSource),
       qualifiedAt = Value(qualifiedAt);
  static Insertable<DemonCourtStreakDayEntry> custom({
    Expression<String>? dateKey,
    Expression<String>? triggerSource,
    Expression<DateTime>? qualifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (triggerSource != null) 'trigger_source': triggerSource,
      if (qualifiedAt != null) 'qualified_at': qualifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemonCourtStreakDaysCompanion copyWith({
    Value<String>? dateKey,
    Value<String>? triggerSource,
    Value<DateTime>? qualifiedAt,
    Value<int>? rowid,
  }) {
    return DemonCourtStreakDaysCompanion(
      dateKey: dateKey ?? this.dateKey,
      triggerSource: triggerSource ?? this.triggerSource,
      qualifiedAt: qualifiedAt ?? this.qualifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (triggerSource.present) {
      map['trigger_source'] = Variable<String>(triggerSource.value);
    }
    if (qualifiedAt.present) {
      map['qualified_at'] = Variable<DateTime>(qualifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtStreakDaysCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('triggerSource: $triggerSource, ')
          ..write('qualifiedAt: $qualifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtStreakStateTable extends DemonCourtStreakState
    with TableInfo<$DemonCourtStreakStateTable, DemonCourtStreakStateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtStreakStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bestStreakMeta = const VerificationMeta(
    'bestStreak',
  );
  @override
  late final GeneratedColumn<int> bestStreak = GeneratedColumn<int>(
    'best_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastQualifyingDateMeta =
      const VerificationMeta('lastQualifyingDate');
  @override
  late final GeneratedColumn<String> lastQualifyingDate =
      GeneratedColumn<String>(
        'last_qualifying_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentStreak,
    bestStreak,
    lastQualifyingDate,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_streak_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtStreakStateEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('best_streak')) {
      context.handle(
        _bestStreakMeta,
        bestStreak.isAcceptableOrUnknown(data['best_streak']!, _bestStreakMeta),
      );
    }
    if (data.containsKey('last_qualifying_date')) {
      context.handle(
        _lastQualifyingDateMeta,
        lastQualifyingDate.isAcceptableOrUnknown(
          data['last_qualifying_date']!,
          _lastQualifyingDateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DemonCourtStreakStateEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtStreakStateEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      bestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_streak'],
      )!,
      lastQualifyingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_qualifying_date'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DemonCourtStreakStateTable createAlias(String alias) {
    return $DemonCourtStreakStateTable(attachedDatabase, alias);
  }
}

class DemonCourtStreakStateEntry extends DataClass
    implements Insertable<DemonCourtStreakStateEntry> {
  final int id;
  final int currentStreak;
  final int bestStreak;
  final String? lastQualifyingDate;
  final DateTime updatedAt;
  const DemonCourtStreakStateEntry({
    required this.id,
    required this.currentStreak,
    required this.bestStreak,
    this.lastQualifyingDate,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_streak'] = Variable<int>(currentStreak);
    map['best_streak'] = Variable<int>(bestStreak);
    if (!nullToAbsent || lastQualifyingDate != null) {
      map['last_qualifying_date'] = Variable<String>(lastQualifyingDate);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DemonCourtStreakStateCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtStreakStateCompanion(
      id: Value(id),
      currentStreak: Value(currentStreak),
      bestStreak: Value(bestStreak),
      lastQualifyingDate: lastQualifyingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastQualifyingDate),
      updatedAt: Value(updatedAt),
    );
  }

  factory DemonCourtStreakStateEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtStreakStateEntry(
      id: serializer.fromJson<int>(json['id']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      bestStreak: serializer.fromJson<int>(json['bestStreak']),
      lastQualifyingDate: serializer.fromJson<String?>(
        json['lastQualifyingDate'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'bestStreak': serializer.toJson<int>(bestStreak),
      'lastQualifyingDate': serializer.toJson<String?>(lastQualifyingDate),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DemonCourtStreakStateEntry copyWith({
    int? id,
    int? currentStreak,
    int? bestStreak,
    Value<String?> lastQualifyingDate = const Value.absent(),
    DateTime? updatedAt,
  }) => DemonCourtStreakStateEntry(
    id: id ?? this.id,
    currentStreak: currentStreak ?? this.currentStreak,
    bestStreak: bestStreak ?? this.bestStreak,
    lastQualifyingDate: lastQualifyingDate.present
        ? lastQualifyingDate.value
        : this.lastQualifyingDate,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DemonCourtStreakStateEntry copyWithCompanion(
    DemonCourtStreakStateCompanion data,
  ) {
    return DemonCourtStreakStateEntry(
      id: data.id.present ? data.id.value : this.id,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      bestStreak: data.bestStreak.present
          ? data.bestStreak.value
          : this.bestStreak,
      lastQualifyingDate: data.lastQualifyingDate.present
          ? data.lastQualifyingDate.value
          : this.lastQualifyingDate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtStreakStateEntry(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('lastQualifyingDate: $lastQualifyingDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, currentStreak, bestStreak, lastQualifyingDate, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtStreakStateEntry &&
          other.id == this.id &&
          other.currentStreak == this.currentStreak &&
          other.bestStreak == this.bestStreak &&
          other.lastQualifyingDate == this.lastQualifyingDate &&
          other.updatedAt == this.updatedAt);
}

class DemonCourtStreakStateCompanion
    extends UpdateCompanion<DemonCourtStreakStateEntry> {
  final Value<int> id;
  final Value<int> currentStreak;
  final Value<int> bestStreak;
  final Value<String?> lastQualifyingDate;
  final Value<DateTime> updatedAt;
  const DemonCourtStreakStateCompanion({
    this.id = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    this.lastQualifyingDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DemonCourtStreakStateCompanion.insert({
    this.id = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.bestStreak = const Value.absent(),
    this.lastQualifyingDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<DemonCourtStreakStateEntry> custom({
    Expression<int>? id,
    Expression<int>? currentStreak,
    Expression<int>? bestStreak,
    Expression<String>? lastQualifyingDate,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (bestStreak != null) 'best_streak': bestStreak,
      if (lastQualifyingDate != null)
        'last_qualifying_date': lastQualifyingDate,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DemonCourtStreakStateCompanion copyWith({
    Value<int>? id,
    Value<int>? currentStreak,
    Value<int>? bestStreak,
    Value<String?>? lastQualifyingDate,
    Value<DateTime>? updatedAt,
  }) {
    return DemonCourtStreakStateCompanion(
      id: id ?? this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastQualifyingDate: lastQualifyingDate ?? this.lastQualifyingDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (bestStreak.present) {
      map['best_streak'] = Variable<int>(bestStreak.value);
    }
    if (lastQualifyingDate.present) {
      map['last_qualifying_date'] = Variable<String>(lastQualifyingDate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtStreakStateCompanion(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('bestStreak: $bestStreak, ')
          ..write('lastQualifyingDate: $lastQualifyingDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DemonCourtProfileCosmeticsTable extends DemonCourtProfileCosmetics
    with
        TableInfo<
          $DemonCourtProfileCosmeticsTable,
          DemonCourtProfileCosmeticEntry
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemonCourtProfileCosmeticsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _equippedTitleIdMeta = const VerificationMeta(
    'equippedTitleId',
  );
  @override
  late final GeneratedColumn<String> equippedTitleId = GeneratedColumn<String>(
    'equipped_title_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _featuredAchievementIdMeta =
      const VerificationMeta('featuredAchievementId');
  @override
  late final GeneratedColumn<String> featuredAchievementId =
      GeneratedColumn<String>(
        'featured_achievement_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _selectedFrameIdMeta = const VerificationMeta(
    'selectedFrameId',
  );
  @override
  late final GeneratedColumn<String> selectedFrameId = GeneratedColumn<String>(
    'selected_frame_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    equippedTitleId,
    featuredAchievementId,
    selectedFrameId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demon_court_profile_cosmetics';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemonCourtProfileCosmeticEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('equipped_title_id')) {
      context.handle(
        _equippedTitleIdMeta,
        equippedTitleId.isAcceptableOrUnknown(
          data['equipped_title_id']!,
          _equippedTitleIdMeta,
        ),
      );
    }
    if (data.containsKey('featured_achievement_id')) {
      context.handle(
        _featuredAchievementIdMeta,
        featuredAchievementId.isAcceptableOrUnknown(
          data['featured_achievement_id']!,
          _featuredAchievementIdMeta,
        ),
      );
    }
    if (data.containsKey('selected_frame_id')) {
      context.handle(
        _selectedFrameIdMeta,
        selectedFrameId.isAcceptableOrUnknown(
          data['selected_frame_id']!,
          _selectedFrameIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DemonCourtProfileCosmeticEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemonCourtProfileCosmeticEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      equippedTitleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipped_title_id'],
      ),
      featuredAchievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}featured_achievement_id'],
      ),
      selectedFrameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_frame_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DemonCourtProfileCosmeticsTable createAlias(String alias) {
    return $DemonCourtProfileCosmeticsTable(attachedDatabase, alias);
  }
}

class DemonCourtProfileCosmeticEntry extends DataClass
    implements Insertable<DemonCourtProfileCosmeticEntry> {
  final int id;
  final String? equippedTitleId;
  final String? featuredAchievementId;
  final String? selectedFrameId;
  final DateTime updatedAt;
  const DemonCourtProfileCosmeticEntry({
    required this.id,
    this.equippedTitleId,
    this.featuredAchievementId,
    this.selectedFrameId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || equippedTitleId != null) {
      map['equipped_title_id'] = Variable<String>(equippedTitleId);
    }
    if (!nullToAbsent || featuredAchievementId != null) {
      map['featured_achievement_id'] = Variable<String>(featuredAchievementId);
    }
    if (!nullToAbsent || selectedFrameId != null) {
      map['selected_frame_id'] = Variable<String>(selectedFrameId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DemonCourtProfileCosmeticsCompanion toCompanion(bool nullToAbsent) {
    return DemonCourtProfileCosmeticsCompanion(
      id: Value(id),
      equippedTitleId: equippedTitleId == null && nullToAbsent
          ? const Value.absent()
          : Value(equippedTitleId),
      featuredAchievementId: featuredAchievementId == null && nullToAbsent
          ? const Value.absent()
          : Value(featuredAchievementId),
      selectedFrameId: selectedFrameId == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedFrameId),
      updatedAt: Value(updatedAt),
    );
  }

  factory DemonCourtProfileCosmeticEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemonCourtProfileCosmeticEntry(
      id: serializer.fromJson<int>(json['id']),
      equippedTitleId: serializer.fromJson<String?>(json['equippedTitleId']),
      featuredAchievementId: serializer.fromJson<String?>(
        json['featuredAchievementId'],
      ),
      selectedFrameId: serializer.fromJson<String?>(json['selectedFrameId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'equippedTitleId': serializer.toJson<String?>(equippedTitleId),
      'featuredAchievementId': serializer.toJson<String?>(
        featuredAchievementId,
      ),
      'selectedFrameId': serializer.toJson<String?>(selectedFrameId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DemonCourtProfileCosmeticEntry copyWith({
    int? id,
    Value<String?> equippedTitleId = const Value.absent(),
    Value<String?> featuredAchievementId = const Value.absent(),
    Value<String?> selectedFrameId = const Value.absent(),
    DateTime? updatedAt,
  }) => DemonCourtProfileCosmeticEntry(
    id: id ?? this.id,
    equippedTitleId: equippedTitleId.present
        ? equippedTitleId.value
        : this.equippedTitleId,
    featuredAchievementId: featuredAchievementId.present
        ? featuredAchievementId.value
        : this.featuredAchievementId,
    selectedFrameId: selectedFrameId.present
        ? selectedFrameId.value
        : this.selectedFrameId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DemonCourtProfileCosmeticEntry copyWithCompanion(
    DemonCourtProfileCosmeticsCompanion data,
  ) {
    return DemonCourtProfileCosmeticEntry(
      id: data.id.present ? data.id.value : this.id,
      equippedTitleId: data.equippedTitleId.present
          ? data.equippedTitleId.value
          : this.equippedTitleId,
      featuredAchievementId: data.featuredAchievementId.present
          ? data.featuredAchievementId.value
          : this.featuredAchievementId,
      selectedFrameId: data.selectedFrameId.present
          ? data.selectedFrameId.value
          : this.selectedFrameId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtProfileCosmeticEntry(')
          ..write('id: $id, ')
          ..write('equippedTitleId: $equippedTitleId, ')
          ..write('featuredAchievementId: $featuredAchievementId, ')
          ..write('selectedFrameId: $selectedFrameId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    equippedTitleId,
    featuredAchievementId,
    selectedFrameId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemonCourtProfileCosmeticEntry &&
          other.id == this.id &&
          other.equippedTitleId == this.equippedTitleId &&
          other.featuredAchievementId == this.featuredAchievementId &&
          other.selectedFrameId == this.selectedFrameId &&
          other.updatedAt == this.updatedAt);
}

class DemonCourtProfileCosmeticsCompanion
    extends UpdateCompanion<DemonCourtProfileCosmeticEntry> {
  final Value<int> id;
  final Value<String?> equippedTitleId;
  final Value<String?> featuredAchievementId;
  final Value<String?> selectedFrameId;
  final Value<DateTime> updatedAt;
  const DemonCourtProfileCosmeticsCompanion({
    this.id = const Value.absent(),
    this.equippedTitleId = const Value.absent(),
    this.featuredAchievementId = const Value.absent(),
    this.selectedFrameId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DemonCourtProfileCosmeticsCompanion.insert({
    this.id = const Value.absent(),
    this.equippedTitleId = const Value.absent(),
    this.featuredAchievementId = const Value.absent(),
    this.selectedFrameId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<DemonCourtProfileCosmeticEntry> custom({
    Expression<int>? id,
    Expression<String>? equippedTitleId,
    Expression<String>? featuredAchievementId,
    Expression<String>? selectedFrameId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (equippedTitleId != null) 'equipped_title_id': equippedTitleId,
      if (featuredAchievementId != null)
        'featured_achievement_id': featuredAchievementId,
      if (selectedFrameId != null) 'selected_frame_id': selectedFrameId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DemonCourtProfileCosmeticsCompanion copyWith({
    Value<int>? id,
    Value<String?>? equippedTitleId,
    Value<String?>? featuredAchievementId,
    Value<String?>? selectedFrameId,
    Value<DateTime>? updatedAt,
  }) {
    return DemonCourtProfileCosmeticsCompanion(
      id: id ?? this.id,
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      featuredAchievementId:
          featuredAchievementId ?? this.featuredAchievementId,
      selectedFrameId: selectedFrameId ?? this.selectedFrameId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (equippedTitleId.present) {
      map['equipped_title_id'] = Variable<String>(equippedTitleId.value);
    }
    if (featuredAchievementId.present) {
      map['featured_achievement_id'] = Variable<String>(
        featuredAchievementId.value,
      );
    }
    if (selectedFrameId.present) {
      map['selected_frame_id'] = Variable<String>(selectedFrameId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemonCourtProfileCosmeticsCompanion(')
          ..write('id: $id, ')
          ..write('equippedTitleId: $equippedTitleId, ')
          ..write('featuredAchievementId: $featuredAchievementId, ')
          ..write('selectedFrameId: $selectedFrameId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BikeProfilesTable extends BikeProfiles
    with TableInfo<$BikeProfilesTable, BikeProfileEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikeProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('My Bike'),
  );
  static const VerificationMeta _plateNumberMeta = const VerificationMeta(
    'plateNumber',
  );
  @override
  late final GeneratedColumn<String> plateNumber = GeneratedColumn<String>(
    'plate_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _initialOdometerKmMeta = const VerificationMeta(
    'initialOdometerKm',
  );
  @override
  late final GeneratedColumn<double> initialOdometerKm =
      GeneratedColumn<double>(
        'initial_odometer_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _initialReadingAtMeta = const VerificationMeta(
    'initialReadingAt',
  );
  @override
  late final GeneratedColumn<DateTime> initialReadingAt =
      GeneratedColumn<DateTime>(
        'initial_reading_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _currentConfirmedOdometerKmMeta =
      const VerificationMeta('currentConfirmedOdometerKm');
  @override
  late final GeneratedColumn<double> currentConfirmedOdometerKm =
      GeneratedColumn<double>(
        'current_confirmed_odometer_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastConfirmedOdometerKmMeta =
      const VerificationMeta('lastConfirmedOdometerKm');
  @override
  late final GeneratedColumn<double> lastConfirmedOdometerKm =
      GeneratedColumn<double>(
        'last_confirmed_odometer_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastCheckpointAtMeta = const VerificationMeta(
    'lastCheckpointAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCheckpointAt =
      GeneratedColumn<DateTime>(
        'last_checkpoint_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(9),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _reminderFrequencyDaysMeta =
      const VerificationMeta('reminderFrequencyDays');
  @override
  late final GeneratedColumn<int> reminderFrequencyDays = GeneratedColumn<int>(
    'reminder_frequency_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _snoozeHoursMeta = const VerificationMeta(
    'snoozeHours',
  );
  @override
  late final GeneratedColumn<int> snoozeHours = GeneratedColumn<int>(
    'snooze_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(24),
  );
  static const VerificationMeta _nextReminderAtMeta = const VerificationMeta(
    'nextReminderAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextReminderAt =
      GeneratedColumn<DateTime>(
        'next_reminder_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    plateNumber,
    initialOdometerKm,
    initialReadingAt,
    currentConfirmedOdometerKm,
    lastConfirmedOdometerKm,
    lastCheckpointAt,
    reminderEnabled,
    reminderHour,
    reminderMinute,
    reminderFrequencyDays,
    snoozeHours,
    nextReminderAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bike_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<BikeProfileEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('plate_number')) {
      context.handle(
        _plateNumberMeta,
        plateNumber.isAcceptableOrUnknown(
          data['plate_number']!,
          _plateNumberMeta,
        ),
      );
    }
    if (data.containsKey('initial_odometer_km')) {
      context.handle(
        _initialOdometerKmMeta,
        initialOdometerKm.isAcceptableOrUnknown(
          data['initial_odometer_km']!,
          _initialOdometerKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialOdometerKmMeta);
    }
    if (data.containsKey('initial_reading_at')) {
      context.handle(
        _initialReadingAtMeta,
        initialReadingAt.isAcceptableOrUnknown(
          data['initial_reading_at']!,
          _initialReadingAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialReadingAtMeta);
    }
    if (data.containsKey('current_confirmed_odometer_km')) {
      context.handle(
        _currentConfirmedOdometerKmMeta,
        currentConfirmedOdometerKm.isAcceptableOrUnknown(
          data['current_confirmed_odometer_km']!,
          _currentConfirmedOdometerKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentConfirmedOdometerKmMeta);
    }
    if (data.containsKey('last_confirmed_odometer_km')) {
      context.handle(
        _lastConfirmedOdometerKmMeta,
        lastConfirmedOdometerKm.isAcceptableOrUnknown(
          data['last_confirmed_odometer_km']!,
          _lastConfirmedOdometerKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastConfirmedOdometerKmMeta);
    }
    if (data.containsKey('last_checkpoint_at')) {
      context.handle(
        _lastCheckpointAtMeta,
        lastCheckpointAt.isAcceptableOrUnknown(
          data['last_checkpoint_at']!,
          _lastCheckpointAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastCheckpointAtMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('reminder_frequency_days')) {
      context.handle(
        _reminderFrequencyDaysMeta,
        reminderFrequencyDays.isAcceptableOrUnknown(
          data['reminder_frequency_days']!,
          _reminderFrequencyDaysMeta,
        ),
      );
    }
    if (data.containsKey('snooze_hours')) {
      context.handle(
        _snoozeHoursMeta,
        snoozeHours.isAcceptableOrUnknown(
          data['snooze_hours']!,
          _snoozeHoursMeta,
        ),
      );
    }
    if (data.containsKey('next_reminder_at')) {
      context.handle(
        _nextReminderAtMeta,
        nextReminderAt.isAcceptableOrUnknown(
          data['next_reminder_at']!,
          _nextReminderAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeProfileEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeProfileEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      plateNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_number'],
      ),
      initialOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}initial_odometer_km'],
      )!,
      initialReadingAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}initial_reading_at'],
      )!,
      currentConfirmedOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_confirmed_odometer_km'],
      )!,
      lastConfirmedOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_confirmed_odometer_km'],
      )!,
      lastCheckpointAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checkpoint_at'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      reminderFrequencyDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_frequency_days'],
      )!,
      snoozeHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_hours'],
      )!,
      nextReminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_reminder_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BikeProfilesTable createAlias(String alias) {
    return $BikeProfilesTable(attachedDatabase, alias);
  }
}

class BikeProfileEntry extends DataClass
    implements Insertable<BikeProfileEntry> {
  final int id;
  final String name;
  final String? plateNumber;

  /// Initial baseline odometer reading configured during first setup (km).
  /// Never assumed to be 0.
  final double initialOdometerKm;

  /// Timestamp of the initial odometer baseline reading.
  final DateTime initialReadingAt;

  /// Authoritative current confirmed odometer reading (km).
  final double currentConfirmedOdometerKm;

  /// Previously confirmed odometer reading (km) prior to the most recent
  /// checkpoint (equals [initialOdometerKm] on initial setup).
  final double lastConfirmedOdometerKm;

  /// Timestamp of the most recent confirmed odometer checkpoint.
  final DateTime lastCheckpointAt;

  /// Whether local odometer reminders are enabled.
  final bool reminderEnabled;

  /// Local hour (0..23) for scheduled odometer reminders.
  final int reminderHour;

  /// Local minute (0..59) for scheduled odometer reminders.
  final int reminderMinute;

  /// Reminder interval in days (default: 7 for weekly).
  final int reminderFrequencyDays;

  /// Snooze duration in hours when the user defers a reminder.
  final int snoozeHours;

  /// Next scheduled local reminder date/time (null if reminders disabled).
  final DateTime? nextReminderAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BikeProfileEntry({
    required this.id,
    required this.name,
    this.plateNumber,
    required this.initialOdometerKm,
    required this.initialReadingAt,
    required this.currentConfirmedOdometerKm,
    required this.lastConfirmedOdometerKm,
    required this.lastCheckpointAt,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.reminderFrequencyDays,
    required this.snoozeHours,
    this.nextReminderAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || plateNumber != null) {
      map['plate_number'] = Variable<String>(plateNumber);
    }
    map['initial_odometer_km'] = Variable<double>(initialOdometerKm);
    map['initial_reading_at'] = Variable<DateTime>(initialReadingAt);
    map['current_confirmed_odometer_km'] = Variable<double>(
      currentConfirmedOdometerKm,
    );
    map['last_confirmed_odometer_km'] = Variable<double>(
      lastConfirmedOdometerKm,
    );
    map['last_checkpoint_at'] = Variable<DateTime>(lastCheckpointAt);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['reminder_frequency_days'] = Variable<int>(reminderFrequencyDays);
    map['snooze_hours'] = Variable<int>(snoozeHours);
    if (!nullToAbsent || nextReminderAt != null) {
      map['next_reminder_at'] = Variable<DateTime>(nextReminderAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BikeProfilesCompanion toCompanion(bool nullToAbsent) {
    return BikeProfilesCompanion(
      id: Value(id),
      name: Value(name),
      plateNumber: plateNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(plateNumber),
      initialOdometerKm: Value(initialOdometerKm),
      initialReadingAt: Value(initialReadingAt),
      currentConfirmedOdometerKm: Value(currentConfirmedOdometerKm),
      lastConfirmedOdometerKm: Value(lastConfirmedOdometerKm),
      lastCheckpointAt: Value(lastCheckpointAt),
      reminderEnabled: Value(reminderEnabled),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      reminderFrequencyDays: Value(reminderFrequencyDays),
      snoozeHours: Value(snoozeHours),
      nextReminderAt: nextReminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReminderAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BikeProfileEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeProfileEntry(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      plateNumber: serializer.fromJson<String?>(json['plateNumber']),
      initialOdometerKm: serializer.fromJson<double>(json['initialOdometerKm']),
      initialReadingAt: serializer.fromJson<DateTime>(json['initialReadingAt']),
      currentConfirmedOdometerKm: serializer.fromJson<double>(
        json['currentConfirmedOdometerKm'],
      ),
      lastConfirmedOdometerKm: serializer.fromJson<double>(
        json['lastConfirmedOdometerKm'],
      ),
      lastCheckpointAt: serializer.fromJson<DateTime>(json['lastCheckpointAt']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      reminderFrequencyDays: serializer.fromJson<int>(
        json['reminderFrequencyDays'],
      ),
      snoozeHours: serializer.fromJson<int>(json['snoozeHours']),
      nextReminderAt: serializer.fromJson<DateTime?>(json['nextReminderAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'plateNumber': serializer.toJson<String?>(plateNumber),
      'initialOdometerKm': serializer.toJson<double>(initialOdometerKm),
      'initialReadingAt': serializer.toJson<DateTime>(initialReadingAt),
      'currentConfirmedOdometerKm': serializer.toJson<double>(
        currentConfirmedOdometerKm,
      ),
      'lastConfirmedOdometerKm': serializer.toJson<double>(
        lastConfirmedOdometerKm,
      ),
      'lastCheckpointAt': serializer.toJson<DateTime>(lastCheckpointAt),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'reminderFrequencyDays': serializer.toJson<int>(reminderFrequencyDays),
      'snoozeHours': serializer.toJson<int>(snoozeHours),
      'nextReminderAt': serializer.toJson<DateTime?>(nextReminderAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BikeProfileEntry copyWith({
    int? id,
    String? name,
    Value<String?> plateNumber = const Value.absent(),
    double? initialOdometerKm,
    DateTime? initialReadingAt,
    double? currentConfirmedOdometerKm,
    double? lastConfirmedOdometerKm,
    DateTime? lastCheckpointAt,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? reminderFrequencyDays,
    int? snoozeHours,
    Value<DateTime?> nextReminderAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BikeProfileEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    plateNumber: plateNumber.present ? plateNumber.value : this.plateNumber,
    initialOdometerKm: initialOdometerKm ?? this.initialOdometerKm,
    initialReadingAt: initialReadingAt ?? this.initialReadingAt,
    currentConfirmedOdometerKm:
        currentConfirmedOdometerKm ?? this.currentConfirmedOdometerKm,
    lastConfirmedOdometerKm:
        lastConfirmedOdometerKm ?? this.lastConfirmedOdometerKm,
    lastCheckpointAt: lastCheckpointAt ?? this.lastCheckpointAt,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    reminderFrequencyDays: reminderFrequencyDays ?? this.reminderFrequencyDays,
    snoozeHours: snoozeHours ?? this.snoozeHours,
    nextReminderAt: nextReminderAt.present
        ? nextReminderAt.value
        : this.nextReminderAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BikeProfileEntry copyWithCompanion(BikeProfilesCompanion data) {
    return BikeProfileEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      plateNumber: data.plateNumber.present
          ? data.plateNumber.value
          : this.plateNumber,
      initialOdometerKm: data.initialOdometerKm.present
          ? data.initialOdometerKm.value
          : this.initialOdometerKm,
      initialReadingAt: data.initialReadingAt.present
          ? data.initialReadingAt.value
          : this.initialReadingAt,
      currentConfirmedOdometerKm: data.currentConfirmedOdometerKm.present
          ? data.currentConfirmedOdometerKm.value
          : this.currentConfirmedOdometerKm,
      lastConfirmedOdometerKm: data.lastConfirmedOdometerKm.present
          ? data.lastConfirmedOdometerKm.value
          : this.lastConfirmedOdometerKm,
      lastCheckpointAt: data.lastCheckpointAt.present
          ? data.lastCheckpointAt.value
          : this.lastCheckpointAt,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      reminderFrequencyDays: data.reminderFrequencyDays.present
          ? data.reminderFrequencyDays.value
          : this.reminderFrequencyDays,
      snoozeHours: data.snoozeHours.present
          ? data.snoozeHours.value
          : this.snoozeHours,
      nextReminderAt: data.nextReminderAt.present
          ? data.nextReminderAt.value
          : this.nextReminderAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeProfileEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('initialOdometerKm: $initialOdometerKm, ')
          ..write('initialReadingAt: $initialReadingAt, ')
          ..write('currentConfirmedOdometerKm: $currentConfirmedOdometerKm, ')
          ..write('lastConfirmedOdometerKm: $lastConfirmedOdometerKm, ')
          ..write('lastCheckpointAt: $lastCheckpointAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('snoozeHours: $snoozeHours, ')
          ..write('nextReminderAt: $nextReminderAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    plateNumber,
    initialOdometerKm,
    initialReadingAt,
    currentConfirmedOdometerKm,
    lastConfirmedOdometerKm,
    lastCheckpointAt,
    reminderEnabled,
    reminderHour,
    reminderMinute,
    reminderFrequencyDays,
    snoozeHours,
    nextReminderAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeProfileEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.plateNumber == this.plateNumber &&
          other.initialOdometerKm == this.initialOdometerKm &&
          other.initialReadingAt == this.initialReadingAt &&
          other.currentConfirmedOdometerKm == this.currentConfirmedOdometerKm &&
          other.lastConfirmedOdometerKm == this.lastConfirmedOdometerKm &&
          other.lastCheckpointAt == this.lastCheckpointAt &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.reminderFrequencyDays == this.reminderFrequencyDays &&
          other.snoozeHours == this.snoozeHours &&
          other.nextReminderAt == this.nextReminderAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BikeProfilesCompanion extends UpdateCompanion<BikeProfileEntry> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> plateNumber;
  final Value<double> initialOdometerKm;
  final Value<DateTime> initialReadingAt;
  final Value<double> currentConfirmedOdometerKm;
  final Value<double> lastConfirmedOdometerKm;
  final Value<DateTime> lastCheckpointAt;
  final Value<bool> reminderEnabled;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<int> reminderFrequencyDays;
  final Value<int> snoozeHours;
  final Value<DateTime?> nextReminderAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BikeProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.initialOdometerKm = const Value.absent(),
    this.initialReadingAt = const Value.absent(),
    this.currentConfirmedOdometerKm = const Value.absent(),
    this.lastConfirmedOdometerKm = const Value.absent(),
    this.lastCheckpointAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.snoozeHours = const Value.absent(),
    this.nextReminderAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BikeProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.plateNumber = const Value.absent(),
    required double initialOdometerKm,
    required DateTime initialReadingAt,
    required double currentConfirmedOdometerKm,
    required double lastConfirmedOdometerKm,
    required DateTime lastCheckpointAt,
    this.reminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.snoozeHours = const Value.absent(),
    this.nextReminderAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : initialOdometerKm = Value(initialOdometerKm),
       initialReadingAt = Value(initialReadingAt),
       currentConfirmedOdometerKm = Value(currentConfirmedOdometerKm),
       lastConfirmedOdometerKm = Value(lastConfirmedOdometerKm),
       lastCheckpointAt = Value(lastCheckpointAt);
  static Insertable<BikeProfileEntry> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? plateNumber,
    Expression<double>? initialOdometerKm,
    Expression<DateTime>? initialReadingAt,
    Expression<double>? currentConfirmedOdometerKm,
    Expression<double>? lastConfirmedOdometerKm,
    Expression<DateTime>? lastCheckpointAt,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<int>? reminderFrequencyDays,
    Expression<int>? snoozeHours,
    Expression<DateTime>? nextReminderAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (plateNumber != null) 'plate_number': plateNumber,
      if (initialOdometerKm != null) 'initial_odometer_km': initialOdometerKm,
      if (initialReadingAt != null) 'initial_reading_at': initialReadingAt,
      if (currentConfirmedOdometerKm != null)
        'current_confirmed_odometer_km': currentConfirmedOdometerKm,
      if (lastConfirmedOdometerKm != null)
        'last_confirmed_odometer_km': lastConfirmedOdometerKm,
      if (lastCheckpointAt != null) 'last_checkpoint_at': lastCheckpointAt,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (reminderFrequencyDays != null)
        'reminder_frequency_days': reminderFrequencyDays,
      if (snoozeHours != null) 'snooze_hours': snoozeHours,
      if (nextReminderAt != null) 'next_reminder_at': nextReminderAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BikeProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? plateNumber,
    Value<double>? initialOdometerKm,
    Value<DateTime>? initialReadingAt,
    Value<double>? currentConfirmedOdometerKm,
    Value<double>? lastConfirmedOdometerKm,
    Value<DateTime>? lastCheckpointAt,
    Value<bool>? reminderEnabled,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<int>? reminderFrequencyDays,
    Value<int>? snoozeHours,
    Value<DateTime?>? nextReminderAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BikeProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      plateNumber: plateNumber ?? this.plateNumber,
      initialOdometerKm: initialOdometerKm ?? this.initialOdometerKm,
      initialReadingAt: initialReadingAt ?? this.initialReadingAt,
      currentConfirmedOdometerKm:
          currentConfirmedOdometerKm ?? this.currentConfirmedOdometerKm,
      lastConfirmedOdometerKm:
          lastConfirmedOdometerKm ?? this.lastConfirmedOdometerKm,
      lastCheckpointAt: lastCheckpointAt ?? this.lastCheckpointAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderFrequencyDays:
          reminderFrequencyDays ?? this.reminderFrequencyDays,
      snoozeHours: snoozeHours ?? this.snoozeHours,
      nextReminderAt: nextReminderAt ?? this.nextReminderAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (plateNumber.present) {
      map['plate_number'] = Variable<String>(plateNumber.value);
    }
    if (initialOdometerKm.present) {
      map['initial_odometer_km'] = Variable<double>(initialOdometerKm.value);
    }
    if (initialReadingAt.present) {
      map['initial_reading_at'] = Variable<DateTime>(initialReadingAt.value);
    }
    if (currentConfirmedOdometerKm.present) {
      map['current_confirmed_odometer_km'] = Variable<double>(
        currentConfirmedOdometerKm.value,
      );
    }
    if (lastConfirmedOdometerKm.present) {
      map['last_confirmed_odometer_km'] = Variable<double>(
        lastConfirmedOdometerKm.value,
      );
    }
    if (lastCheckpointAt.present) {
      map['last_checkpoint_at'] = Variable<DateTime>(lastCheckpointAt.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (reminderFrequencyDays.present) {
      map['reminder_frequency_days'] = Variable<int>(
        reminderFrequencyDays.value,
      );
    }
    if (snoozeHours.present) {
      map['snooze_hours'] = Variable<int>(snoozeHours.value);
    }
    if (nextReminderAt.present) {
      map['next_reminder_at'] = Variable<DateTime>(nextReminderAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikeProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('initialOdometerKm: $initialOdometerKm, ')
          ..write('initialReadingAt: $initialReadingAt, ')
          ..write('currentConfirmedOdometerKm: $currentConfirmedOdometerKm, ')
          ..write('lastConfirmedOdometerKm: $lastConfirmedOdometerKm, ')
          ..write('lastCheckpointAt: $lastCheckpointAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('snoozeHours: $snoozeHours, ')
          ..write('nextReminderAt: $nextReminderAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BikeOdometerCheckpointsTable extends BikeOdometerCheckpoints
    with TableInfo<$BikeOdometerCheckpointsTable, BikeOdometerCheckpointEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikeOdometerCheckpointsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<int> bikeId = GeneratedColumn<int>(
    'bike_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bike_profiles (id)',
    ),
  );
  static const VerificationMeta _previousReadingKmMeta = const VerificationMeta(
    'previousReadingKm',
  );
  @override
  late final GeneratedColumn<double> previousReadingKm =
      GeneratedColumn<double>(
        'previous_reading_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _newReadingKmMeta = const VerificationMeta(
    'newReadingKm',
  );
  @override
  late final GeneratedColumn<double> newReadingKm = GeneratedColumn<double>(
    'new_reading_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceDeltaKmMeta = const VerificationMeta(
    'distanceDeltaKm',
  );
  @override
  late final GeneratedColumn<double> distanceDeltaKm = GeneratedColumn<double>(
    'distance_delta_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingAtMeta = const VerificationMeta(
    'readingAt',
  );
  @override
  late final GeneratedColumn<DateTime> readingAt = GeneratedColumn<DateTime>(
    'reading_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dedupKeyMeta = const VerificationMeta(
    'dedupKey',
  );
  @override
  late final GeneratedColumn<String> dedupKey = GeneratedColumn<String>(
    'dedup_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bikeId,
    previousReadingKm,
    newReadingKm,
    distanceDeltaKm,
    readingAt,
    source,
    dedupKey,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bike_odometer_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<BikeOdometerCheckpointEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bike_id')) {
      context.handle(
        _bikeIdMeta,
        bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('previous_reading_km')) {
      context.handle(
        _previousReadingKmMeta,
        previousReadingKm.isAcceptableOrUnknown(
          data['previous_reading_km']!,
          _previousReadingKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousReadingKmMeta);
    }
    if (data.containsKey('new_reading_km')) {
      context.handle(
        _newReadingKmMeta,
        newReadingKm.isAcceptableOrUnknown(
          data['new_reading_km']!,
          _newReadingKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newReadingKmMeta);
    }
    if (data.containsKey('distance_delta_km')) {
      context.handle(
        _distanceDeltaKmMeta,
        distanceDeltaKm.isAcceptableOrUnknown(
          data['distance_delta_km']!,
          _distanceDeltaKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceDeltaKmMeta);
    }
    if (data.containsKey('reading_at')) {
      context.handle(
        _readingAtMeta,
        readingAt.isAcceptableOrUnknown(data['reading_at']!, _readingAtMeta),
      );
    } else if (isInserting) {
      context.missing(_readingAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('dedup_key')) {
      context.handle(
        _dedupKeyMeta,
        dedupKey.isAcceptableOrUnknown(data['dedup_key']!, _dedupKeyMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeOdometerCheckpointEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeOdometerCheckpointEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bikeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bike_id'],
      )!,
      previousReadingKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_reading_km'],
      )!,
      newReadingKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_reading_km'],
      )!,
      distanceDeltaKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_delta_km'],
      )!,
      readingAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reading_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      dedupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_key'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BikeOdometerCheckpointsTable createAlias(String alias) {
    return $BikeOdometerCheckpointsTable(attachedDatabase, alias);
  }
}

class BikeOdometerCheckpointEntry extends DataClass
    implements Insertable<BikeOdometerCheckpointEntry> {
  final int id;
  final int bikeId;

  /// Confirmed odometer reading before this checkpoint (km).
  final double previousReadingKm;

  /// Confirmed odometer reading recorded by this checkpoint (km).
  final double newReadingKm;

  /// Authoritative distance travelled since the previous checkpoint (km).
  /// For normal checkpoints: `newReadingKm - previousReadingKm`.
  final double distanceDeltaKm;

  /// Local timestamp when the reading was confirmed.
  final DateTime readingAt;

  /// Origin of this checkpoint:
  /// `initial_setup`, `weekly_manual`, `month_end_manual`,
  /// `manual_calibration`, `correction_mistake`, `odometer_replacement`,
  /// `odometer_rollover`, or `dashboard_change`.
  final String source;

  /// Optional unique key preventing duplicate checkpoint insertions.
  final String? dedupKey;
  final String? note;
  final DateTime createdAt;
  const BikeOdometerCheckpointEntry({
    required this.id,
    required this.bikeId,
    required this.previousReadingKm,
    required this.newReadingKm,
    required this.distanceDeltaKm,
    required this.readingAt,
    required this.source,
    this.dedupKey,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bike_id'] = Variable<int>(bikeId);
    map['previous_reading_km'] = Variable<double>(previousReadingKm);
    map['new_reading_km'] = Variable<double>(newReadingKm);
    map['distance_delta_km'] = Variable<double>(distanceDeltaKm);
    map['reading_at'] = Variable<DateTime>(readingAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || dedupKey != null) {
      map['dedup_key'] = Variable<String>(dedupKey);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BikeOdometerCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return BikeOdometerCheckpointsCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      previousReadingKm: Value(previousReadingKm),
      newReadingKm: Value(newReadingKm),
      distanceDeltaKm: Value(distanceDeltaKm),
      readingAt: Value(readingAt),
      source: Value(source),
      dedupKey: dedupKey == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupKey),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BikeOdometerCheckpointEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeOdometerCheckpointEntry(
      id: serializer.fromJson<int>(json['id']),
      bikeId: serializer.fromJson<int>(json['bikeId']),
      previousReadingKm: serializer.fromJson<double>(json['previousReadingKm']),
      newReadingKm: serializer.fromJson<double>(json['newReadingKm']),
      distanceDeltaKm: serializer.fromJson<double>(json['distanceDeltaKm']),
      readingAt: serializer.fromJson<DateTime>(json['readingAt']),
      source: serializer.fromJson<String>(json['source']),
      dedupKey: serializer.fromJson<String?>(json['dedupKey']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bikeId': serializer.toJson<int>(bikeId),
      'previousReadingKm': serializer.toJson<double>(previousReadingKm),
      'newReadingKm': serializer.toJson<double>(newReadingKm),
      'distanceDeltaKm': serializer.toJson<double>(distanceDeltaKm),
      'readingAt': serializer.toJson<DateTime>(readingAt),
      'source': serializer.toJson<String>(source),
      'dedupKey': serializer.toJson<String?>(dedupKey),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BikeOdometerCheckpointEntry copyWith({
    int? id,
    int? bikeId,
    double? previousReadingKm,
    double? newReadingKm,
    double? distanceDeltaKm,
    DateTime? readingAt,
    String? source,
    Value<String?> dedupKey = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => BikeOdometerCheckpointEntry(
    id: id ?? this.id,
    bikeId: bikeId ?? this.bikeId,
    previousReadingKm: previousReadingKm ?? this.previousReadingKm,
    newReadingKm: newReadingKm ?? this.newReadingKm,
    distanceDeltaKm: distanceDeltaKm ?? this.distanceDeltaKm,
    readingAt: readingAt ?? this.readingAt,
    source: source ?? this.source,
    dedupKey: dedupKey.present ? dedupKey.value : this.dedupKey,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BikeOdometerCheckpointEntry copyWithCompanion(
    BikeOdometerCheckpointsCompanion data,
  ) {
    return BikeOdometerCheckpointEntry(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      previousReadingKm: data.previousReadingKm.present
          ? data.previousReadingKm.value
          : this.previousReadingKm,
      newReadingKm: data.newReadingKm.present
          ? data.newReadingKm.value
          : this.newReadingKm,
      distanceDeltaKm: data.distanceDeltaKm.present
          ? data.distanceDeltaKm.value
          : this.distanceDeltaKm,
      readingAt: data.readingAt.present ? data.readingAt.value : this.readingAt,
      source: data.source.present ? data.source.value : this.source,
      dedupKey: data.dedupKey.present ? data.dedupKey.value : this.dedupKey,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeOdometerCheckpointEntry(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('previousReadingKm: $previousReadingKm, ')
          ..write('newReadingKm: $newReadingKm, ')
          ..write('distanceDeltaKm: $distanceDeltaKm, ')
          ..write('readingAt: $readingAt, ')
          ..write('source: $source, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bikeId,
    previousReadingKm,
    newReadingKm,
    distanceDeltaKm,
    readingAt,
    source,
    dedupKey,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeOdometerCheckpointEntry &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.previousReadingKm == this.previousReadingKm &&
          other.newReadingKm == this.newReadingKm &&
          other.distanceDeltaKm == this.distanceDeltaKm &&
          other.readingAt == this.readingAt &&
          other.source == this.source &&
          other.dedupKey == this.dedupKey &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BikeOdometerCheckpointsCompanion
    extends UpdateCompanion<BikeOdometerCheckpointEntry> {
  final Value<int> id;
  final Value<int> bikeId;
  final Value<double> previousReadingKm;
  final Value<double> newReadingKm;
  final Value<double> distanceDeltaKm;
  final Value<DateTime> readingAt;
  final Value<String> source;
  final Value<String?> dedupKey;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const BikeOdometerCheckpointsCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.previousReadingKm = const Value.absent(),
    this.newReadingKm = const Value.absent(),
    this.distanceDeltaKm = const Value.absent(),
    this.readingAt = const Value.absent(),
    this.source = const Value.absent(),
    this.dedupKey = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BikeOdometerCheckpointsCompanion.insert({
    this.id = const Value.absent(),
    required int bikeId,
    required double previousReadingKm,
    required double newReadingKm,
    required double distanceDeltaKm,
    required DateTime readingAt,
    required String source,
    this.dedupKey = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : bikeId = Value(bikeId),
       previousReadingKm = Value(previousReadingKm),
       newReadingKm = Value(newReadingKm),
       distanceDeltaKm = Value(distanceDeltaKm),
       readingAt = Value(readingAt),
       source = Value(source);
  static Insertable<BikeOdometerCheckpointEntry> custom({
    Expression<int>? id,
    Expression<int>? bikeId,
    Expression<double>? previousReadingKm,
    Expression<double>? newReadingKm,
    Expression<double>? distanceDeltaKm,
    Expression<DateTime>? readingAt,
    Expression<String>? source,
    Expression<String>? dedupKey,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (previousReadingKm != null) 'previous_reading_km': previousReadingKm,
      if (newReadingKm != null) 'new_reading_km': newReadingKm,
      if (distanceDeltaKm != null) 'distance_delta_km': distanceDeltaKm,
      if (readingAt != null) 'reading_at': readingAt,
      if (source != null) 'source': source,
      if (dedupKey != null) 'dedup_key': dedupKey,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BikeOdometerCheckpointsCompanion copyWith({
    Value<int>? id,
    Value<int>? bikeId,
    Value<double>? previousReadingKm,
    Value<double>? newReadingKm,
    Value<double>? distanceDeltaKm,
    Value<DateTime>? readingAt,
    Value<String>? source,
    Value<String?>? dedupKey,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return BikeOdometerCheckpointsCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      previousReadingKm: previousReadingKm ?? this.previousReadingKm,
      newReadingKm: newReadingKm ?? this.newReadingKm,
      distanceDeltaKm: distanceDeltaKm ?? this.distanceDeltaKm,
      readingAt: readingAt ?? this.readingAt,
      source: source ?? this.source,
      dedupKey: dedupKey ?? this.dedupKey,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<int>(bikeId.value);
    }
    if (previousReadingKm.present) {
      map['previous_reading_km'] = Variable<double>(previousReadingKm.value);
    }
    if (newReadingKm.present) {
      map['new_reading_km'] = Variable<double>(newReadingKm.value);
    }
    if (distanceDeltaKm.present) {
      map['distance_delta_km'] = Variable<double>(distanceDeltaKm.value);
    }
    if (readingAt.present) {
      map['reading_at'] = Variable<DateTime>(readingAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (dedupKey.present) {
      map['dedup_key'] = Variable<String>(dedupKey.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikeOdometerCheckpointsCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('previousReadingKm: $previousReadingKm, ')
          ..write('newReadingKm: $newReadingKm, ')
          ..write('distanceDeltaKm: $distanceDeltaKm, ')
          ..write('readingAt: $readingAt, ')
          ..write('source: $source, ')
          ..write('dedupKey: $dedupKey, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BikeGpsRidesTable extends BikeGpsRides
    with TableInfo<$BikeGpsRidesTable, BikeGpsRideEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikeGpsRidesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<int> bikeId = GeneratedColumn<int>(
    'bike_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bike_profiles (id)',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointCountMeta = const VerificationMeta(
    'pointCount',
  );
  @override
  late final GeneratedColumn<int> pointCount = GeneratedColumn<int>(
    'point_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bikeId,
    startedAt,
    endedAt,
    distanceKm,
    durationSeconds,
    pointCount,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bike_gps_rides';
  @override
  VerificationContext validateIntegrity(
    Insertable<BikeGpsRideEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bike_id')) {
      context.handle(
        _bikeIdMeta,
        bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceKmMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('point_count')) {
      context.handle(
        _pointCountMeta,
        pointCount.isAcceptableOrUnknown(data['point_count']!, _pointCountMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeGpsRideEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeGpsRideEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bikeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bike_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      pointCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}point_count'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BikeGpsRidesTable createAlias(String alias) {
    return $BikeGpsRidesTable(attachedDatabase, alias);
  }
}

class BikeGpsRideEntry extends DataClass
    implements Insertable<BikeGpsRideEntry> {
  final int id;
  final int bikeId;
  final DateTime startedAt;
  final DateTime endedAt;

  /// GPS-measured ride distance in kilometers (>= 0).
  final double distanceKm;

  /// Total tracked ride duration in seconds (>= 0).
  final int durationSeconds;

  /// Number of accepted GPS location samples in this session.
  final int pointCount;
  final String? note;
  final DateTime createdAt;
  const BikeGpsRideEntry({
    required this.id,
    required this.bikeId,
    required this.startedAt,
    required this.endedAt,
    required this.distanceKm,
    required this.durationSeconds,
    required this.pointCount,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bike_id'] = Variable<int>(bikeId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['ended_at'] = Variable<DateTime>(endedAt);
    map['distance_km'] = Variable<double>(distanceKm);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['point_count'] = Variable<int>(pointCount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BikeGpsRidesCompanion toCompanion(bool nullToAbsent) {
    return BikeGpsRidesCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      distanceKm: Value(distanceKm),
      durationSeconds: Value(durationSeconds),
      pointCount: Value(pointCount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BikeGpsRideEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeGpsRideEntry(
      id: serializer.fromJson<int>(json['id']),
      bikeId: serializer.fromJson<int>(json['bikeId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      pointCount: serializer.fromJson<int>(json['pointCount']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bikeId': serializer.toJson<int>(bikeId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime>(endedAt),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'pointCount': serializer.toJson<int>(pointCount),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BikeGpsRideEntry copyWith({
    int? id,
    int? bikeId,
    DateTime? startedAt,
    DateTime? endedAt,
    double? distanceKm,
    int? durationSeconds,
    int? pointCount,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => BikeGpsRideEntry(
    id: id ?? this.id,
    bikeId: bikeId ?? this.bikeId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    distanceKm: distanceKm ?? this.distanceKm,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    pointCount: pointCount ?? this.pointCount,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BikeGpsRideEntry copyWithCompanion(BikeGpsRidesCompanion data) {
    return BikeGpsRideEntry(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      pointCount: data.pointCount.present
          ? data.pointCount.value
          : this.pointCount,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeGpsRideEntry(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('pointCount: $pointCount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bikeId,
    startedAt,
    endedAt,
    distanceKm,
    durationSeconds,
    pointCount,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeGpsRideEntry &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.distanceKm == this.distanceKm &&
          other.durationSeconds == this.durationSeconds &&
          other.pointCount == this.pointCount &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BikeGpsRidesCompanion extends UpdateCompanion<BikeGpsRideEntry> {
  final Value<int> id;
  final Value<int> bikeId;
  final Value<DateTime> startedAt;
  final Value<DateTime> endedAt;
  final Value<double> distanceKm;
  final Value<int> durationSeconds;
  final Value<int> pointCount;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const BikeGpsRidesCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.pointCount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BikeGpsRidesCompanion.insert({
    this.id = const Value.absent(),
    required int bikeId,
    required DateTime startedAt,
    required DateTime endedAt,
    required double distanceKm,
    required int durationSeconds,
    this.pointCount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : bikeId = Value(bikeId),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       distanceKm = Value(distanceKm),
       durationSeconds = Value(durationSeconds);
  static Insertable<BikeGpsRideEntry> custom({
    Expression<int>? id,
    Expression<int>? bikeId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? distanceKm,
    Expression<int>? durationSeconds,
    Expression<int>? pointCount,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (pointCount != null) 'point_count': pointCount,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BikeGpsRidesCompanion copyWith({
    Value<int>? id,
    Value<int>? bikeId,
    Value<DateTime>? startedAt,
    Value<DateTime>? endedAt,
    Value<double>? distanceKm,
    Value<int>? durationSeconds,
    Value<int>? pointCount,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return BikeGpsRidesCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceKm: distanceKm ?? this.distanceKm,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      pointCount: pointCount ?? this.pointCount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<int>(bikeId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (pointCount.present) {
      map['point_count'] = Variable<int>(pointCount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikeGpsRidesCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('pointCount: $pointCount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BikeMaintenanceSchedulesTable extends BikeMaintenanceSchedules
    with
        TableInfo<
          $BikeMaintenanceSchedulesTable,
          BikeMaintenanceScheduleEntry
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikeMaintenanceSchedulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<int> bikeId = GeneratedColumn<int>(
    'bike_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bike_profiles (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalKmMeta = const VerificationMeta(
    'intervalKm',
  );
  @override
  late final GeneratedColumn<double> intervalKm = GeneratedColumn<double>(
    'interval_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warningBeforeKmMeta = const VerificationMeta(
    'warningBeforeKm',
  );
  @override
  late final GeneratedColumn<double> warningBeforeKm = GeneratedColumn<double>(
    'warning_before_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(200.0),
  );
  static const VerificationMeta _warningBeforeDaysMeta = const VerificationMeta(
    'warningBeforeDays',
  );
  @override
  late final GeneratedColumn<int> warningBeforeDays = GeneratedColumn<int>(
    'warning_before_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _lastServiceOdometerKmMeta =
      const VerificationMeta('lastServiceOdometerKm');
  @override
  late final GeneratedColumn<double> lastServiceOdometerKm =
      GeneratedColumn<double>(
        'last_service_odometer_km',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastServiceAtMeta = const VerificationMeta(
    'lastServiceAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastServiceAt =
      GeneratedColumn<DateTime>(
        'last_service_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextDueOdometerKmMeta = const VerificationMeta(
    'nextDueOdometerKm',
  );
  @override
  late final GeneratedColumn<double> nextDueOdometerKm =
      GeneratedColumn<double>(
        'next_due_odometer_km',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedStatusMeta = const VerificationMeta(
    'cachedStatus',
  );
  @override
  late final GeneratedColumn<String> cachedStatus = GeneratedColumn<String>(
    'cached_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ok'),
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastNotifiedStatusMeta =
      const VerificationMeta('lastNotifiedStatus');
  @override
  late final GeneratedColumn<String> lastNotifiedStatus =
      GeneratedColumn<String>(
        'last_notified_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastNotifiedAtMeta = const VerificationMeta(
    'lastNotifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastNotifiedAt =
      GeneratedColumn<DateTime>(
        'last_notified_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bikeId,
    title,
    intervalKm,
    intervalDays,
    warningBeforeKm,
    warningBeforeDays,
    lastServiceOdometerKm,
    lastServiceAt,
    nextDueOdometerKm,
    nextDueAt,
    cachedStatus,
    reminderEnabled,
    lastNotifiedStatus,
    lastNotifiedAt,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bike_maintenance_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<BikeMaintenanceScheduleEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bike_id')) {
      context.handle(
        _bikeIdMeta,
        bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('interval_km')) {
      context.handle(
        _intervalKmMeta,
        intervalKm.isAcceptableOrUnknown(data['interval_km']!, _intervalKmMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('warning_before_km')) {
      context.handle(
        _warningBeforeKmMeta,
        warningBeforeKm.isAcceptableOrUnknown(
          data['warning_before_km']!,
          _warningBeforeKmMeta,
        ),
      );
    }
    if (data.containsKey('warning_before_days')) {
      context.handle(
        _warningBeforeDaysMeta,
        warningBeforeDays.isAcceptableOrUnknown(
          data['warning_before_days']!,
          _warningBeforeDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_service_odometer_km')) {
      context.handle(
        _lastServiceOdometerKmMeta,
        lastServiceOdometerKm.isAcceptableOrUnknown(
          data['last_service_odometer_km']!,
          _lastServiceOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('last_service_at')) {
      context.handle(
        _lastServiceAtMeta,
        lastServiceAt.isAcceptableOrUnknown(
          data['last_service_at']!,
          _lastServiceAtMeta,
        ),
      );
    }
    if (data.containsKey('next_due_odometer_km')) {
      context.handle(
        _nextDueOdometerKmMeta,
        nextDueOdometerKm.isAcceptableOrUnknown(
          data['next_due_odometer_km']!,
          _nextDueOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    }
    if (data.containsKey('cached_status')) {
      context.handle(
        _cachedStatusMeta,
        cachedStatus.isAcceptableOrUnknown(
          data['cached_status']!,
          _cachedStatusMeta,
        ),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('last_notified_status')) {
      context.handle(
        _lastNotifiedStatusMeta,
        lastNotifiedStatus.isAcceptableOrUnknown(
          data['last_notified_status']!,
          _lastNotifiedStatusMeta,
        ),
      );
    }
    if (data.containsKey('last_notified_at')) {
      context.handle(
        _lastNotifiedAtMeta,
        lastNotifiedAt.isAcceptableOrUnknown(
          data['last_notified_at']!,
          _lastNotifiedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeMaintenanceScheduleEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeMaintenanceScheduleEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bikeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bike_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      intervalKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_km'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      warningBeforeKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}warning_before_km'],
      )!,
      warningBeforeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warning_before_days'],
      )!,
      lastServiceOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_service_odometer_km'],
      ),
      lastServiceAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_service_at'],
      ),
      nextDueOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}next_due_odometer_km'],
      ),
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      ),
      cachedStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cached_status'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      lastNotifiedStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_notified_status'],
      ),
      lastNotifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_notified_at'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BikeMaintenanceSchedulesTable createAlias(String alias) {
    return $BikeMaintenanceSchedulesTable(attachedDatabase, alias);
  }
}

class BikeMaintenanceScheduleEntry extends DataClass
    implements Insertable<BikeMaintenanceScheduleEntry> {
  final int id;
  final int bikeId;
  final String title;

  /// Service interval in kilometers (nullable if time-only).
  final double? intervalKm;

  /// Service interval in calendar days (nullable if distance-only).
  final int? intervalDays;

  /// Distance threshold before due odometer to show upcoming state (km).
  final double warningBeforeKm;

  /// Days before due date to show upcoming state.
  final int warningBeforeDays;

  /// Authoritative odometer reading when this item was last serviced (km).
  final double? lastServiceOdometerKm;

  /// Date when this item was last serviced.
  final DateTime? lastServiceAt;

  /// Calculated next service due odometer (lastServiceOdometerKm + intervalKm).
  final double? nextDueOdometerKm;

  /// Calculated next service due date (lastServiceAt + intervalDays).
  final DateTime? nextDueAt;

  /// Cached authoritative status: `ok`, `upcoming`, `due`, or `overdue`.
  final String cachedStatus;
  final bool reminderEnabled;

  /// Last status for which a reminder was scheduled/sent to prevent duplicates.
  final String? lastNotifiedStatus;
  final DateTime? lastNotifiedAt;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BikeMaintenanceScheduleEntry({
    required this.id,
    required this.bikeId,
    required this.title,
    this.intervalKm,
    this.intervalDays,
    required this.warningBeforeKm,
    required this.warningBeforeDays,
    this.lastServiceOdometerKm,
    this.lastServiceAt,
    this.nextDueOdometerKm,
    this.nextDueAt,
    required this.cachedStatus,
    required this.reminderEnabled,
    this.lastNotifiedStatus,
    this.lastNotifiedAt,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bike_id'] = Variable<int>(bikeId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || intervalKm != null) {
      map['interval_km'] = Variable<double>(intervalKm);
    }
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    map['warning_before_km'] = Variable<double>(warningBeforeKm);
    map['warning_before_days'] = Variable<int>(warningBeforeDays);
    if (!nullToAbsent || lastServiceOdometerKm != null) {
      map['last_service_odometer_km'] = Variable<double>(lastServiceOdometerKm);
    }
    if (!nullToAbsent || lastServiceAt != null) {
      map['last_service_at'] = Variable<DateTime>(lastServiceAt);
    }
    if (!nullToAbsent || nextDueOdometerKm != null) {
      map['next_due_odometer_km'] = Variable<double>(nextDueOdometerKm);
    }
    if (!nullToAbsent || nextDueAt != null) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt);
    }
    map['cached_status'] = Variable<String>(cachedStatus);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    if (!nullToAbsent || lastNotifiedStatus != null) {
      map['last_notified_status'] = Variable<String>(lastNotifiedStatus);
    }
    if (!nullToAbsent || lastNotifiedAt != null) {
      map['last_notified_at'] = Variable<DateTime>(lastNotifiedAt);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BikeMaintenanceSchedulesCompanion toCompanion(bool nullToAbsent) {
    return BikeMaintenanceSchedulesCompanion(
      id: Value(id),
      bikeId: Value(bikeId),
      title: Value(title),
      intervalKm: intervalKm == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalKm),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      warningBeforeKm: Value(warningBeforeKm),
      warningBeforeDays: Value(warningBeforeDays),
      lastServiceOdometerKm: lastServiceOdometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServiceOdometerKm),
      lastServiceAt: lastServiceAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServiceAt),
      nextDueOdometerKm: nextDueOdometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueOdometerKm),
      nextDueAt: nextDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueAt),
      cachedStatus: Value(cachedStatus),
      reminderEnabled: Value(reminderEnabled),
      lastNotifiedStatus: lastNotifiedStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotifiedStatus),
      lastNotifiedAt: lastNotifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotifiedAt),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BikeMaintenanceScheduleEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeMaintenanceScheduleEntry(
      id: serializer.fromJson<int>(json['id']),
      bikeId: serializer.fromJson<int>(json['bikeId']),
      title: serializer.fromJson<String>(json['title']),
      intervalKm: serializer.fromJson<double?>(json['intervalKm']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      warningBeforeKm: serializer.fromJson<double>(json['warningBeforeKm']),
      warningBeforeDays: serializer.fromJson<int>(json['warningBeforeDays']),
      lastServiceOdometerKm: serializer.fromJson<double?>(
        json['lastServiceOdometerKm'],
      ),
      lastServiceAt: serializer.fromJson<DateTime?>(json['lastServiceAt']),
      nextDueOdometerKm: serializer.fromJson<double?>(
        json['nextDueOdometerKm'],
      ),
      nextDueAt: serializer.fromJson<DateTime?>(json['nextDueAt']),
      cachedStatus: serializer.fromJson<String>(json['cachedStatus']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      lastNotifiedStatus: serializer.fromJson<String?>(
        json['lastNotifiedStatus'],
      ),
      lastNotifiedAt: serializer.fromJson<DateTime?>(json['lastNotifiedAt']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bikeId': serializer.toJson<int>(bikeId),
      'title': serializer.toJson<String>(title),
      'intervalKm': serializer.toJson<double?>(intervalKm),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'warningBeforeKm': serializer.toJson<double>(warningBeforeKm),
      'warningBeforeDays': serializer.toJson<int>(warningBeforeDays),
      'lastServiceOdometerKm': serializer.toJson<double?>(
        lastServiceOdometerKm,
      ),
      'lastServiceAt': serializer.toJson<DateTime?>(lastServiceAt),
      'nextDueOdometerKm': serializer.toJson<double?>(nextDueOdometerKm),
      'nextDueAt': serializer.toJson<DateTime?>(nextDueAt),
      'cachedStatus': serializer.toJson<String>(cachedStatus),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'lastNotifiedStatus': serializer.toJson<String?>(lastNotifiedStatus),
      'lastNotifiedAt': serializer.toJson<DateTime?>(lastNotifiedAt),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BikeMaintenanceScheduleEntry copyWith({
    int? id,
    int? bikeId,
    String? title,
    Value<double?> intervalKm = const Value.absent(),
    Value<int?> intervalDays = const Value.absent(),
    double? warningBeforeKm,
    int? warningBeforeDays,
    Value<double?> lastServiceOdometerKm = const Value.absent(),
    Value<DateTime?> lastServiceAt = const Value.absent(),
    Value<double?> nextDueOdometerKm = const Value.absent(),
    Value<DateTime?> nextDueAt = const Value.absent(),
    String? cachedStatus,
    bool? reminderEnabled,
    Value<String?> lastNotifiedStatus = const Value.absent(),
    Value<DateTime?> lastNotifiedAt = const Value.absent(),
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BikeMaintenanceScheduleEntry(
    id: id ?? this.id,
    bikeId: bikeId ?? this.bikeId,
    title: title ?? this.title,
    intervalKm: intervalKm.present ? intervalKm.value : this.intervalKm,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    warningBeforeKm: warningBeforeKm ?? this.warningBeforeKm,
    warningBeforeDays: warningBeforeDays ?? this.warningBeforeDays,
    lastServiceOdometerKm: lastServiceOdometerKm.present
        ? lastServiceOdometerKm.value
        : this.lastServiceOdometerKm,
    lastServiceAt: lastServiceAt.present
        ? lastServiceAt.value
        : this.lastServiceAt,
    nextDueOdometerKm: nextDueOdometerKm.present
        ? nextDueOdometerKm.value
        : this.nextDueOdometerKm,
    nextDueAt: nextDueAt.present ? nextDueAt.value : this.nextDueAt,
    cachedStatus: cachedStatus ?? this.cachedStatus,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    lastNotifiedStatus: lastNotifiedStatus.present
        ? lastNotifiedStatus.value
        : this.lastNotifiedStatus,
    lastNotifiedAt: lastNotifiedAt.present
        ? lastNotifiedAt.value
        : this.lastNotifiedAt,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BikeMaintenanceScheduleEntry copyWithCompanion(
    BikeMaintenanceSchedulesCompanion data,
  ) {
    return BikeMaintenanceScheduleEntry(
      id: data.id.present ? data.id.value : this.id,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      title: data.title.present ? data.title.value : this.title,
      intervalKm: data.intervalKm.present
          ? data.intervalKm.value
          : this.intervalKm,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      warningBeforeKm: data.warningBeforeKm.present
          ? data.warningBeforeKm.value
          : this.warningBeforeKm,
      warningBeforeDays: data.warningBeforeDays.present
          ? data.warningBeforeDays.value
          : this.warningBeforeDays,
      lastServiceOdometerKm: data.lastServiceOdometerKm.present
          ? data.lastServiceOdometerKm.value
          : this.lastServiceOdometerKm,
      lastServiceAt: data.lastServiceAt.present
          ? data.lastServiceAt.value
          : this.lastServiceAt,
      nextDueOdometerKm: data.nextDueOdometerKm.present
          ? data.nextDueOdometerKm.value
          : this.nextDueOdometerKm,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      cachedStatus: data.cachedStatus.present
          ? data.cachedStatus.value
          : this.cachedStatus,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      lastNotifiedStatus: data.lastNotifiedStatus.present
          ? data.lastNotifiedStatus.value
          : this.lastNotifiedStatus,
      lastNotifiedAt: data.lastNotifiedAt.present
          ? data.lastNotifiedAt.value
          : this.lastNotifiedAt,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeMaintenanceScheduleEntry(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('title: $title, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('warningBeforeKm: $warningBeforeKm, ')
          ..write('warningBeforeDays: $warningBeforeDays, ')
          ..write('lastServiceOdometerKm: $lastServiceOdometerKm, ')
          ..write('lastServiceAt: $lastServiceAt, ')
          ..write('nextDueOdometerKm: $nextDueOdometerKm, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('cachedStatus: $cachedStatus, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('lastNotifiedStatus: $lastNotifiedStatus, ')
          ..write('lastNotifiedAt: $lastNotifiedAt, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bikeId,
    title,
    intervalKm,
    intervalDays,
    warningBeforeKm,
    warningBeforeDays,
    lastServiceOdometerKm,
    lastServiceAt,
    nextDueOdometerKm,
    nextDueAt,
    cachedStatus,
    reminderEnabled,
    lastNotifiedStatus,
    lastNotifiedAt,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeMaintenanceScheduleEntry &&
          other.id == this.id &&
          other.bikeId == this.bikeId &&
          other.title == this.title &&
          other.intervalKm == this.intervalKm &&
          other.intervalDays == this.intervalDays &&
          other.warningBeforeKm == this.warningBeforeKm &&
          other.warningBeforeDays == this.warningBeforeDays &&
          other.lastServiceOdometerKm == this.lastServiceOdometerKm &&
          other.lastServiceAt == this.lastServiceAt &&
          other.nextDueOdometerKm == this.nextDueOdometerKm &&
          other.nextDueAt == this.nextDueAt &&
          other.cachedStatus == this.cachedStatus &&
          other.reminderEnabled == this.reminderEnabled &&
          other.lastNotifiedStatus == this.lastNotifiedStatus &&
          other.lastNotifiedAt == this.lastNotifiedAt &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BikeMaintenanceSchedulesCompanion
    extends UpdateCompanion<BikeMaintenanceScheduleEntry> {
  final Value<int> id;
  final Value<int> bikeId;
  final Value<String> title;
  final Value<double?> intervalKm;
  final Value<int?> intervalDays;
  final Value<double> warningBeforeKm;
  final Value<int> warningBeforeDays;
  final Value<double?> lastServiceOdometerKm;
  final Value<DateTime?> lastServiceAt;
  final Value<double?> nextDueOdometerKm;
  final Value<DateTime?> nextDueAt;
  final Value<String> cachedStatus;
  final Value<bool> reminderEnabled;
  final Value<String?> lastNotifiedStatus;
  final Value<DateTime?> lastNotifiedAt;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BikeMaintenanceSchedulesCompanion({
    this.id = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.title = const Value.absent(),
    this.intervalKm = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.warningBeforeKm = const Value.absent(),
    this.warningBeforeDays = const Value.absent(),
    this.lastServiceOdometerKm = const Value.absent(),
    this.lastServiceAt = const Value.absent(),
    this.nextDueOdometerKm = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.cachedStatus = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.lastNotifiedStatus = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BikeMaintenanceSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int bikeId,
    required String title,
    this.intervalKm = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.warningBeforeKm = const Value.absent(),
    this.warningBeforeDays = const Value.absent(),
    this.lastServiceOdometerKm = const Value.absent(),
    this.lastServiceAt = const Value.absent(),
    this.nextDueOdometerKm = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.cachedStatus = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.lastNotifiedStatus = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : bikeId = Value(bikeId),
       title = Value(title);
  static Insertable<BikeMaintenanceScheduleEntry> custom({
    Expression<int>? id,
    Expression<int>? bikeId,
    Expression<String>? title,
    Expression<double>? intervalKm,
    Expression<int>? intervalDays,
    Expression<double>? warningBeforeKm,
    Expression<int>? warningBeforeDays,
    Expression<double>? lastServiceOdometerKm,
    Expression<DateTime>? lastServiceAt,
    Expression<double>? nextDueOdometerKm,
    Expression<DateTime>? nextDueAt,
    Expression<String>? cachedStatus,
    Expression<bool>? reminderEnabled,
    Expression<String>? lastNotifiedStatus,
    Expression<DateTime>? lastNotifiedAt,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bikeId != null) 'bike_id': bikeId,
      if (title != null) 'title': title,
      if (intervalKm != null) 'interval_km': intervalKm,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (warningBeforeKm != null) 'warning_before_km': warningBeforeKm,
      if (warningBeforeDays != null) 'warning_before_days': warningBeforeDays,
      if (lastServiceOdometerKm != null)
        'last_service_odometer_km': lastServiceOdometerKm,
      if (lastServiceAt != null) 'last_service_at': lastServiceAt,
      if (nextDueOdometerKm != null) 'next_due_odometer_km': nextDueOdometerKm,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (cachedStatus != null) 'cached_status': cachedStatus,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (lastNotifiedStatus != null)
        'last_notified_status': lastNotifiedStatus,
      if (lastNotifiedAt != null) 'last_notified_at': lastNotifiedAt,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BikeMaintenanceSchedulesCompanion copyWith({
    Value<int>? id,
    Value<int>? bikeId,
    Value<String>? title,
    Value<double?>? intervalKm,
    Value<int?>? intervalDays,
    Value<double>? warningBeforeKm,
    Value<int>? warningBeforeDays,
    Value<double?>? lastServiceOdometerKm,
    Value<DateTime?>? lastServiceAt,
    Value<double?>? nextDueOdometerKm,
    Value<DateTime?>? nextDueAt,
    Value<String>? cachedStatus,
    Value<bool>? reminderEnabled,
    Value<String?>? lastNotifiedStatus,
    Value<DateTime?>? lastNotifiedAt,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BikeMaintenanceSchedulesCompanion(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      title: title ?? this.title,
      intervalKm: intervalKm ?? this.intervalKm,
      intervalDays: intervalDays ?? this.intervalDays,
      warningBeforeKm: warningBeforeKm ?? this.warningBeforeKm,
      warningBeforeDays: warningBeforeDays ?? this.warningBeforeDays,
      lastServiceOdometerKm:
          lastServiceOdometerKm ?? this.lastServiceOdometerKm,
      lastServiceAt: lastServiceAt ?? this.lastServiceAt,
      nextDueOdometerKm: nextDueOdometerKm ?? this.nextDueOdometerKm,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      cachedStatus: cachedStatus ?? this.cachedStatus,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      lastNotifiedStatus: lastNotifiedStatus ?? this.lastNotifiedStatus,
      lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<int>(bikeId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (intervalKm.present) {
      map['interval_km'] = Variable<double>(intervalKm.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (warningBeforeKm.present) {
      map['warning_before_km'] = Variable<double>(warningBeforeKm.value);
    }
    if (warningBeforeDays.present) {
      map['warning_before_days'] = Variable<int>(warningBeforeDays.value);
    }
    if (lastServiceOdometerKm.present) {
      map['last_service_odometer_km'] = Variable<double>(
        lastServiceOdometerKm.value,
      );
    }
    if (lastServiceAt.present) {
      map['last_service_at'] = Variable<DateTime>(lastServiceAt.value);
    }
    if (nextDueOdometerKm.present) {
      map['next_due_odometer_km'] = Variable<double>(nextDueOdometerKm.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (cachedStatus.present) {
      map['cached_status'] = Variable<String>(cachedStatus.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (lastNotifiedStatus.present) {
      map['last_notified_status'] = Variable<String>(lastNotifiedStatus.value);
    }
    if (lastNotifiedAt.present) {
      map['last_notified_at'] = Variable<DateTime>(lastNotifiedAt.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikeMaintenanceSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('bikeId: $bikeId, ')
          ..write('title: $title, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('warningBeforeKm: $warningBeforeKm, ')
          ..write('warningBeforeDays: $warningBeforeDays, ')
          ..write('lastServiceOdometerKm: $lastServiceOdometerKm, ')
          ..write('lastServiceAt: $lastServiceAt, ')
          ..write('nextDueOdometerKm: $nextDueOdometerKm, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('cachedStatus: $cachedStatus, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('lastNotifiedStatus: $lastNotifiedStatus, ')
          ..write('lastNotifiedAt: $lastNotifiedAt, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BikeMaintenanceLogsTable extends BikeMaintenanceLogs
    with TableInfo<$BikeMaintenanceLogsTable, BikeMaintenanceLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BikeMaintenanceLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bike_maintenance_schedules (id)',
    ),
  );
  static const VerificationMeta _bikeIdMeta = const VerificationMeta('bikeId');
  @override
  late final GeneratedColumn<int> bikeId = GeneratedColumn<int>(
    'bike_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bike_profiles (id)',
    ),
  );
  static const VerificationMeta _serviceOdometerKmMeta = const VerificationMeta(
    'serviceOdometerKm',
  );
  @override
  late final GeneratedColumn<double> serviceOdometerKm =
      GeneratedColumn<double>(
        'service_odometer_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _serviceDateMeta = const VerificationMeta(
    'serviceDate',
  );
  @override
  late final GeneratedColumn<DateTime> serviceDate = GeneratedColumn<DateTime>(
    'service_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costAmountMeta = const VerificationMeta(
    'costAmount',
  );
  @override
  late final GeneratedColumn<int> costAmount = GeneratedColumn<int>(
    'cost_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scheduleId,
    bikeId,
    serviceOdometerKm,
    serviceDate,
    costAmount,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bike_maintenance_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BikeMaintenanceLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('bike_id')) {
      context.handle(
        _bikeIdMeta,
        bikeId.isAcceptableOrUnknown(data['bike_id']!, _bikeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bikeIdMeta);
    }
    if (data.containsKey('service_odometer_km')) {
      context.handle(
        _serviceOdometerKmMeta,
        serviceOdometerKm.isAcceptableOrUnknown(
          data['service_odometer_km']!,
          _serviceOdometerKmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceOdometerKmMeta);
    }
    if (data.containsKey('service_date')) {
      context.handle(
        _serviceDateMeta,
        serviceDate.isAcceptableOrUnknown(
          data['service_date']!,
          _serviceDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceDateMeta);
    }
    if (data.containsKey('cost_amount')) {
      context.handle(
        _costAmountMeta,
        costAmount.isAcceptableOrUnknown(data['cost_amount']!, _costAmountMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BikeMaintenanceLogEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BikeMaintenanceLogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_id'],
      )!,
      bikeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bike_id'],
      )!,
      serviceOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}service_odometer_km'],
      )!,
      serviceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}service_date'],
      )!,
      costAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_amount'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BikeMaintenanceLogsTable createAlias(String alias) {
    return $BikeMaintenanceLogsTable(attachedDatabase, alias);
  }
}

class BikeMaintenanceLogEntry extends DataClass
    implements Insertable<BikeMaintenanceLogEntry> {
  final int id;
  final int scheduleId;
  final int bikeId;

  /// Actual odometer reading at service completion (km).
  final double serviceOdometerKm;
  final DateTime serviceDate;

  /// Optional informational cost memo (Rupiah). Never alters financial ledger.
  final int? costAmount;
  final String? note;
  final DateTime createdAt;
  const BikeMaintenanceLogEntry({
    required this.id,
    required this.scheduleId,
    required this.bikeId,
    required this.serviceOdometerKm,
    required this.serviceDate,
    this.costAmount,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['schedule_id'] = Variable<int>(scheduleId);
    map['bike_id'] = Variable<int>(bikeId);
    map['service_odometer_km'] = Variable<double>(serviceOdometerKm);
    map['service_date'] = Variable<DateTime>(serviceDate);
    if (!nullToAbsent || costAmount != null) {
      map['cost_amount'] = Variable<int>(costAmount);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BikeMaintenanceLogsCompanion toCompanion(bool nullToAbsent) {
    return BikeMaintenanceLogsCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      bikeId: Value(bikeId),
      serviceOdometerKm: Value(serviceOdometerKm),
      serviceDate: Value(serviceDate),
      costAmount: costAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(costAmount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BikeMaintenanceLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BikeMaintenanceLogEntry(
      id: serializer.fromJson<int>(json['id']),
      scheduleId: serializer.fromJson<int>(json['scheduleId']),
      bikeId: serializer.fromJson<int>(json['bikeId']),
      serviceOdometerKm: serializer.fromJson<double>(json['serviceOdometerKm']),
      serviceDate: serializer.fromJson<DateTime>(json['serviceDate']),
      costAmount: serializer.fromJson<int?>(json['costAmount']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scheduleId': serializer.toJson<int>(scheduleId),
      'bikeId': serializer.toJson<int>(bikeId),
      'serviceOdometerKm': serializer.toJson<double>(serviceOdometerKm),
      'serviceDate': serializer.toJson<DateTime>(serviceDate),
      'costAmount': serializer.toJson<int?>(costAmount),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BikeMaintenanceLogEntry copyWith({
    int? id,
    int? scheduleId,
    int? bikeId,
    double? serviceOdometerKm,
    DateTime? serviceDate,
    Value<int?> costAmount = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => BikeMaintenanceLogEntry(
    id: id ?? this.id,
    scheduleId: scheduleId ?? this.scheduleId,
    bikeId: bikeId ?? this.bikeId,
    serviceOdometerKm: serviceOdometerKm ?? this.serviceOdometerKm,
    serviceDate: serviceDate ?? this.serviceDate,
    costAmount: costAmount.present ? costAmount.value : this.costAmount,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BikeMaintenanceLogEntry copyWithCompanion(BikeMaintenanceLogsCompanion data) {
    return BikeMaintenanceLogEntry(
      id: data.id.present ? data.id.value : this.id,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      bikeId: data.bikeId.present ? data.bikeId.value : this.bikeId,
      serviceOdometerKm: data.serviceOdometerKm.present
          ? data.serviceOdometerKm.value
          : this.serviceOdometerKm,
      serviceDate: data.serviceDate.present
          ? data.serviceDate.value
          : this.serviceDate,
      costAmount: data.costAmount.present
          ? data.costAmount.value
          : this.costAmount,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BikeMaintenanceLogEntry(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('bikeId: $bikeId, ')
          ..write('serviceOdometerKm: $serviceOdometerKm, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('costAmount: $costAmount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scheduleId,
    bikeId,
    serviceOdometerKm,
    serviceDate,
    costAmount,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BikeMaintenanceLogEntry &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.bikeId == this.bikeId &&
          other.serviceOdometerKm == this.serviceOdometerKm &&
          other.serviceDate == this.serviceDate &&
          other.costAmount == this.costAmount &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BikeMaintenanceLogsCompanion
    extends UpdateCompanion<BikeMaintenanceLogEntry> {
  final Value<int> id;
  final Value<int> scheduleId;
  final Value<int> bikeId;
  final Value<double> serviceOdometerKm;
  final Value<DateTime> serviceDate;
  final Value<int?> costAmount;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const BikeMaintenanceLogsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.bikeId = const Value.absent(),
    this.serviceOdometerKm = const Value.absent(),
    this.serviceDate = const Value.absent(),
    this.costAmount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BikeMaintenanceLogsCompanion.insert({
    this.id = const Value.absent(),
    required int scheduleId,
    required int bikeId,
    required double serviceOdometerKm,
    required DateTime serviceDate,
    this.costAmount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : scheduleId = Value(scheduleId),
       bikeId = Value(bikeId),
       serviceOdometerKm = Value(serviceOdometerKm),
       serviceDate = Value(serviceDate);
  static Insertable<BikeMaintenanceLogEntry> custom({
    Expression<int>? id,
    Expression<int>? scheduleId,
    Expression<int>? bikeId,
    Expression<double>? serviceOdometerKm,
    Expression<DateTime>? serviceDate,
    Expression<int>? costAmount,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (bikeId != null) 'bike_id': bikeId,
      if (serviceOdometerKm != null) 'service_odometer_km': serviceOdometerKm,
      if (serviceDate != null) 'service_date': serviceDate,
      if (costAmount != null) 'cost_amount': costAmount,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BikeMaintenanceLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? scheduleId,
    Value<int>? bikeId,
    Value<double>? serviceOdometerKm,
    Value<DateTime>? serviceDate,
    Value<int?>? costAmount,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return BikeMaintenanceLogsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      bikeId: bikeId ?? this.bikeId,
      serviceOdometerKm: serviceOdometerKm ?? this.serviceOdometerKm,
      serviceDate: serviceDate ?? this.serviceDate,
      costAmount: costAmount ?? this.costAmount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (bikeId.present) {
      map['bike_id'] = Variable<int>(bikeId.value);
    }
    if (serviceOdometerKm.present) {
      map['service_odometer_km'] = Variable<double>(serviceOdometerKm.value);
    }
    if (serviceDate.present) {
      map['service_date'] = Variable<DateTime>(serviceDate.value);
    }
    if (costAmount.present) {
      map['cost_amount'] = Variable<int>(costAmount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BikeMaintenanceLogsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('bikeId: $bikeId, ')
          ..write('serviceOdometerKm: $serviceOdometerKm, ')
          ..write('serviceDate: $serviceDate, ')
          ..write('costAmount: $costAmount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WalletsTable wallets = $WalletsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $SavingsGoalsTable savingsGoals = $SavingsGoalsTable(this);
  late final $TransfersTable transfers = $TransfersTable(this);
  late final $MikaMemoriesTable mikaMemories = $MikaMemoriesTable(this);
  late final $MikaConversationsTable mikaConversations =
      $MikaConversationsTable(this);
  late final $MikaConversationMessagesTable mikaConversationMessages =
      $MikaConversationMessagesTable(this);
  late final $AppNotificationsTable appNotifications = $AppNotificationsTable(
    this,
  );
  late final $AppProfilesTable appProfiles = $AppProfilesTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $LoanRepaymentsTable loanRepayments = $LoanRepaymentsTable(this);
  late final $SavingsMovementsTable savingsMovements = $SavingsMovementsTable(
    this,
  );
  late final $SavingsIncomeReminderEventsTable savingsIncomeReminderEvents =
      $SavingsIncomeReminderEventsTable(this);
  late final $ExpLedgerTable expLedger = $ExpLedgerTable(this);
  late final $MonthlyIncomeExpBucketsTable monthlyIncomeExpBuckets =
      $MonthlyIncomeExpBucketsTable(this);
  late final $DemonCourtBadgeUnlocksTable demonCourtBadgeUnlocks =
      $DemonCourtBadgeUnlocksTable(this);
  late final $DemonCourtBackfillRunsTable demonCourtBackfillRuns =
      $DemonCourtBackfillRunsTable(this);
  late final $DemonCourtQuestRecordsTable demonCourtQuestRecords =
      $DemonCourtQuestRecordsTable(this);
  late final $DemonCourtAchievementsTable demonCourtAchievements =
      $DemonCourtAchievementsTable(this);
  late final $DemonCourtStreakDaysTable demonCourtStreakDays =
      $DemonCourtStreakDaysTable(this);
  late final $DemonCourtStreakStateTable demonCourtStreakState =
      $DemonCourtStreakStateTable(this);
  late final $DemonCourtProfileCosmeticsTable demonCourtProfileCosmetics =
      $DemonCourtProfileCosmeticsTable(this);
  late final $BikeProfilesTable bikeProfiles = $BikeProfilesTable(this);
  late final $BikeOdometerCheckpointsTable bikeOdometerCheckpoints =
      $BikeOdometerCheckpointsTable(this);
  late final $BikeGpsRidesTable bikeGpsRides = $BikeGpsRidesTable(this);
  late final $BikeMaintenanceSchedulesTable bikeMaintenanceSchedules =
      $BikeMaintenanceSchedulesTable(this);
  late final $BikeMaintenanceLogsTable bikeMaintenanceLogs =
      $BikeMaintenanceLogsTable(this);
  late final Index idxTransactionsDate = Index(
    'idx_transactions_date',
    'CREATE INDEX idx_transactions_date ON transactions (transaction_date)',
  );
  late final Index idxTransactionsWallet = Index(
    'idx_transactions_wallet',
    'CREATE INDEX idx_transactions_wallet ON transactions (wallet_id)',
  );
  late final Index idxTransactionsTypeCategoryDate = Index(
    'idx_transactions_type_category_date',
    'CREATE INDEX idx_transactions_type_category_date ON transactions (type, category, transaction_date)',
  );
  late final Index idxTransactionsRewardMonth = Index(
    'idx_transactions_reward_month',
    'CREATE INDEX idx_transactions_reward_month ON transactions (type, reward_month)',
  );
  late final Index idxBudgetsMonth = Index(
    'idx_budgets_month',
    'CREATE INDEX idx_budgets_month ON budgets (budget_month)',
  );
  late final Index idxTransfersDate = Index(
    'idx_transfers_date',
    'CREATE INDEX idx_transfers_date ON transfers (transfer_date)',
  );
  late final Index idxTransfersSource = Index(
    'idx_transfers_source',
    'CREATE INDEX idx_transfers_source ON transfers (source_wallet_id)',
  );
  late final Index idxTransfersDestination = Index(
    'idx_transfers_destination',
    'CREATE INDEX idx_transfers_destination ON transfers (destination_wallet_id)',
  );
  late final Index idxTransfersKind = Index(
    'idx_transfers_kind',
    'CREATE INDEX idx_transfers_kind ON transfers (kind)',
  );
  late final Index idxTransfersSavingsGoal = Index(
    'idx_transfers_savings_goal',
    'CREATE INDEX idx_transfers_savings_goal ON transfers (savings_goal_id)',
  );
  late final Index idxNotificationsCreated = Index(
    'idx_notifications_created',
    'CREATE INDEX idx_notifications_created ON app_notifications (created_at)',
  );
  late final Index idxNotificationsDedup = Index(
    'idx_notifications_dedup',
    'CREATE INDEX idx_notifications_dedup ON app_notifications (deduplication_key)',
  );
  late final Index idxLoansDate = Index(
    'idx_loans_date',
    'CREATE INDEX idx_loans_date ON loans (loan_date)',
  );
  late final Index idxLoansWallet = Index(
    'idx_loans_wallet',
    'CREATE INDEX idx_loans_wallet ON loans (source_wallet_id)',
  );
  late final Index idxLoansDueDate = Index(
    'idx_loans_due_date',
    'CREATE INDEX idx_loans_due_date ON loans (due_date)',
  );
  late final Index idxLoanRepaymentsLoan = Index(
    'idx_loan_repayments_loan',
    'CREATE INDEX idx_loan_repayments_loan ON loan_repayments (loan_id)',
  );
  late final Index idxLoanRepaymentsWallet = Index(
    'idx_loan_repayments_wallet',
    'CREATE INDEX idx_loan_repayments_wallet ON loan_repayments (destination_wallet_id)',
  );
  late final Index idxLoanRepaymentsDate = Index(
    'idx_loan_repayments_date',
    'CREATE INDEX idx_loan_repayments_date ON loan_repayments (repayment_date)',
  );
  late final Index idxSavingsGoalsWallet = Index(
    'idx_savings_goals_wallet',
    'CREATE INDEX idx_savings_goals_wallet ON savings_goals (funding_wallet_id)',
  );
  late final Index idxSavingsGoalsArchived = Index(
    'idx_savings_goals_archived',
    'CREATE INDEX idx_savings_goals_archived ON savings_goals (is_archived)',
  );
  late final Index idxSavingsGoalsDeleted = Index(
    'idx_savings_goals_deleted',
    'CREATE INDEX idx_savings_goals_deleted ON savings_goals (is_deleted)',
  );
  late final Index idxSavingsMovementsGoal = Index(
    'idx_savings_movements_goal',
    'CREATE INDEX idx_savings_movements_goal ON savings_movements (goal_id)',
  );
  late final Index idxSavingsMovementsWallet = Index(
    'idx_savings_movements_wallet',
    'CREATE INDEX idx_savings_movements_wallet ON savings_movements (wallet_id)',
  );
  late final Index idxSavingsMovementsDate = Index(
    'idx_savings_movements_date',
    'CREATE INDEX idx_savings_movements_date ON savings_movements (movement_date)',
  );
  late final Index idxSavingsMovementsIncome = Index(
    'idx_savings_movements_income',
    'CREATE INDEX idx_savings_movements_income ON savings_movements (linked_income_transaction_id)',
  );
  late final Index idxSavingsMovementsTransfer = Index(
    'idx_savings_movements_transfer',
    'CREATE INDEX idx_savings_movements_transfer ON savings_movements (transfer_id)',
  );
  late final Index idxSavingsIncomeRemindersTx = Index(
    'idx_savings_income_reminders_tx',
    'CREATE INDEX idx_savings_income_reminders_tx ON savings_income_reminder_events (income_transaction_id)',
  );
  late final Index idxExpLedgerCreated = Index(
    'idx_exp_ledger_created',
    'CREATE INDEX idx_exp_ledger_created ON exp_ledger (created_at)',
  );
  late final Index idxExpLedgerMonth = Index(
    'idx_exp_ledger_month',
    'CREATE INDEX idx_exp_ledger_month ON exp_ledger (reward_month)',
  );
  late final Index idxExpLedgerSource = Index(
    'idx_exp_ledger_source',
    'CREATE INDEX idx_exp_ledger_source ON exp_ledger (source_event_type, source_record_id)',
  );
  late final Index idxDcQuestsPeriod = Index(
    'idx_dc_quests_period',
    'CREATE INDEX idx_dc_quests_period ON demon_court_quest_records (period_type, period_key)',
  );
  late final Index idxDcQuestsCompleted = Index(
    'idx_dc_quests_completed',
    'CREATE INDEX idx_dc_quests_completed ON demon_court_quest_records (completed_at)',
  );
  late final Index idxDcAchievementsCategory = Index(
    'idx_dc_achievements_category',
    'CREATE INDEX idx_dc_achievements_category ON demon_court_achievements (category)',
  );
  late final Index idxBikeCheckpointsBike = Index(
    'idx_bike_checkpoints_bike',
    'CREATE INDEX idx_bike_checkpoints_bike ON bike_odometer_checkpoints (bike_id)',
  );
  late final Index idxBikeCheckpointsReadingAt = Index(
    'idx_bike_checkpoints_reading_at',
    'CREATE INDEX idx_bike_checkpoints_reading_at ON bike_odometer_checkpoints (reading_at)',
  );
  late final Index idxBikeCheckpointsSource = Index(
    'idx_bike_checkpoints_source',
    'CREATE INDEX idx_bike_checkpoints_source ON bike_odometer_checkpoints (source)',
  );
  late final Index idxBikeGpsRidesBike = Index(
    'idx_bike_gps_rides_bike',
    'CREATE INDEX idx_bike_gps_rides_bike ON bike_gps_rides (bike_id)',
  );
  late final Index idxBikeGpsRidesStartedAt = Index(
    'idx_bike_gps_rides_started_at',
    'CREATE INDEX idx_bike_gps_rides_started_at ON bike_gps_rides (started_at)',
  );
  late final Index idxBikeGpsRidesEndedAt = Index(
    'idx_bike_gps_rides_ended_at',
    'CREATE INDEX idx_bike_gps_rides_ended_at ON bike_gps_rides (ended_at)',
  );
  late final Index idxBikeMaintSchedulesBike = Index(
    'idx_bike_maint_schedules_bike',
    'CREATE INDEX idx_bike_maint_schedules_bike ON bike_maintenance_schedules (bike_id)',
  );
  late final Index idxBikeMaintSchedulesArchived = Index(
    'idx_bike_maint_schedules_archived',
    'CREATE INDEX idx_bike_maint_schedules_archived ON bike_maintenance_schedules (is_archived)',
  );
  late final Index idxBikeMaintLogsSchedule = Index(
    'idx_bike_maint_logs_schedule',
    'CREATE INDEX idx_bike_maint_logs_schedule ON bike_maintenance_logs (schedule_id)',
  );
  late final Index idxBikeMaintLogsBike = Index(
    'idx_bike_maint_logs_bike',
    'CREATE INDEX idx_bike_maint_logs_bike ON bike_maintenance_logs (bike_id)',
  );
  late final Index idxBikeMaintLogsDate = Index(
    'idx_bike_maint_logs_date',
    'CREATE INDEX idx_bike_maint_logs_date ON bike_maintenance_logs (service_date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    wallets,
    transactions,
    budgets,
    savingsGoals,
    transfers,
    mikaMemories,
    mikaConversations,
    mikaConversationMessages,
    appNotifications,
    appProfiles,
    loans,
    loanRepayments,
    savingsMovements,
    savingsIncomeReminderEvents,
    expLedger,
    monthlyIncomeExpBuckets,
    demonCourtBadgeUnlocks,
    demonCourtBackfillRuns,
    demonCourtQuestRecords,
    demonCourtAchievements,
    demonCourtStreakDays,
    demonCourtStreakState,
    demonCourtProfileCosmetics,
    bikeProfiles,
    bikeOdometerCheckpoints,
    bikeGpsRides,
    bikeMaintenanceSchedules,
    bikeMaintenanceLogs,
    idxTransactionsDate,
    idxTransactionsWallet,
    idxTransactionsTypeCategoryDate,
    idxTransactionsRewardMonth,
    idxBudgetsMonth,
    idxTransfersDate,
    idxTransfersSource,
    idxTransfersDestination,
    idxTransfersKind,
    idxTransfersSavingsGoal,
    idxNotificationsCreated,
    idxNotificationsDedup,
    idxLoansDate,
    idxLoansWallet,
    idxLoansDueDate,
    idxLoanRepaymentsLoan,
    idxLoanRepaymentsWallet,
    idxLoanRepaymentsDate,
    idxSavingsGoalsWallet,
    idxSavingsGoalsArchived,
    idxSavingsGoalsDeleted,
    idxSavingsMovementsGoal,
    idxSavingsMovementsWallet,
    idxSavingsMovementsDate,
    idxSavingsMovementsIncome,
    idxSavingsMovementsTransfer,
    idxSavingsIncomeRemindersTx,
    idxExpLedgerCreated,
    idxExpLedgerMonth,
    idxExpLedgerSource,
    idxDcQuestsPeriod,
    idxDcQuestsCompleted,
    idxDcAchievementsCategory,
    idxBikeCheckpointsBike,
    idxBikeCheckpointsReadingAt,
    idxBikeCheckpointsSource,
    idxBikeGpsRidesBike,
    idxBikeGpsRidesStartedAt,
    idxBikeGpsRidesEndedAt,
    idxBikeMaintSchedulesBike,
    idxBikeMaintSchedulesArchived,
    idxBikeMaintLogsSchedule,
    idxBikeMaintLogsBike,
    idxBikeMaintLogsDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'savings_goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transfers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transfers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mika_conversations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('mika_conversation_messages', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transfers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('savings_movements', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('savings_movements', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('savings_income_reminder_events', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'savings_movements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('savings_income_reminder_events', kind: UpdateKind.update),
      ],
    ),
  ]);
}

typedef $$WalletsTableCreateCompanionBuilder =
    WalletsCompanion Function({
      Value<int> id,
      required String name,
      required String type,
      Value<int> initialBalance,
      Value<bool> isArchived,
      Value<bool> isSavingsWallet,
      Value<DateTime> createdAt,
    });
typedef $$WalletsTableUpdateCompanionBuilder =
    WalletsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> type,
      Value<int> initialBalance,
      Value<bool> isArchived,
      Value<bool> isSavingsWallet,
      Value<DateTime> createdAt,
    });

final class $$WalletsTableReferences
    extends BaseReferences<_$AppDatabase, $WalletsTable, WalletEntry> {
  $$WalletsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<TransactionEntry>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'wallets__id__transactions__wallet_id',
  );

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.walletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavingsGoalsTable, List<SavingsGoalEntry>>
  _fundedSavingsGoalsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savingsGoals,
    aliasName: 'wallets__id__savings_goals__funding_wallet_id',
  );

  $$SavingsGoalsTableProcessedTableManager get fundedSavingsGoals {
    final manager = $$SavingsGoalsTableTableManager(
      $_db,
      $_db.savingsGoals,
    ).filter((f) => f.fundingWalletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fundedSavingsGoalsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransfersTable, List<TransferEntry>>
  _outgoingTransfersTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transfers,
    aliasName: 'wallets__id__transfers__source_wallet_id',
  );

  $$TransfersTableProcessedTableManager get outgoingTransfers {
    final manager = $$TransfersTableTableManager(
      $_db,
      $_db.transfers,
    ).filter((f) => f.sourceWalletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingTransfersTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransfersTable, List<TransferEntry>>
  _incomingTransfersTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transfers,
    aliasName: 'wallets__id__transfers__destination_wallet_id',
  );

  $$TransfersTableProcessedTableManager get incomingTransfers {
    final manager = $$TransfersTableTableManager($_db, $_db.transfers).filter(
      (f) => f.destinationWalletId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_incomingTransfersTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoansTable, List<LoanEntry>> _outgoingLoansTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.loans,
    aliasName: 'wallets__id__loans__source_wallet_id',
  );

  $$LoansTableProcessedTableManager get outgoingLoans {
    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.sourceWalletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingLoansTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoanRepaymentsTable, List<LoanRepaymentEntry>>
  _incomingLoanRepaymentsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.loanRepayments,
        aliasName: 'wallets__id__loan_repayments__destination_wallet_id',
      );

  $$LoanRepaymentsTableProcessedTableManager get incomingLoanRepayments {
    final manager = $$LoanRepaymentsTableTableManager($_db, $_db.loanRepayments)
        .filter(
          (f) => f.destinationWalletId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _incomingLoanRepaymentsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavingsMovementsTable, List<SavingsMovementEntry>>
  _savingsWalletMovementsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savingsMovements,
        aliasName: 'wallets__id__savings_movements__wallet_id',
      );

  $$SavingsMovementsTableProcessedTableManager get savingsWalletMovements {
    final manager = $$SavingsMovementsTableTableManager(
      $_db,
      $_db.savingsMovements,
    ).filter((f) => f.walletId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savingsWalletMovementsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WalletsTableFilterComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSavingsWallet => $composableBuilder(
    column: $table.isSavingsWallet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($$TransactionsTableFilterComposer f) f,
  ) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.walletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fundedSavingsGoals(
    Expression<bool> Function($$SavingsGoalsTableFilterComposer f) f,
  ) {
    final $$SavingsGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.fundingWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableFilterComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingTransfers(
    Expression<bool> Function($$TransfersTableFilterComposer f) f,
  ) {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.sourceWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingTransfers(
    Expression<bool> Function($$TransfersTableFilterComposer f) f,
  ) {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.destinationWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingLoans(
    Expression<bool> Function($$LoansTableFilterComposer f) f,
  ) {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.sourceWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingLoanRepayments(
    Expression<bool> Function($$LoanRepaymentsTableFilterComposer f) f,
  ) {
    final $$LoanRepaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRepayments,
      getReferencedColumn: (t) => t.destinationWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRepaymentsTableFilterComposer(
            $db: $db,
            $table: $db.loanRepayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savingsWalletMovements(
    Expression<bool> Function($$SavingsMovementsTableFilterComposer f) f,
  ) {
    final $$SavingsMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.walletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableFilterComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletsTableOrderingComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSavingsWallet => $composableBuilder(
    column: $table.isSavingsWallet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WalletsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WalletsTable> {
  $$WalletsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSavingsWallet => $composableBuilder(
    column: $table.isSavingsWallet,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.walletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fundedSavingsGoals<T extends Object>(
    Expression<T> Function($$SavingsGoalsTableAnnotationComposer a) f,
  ) {
    final $$SavingsGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.fundingWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingTransfers<T extends Object>(
    Expression<T> Function($$TransfersTableAnnotationComposer a) f,
  ) {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.sourceWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingTransfers<T extends Object>(
    Expression<T> Function($$TransfersTableAnnotationComposer a) f,
  ) {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.destinationWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingLoans<T extends Object>(
    Expression<T> Function($$LoansTableAnnotationComposer a) f,
  ) {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.sourceWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingLoanRepayments<T extends Object>(
    Expression<T> Function($$LoanRepaymentsTableAnnotationComposer a) f,
  ) {
    final $$LoanRepaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRepayments,
      getReferencedColumn: (t) => t.destinationWalletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRepaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.loanRepayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savingsWalletMovements<T extends Object>(
    Expression<T> Function($$SavingsMovementsTableAnnotationComposer a) f,
  ) {
    final $$SavingsMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.walletId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WalletsTable,
          WalletEntry,
          $$WalletsTableFilterComposer,
          $$WalletsTableOrderingComposer,
          $$WalletsTableAnnotationComposer,
          $$WalletsTableCreateCompanionBuilder,
          $$WalletsTableUpdateCompanionBuilder,
          (WalletEntry, $$WalletsTableReferences),
          WalletEntry,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool fundedSavingsGoals,
            bool outgoingTransfers,
            bool incomingTransfers,
            bool outgoingLoans,
            bool incomingLoanRepayments,
            bool savingsWalletMovements,
          })
        > {
  $$WalletsTableTableManager(_$AppDatabase db, $WalletsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WalletsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WalletsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WalletsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> initialBalance = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isSavingsWallet = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WalletsCompanion(
                id: id,
                name: name,
                type: type,
                initialBalance: initialBalance,
                isArchived: isArchived,
                isSavingsWallet: isSavingsWallet,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String type,
                Value<int> initialBalance = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isSavingsWallet = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WalletsCompanion.insert(
                id: id,
                name: name,
                type: type,
                initialBalance: initialBalance,
                isArchived: isArchived,
                isSavingsWallet: isSavingsWallet,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalletsTable, WalletEntry>(table),
                  $$WalletsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transactionsRefs = false,
                fundedSavingsGoals = false,
                outgoingTransfers = false,
                incomingTransfers = false,
                outgoingLoans = false,
                incomingLoanRepayments = false,
                savingsWalletMovements = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (fundedSavingsGoals) db.savingsGoals,
                    if (outgoingTransfers) db.transfers,
                    if (incomingTransfers) db.transfers,
                    if (outgoingLoans) db.loans,
                    if (incomingLoanRepayments) db.loanRepayments,
                    if (savingsWalletMovements) db.savingsMovements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          TransactionEntry,
                          $TransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'wallet_id',
                          typedResults: items,
                        ),
                      if (fundedSavingsGoals)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          SavingsGoalEntry,
                          $SavingsGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._fundedSavingsGoalsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).fundedSavingsGoals,
                          currentColumn: 'id',
                          referencedColumn: 'funding_wallet_id',
                          typedResults: items,
                        ),
                      if (outgoingTransfers)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          TransferEntry,
                          $TransfersTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._outgoingTransfersTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingTransfers,
                          currentColumn: 'id',
                          referencedColumn: 'source_wallet_id',
                          typedResults: items,
                        ),
                      if (incomingTransfers)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          TransferEntry,
                          $TransfersTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._incomingTransfersTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingTransfers,
                          currentColumn: 'id',
                          referencedColumn: 'destination_wallet_id',
                          typedResults: items,
                        ),
                      if (outgoingLoans)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          LoanEntry,
                          $LoansTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._outgoingLoansTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingLoans,
                          currentColumn: 'id',
                          referencedColumn: 'source_wallet_id',
                          typedResults: items,
                        ),
                      if (incomingLoanRepayments)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          LoanRepaymentEntry,
                          $LoanRepaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._incomingLoanRepaymentsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingLoanRepayments,
                          currentColumn: 'id',
                          referencedColumn: 'destination_wallet_id',
                          typedResults: items,
                        ),
                      if (savingsWalletMovements)
                        await $_getPrefetchedDataByColumns<
                          WalletEntry,
                          $WalletsTable,
                          SavingsMovementEntry,
                          $SavingsMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletsTableReferences
                              ._savingsWalletMovementsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsWalletMovements,
                          currentColumn: 'id',
                          referencedColumn: 'wallet_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WalletsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WalletsTable,
      WalletEntry,
      $$WalletsTableFilterComposer,
      $$WalletsTableOrderingComposer,
      $$WalletsTableAnnotationComposer,
      $$WalletsTableCreateCompanionBuilder,
      $$WalletsTableUpdateCompanionBuilder,
      (WalletEntry, $$WalletsTableReferences),
      WalletEntry,
      PrefetchHooks Function({
        bool transactionsRefs,
        bool fundedSavingsGoals,
        bool outgoingTransfers,
        bool incomingTransfers,
        bool outgoingLoans,
        bool incomingLoanRepayments,
        bool savingsWalletMovements,
      })
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      required String title,
      required int amount,
      required String type,
      required String category,
      required DateTime transactionDate,
      Value<String?> note,
      Value<int?> walletId,
      Value<DateTime> createdAt,
      Value<String?> rewardMonth,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> amount,
      Value<String> type,
      Value<String> category,
      Value<DateTime> transactionDate,
      Value<String?> note,
      Value<int?> walletId,
      Value<DateTime> createdAt,
      Value<String?> rewardMonth,
    });

final class $$TransactionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $TransactionsTable, TransactionEntry> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _walletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('transactions__wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager? get walletId {
    final $_column = $_itemColumn<int>('wallet_id');
    if ($_column == null) return null;
    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_walletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TransfersTable, List<TransferEntry>>
  _transfersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transfers,
    aliasName: 'transactions__id__transfers__linked_income_transaction_id',
  );

  $$TransfersTableProcessedTableManager get transfersRefs {
    final manager = $$TransfersTableTableManager($_db, $_db.transfers).filter(
      (f) => f.linkedIncomeTransactionId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_transfersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavingsMovementsTable, List<SavingsMovementEntry>>
  _savingsMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savingsMovements,
    aliasName:
        'transactions__id__savings_movements__linked_income_transaction_id',
  );

  $$SavingsMovementsTableProcessedTableManager get savingsMovementsRefs {
    final manager =
        $$SavingsMovementsTableTableManager($_db, $_db.savingsMovements).filter(
          (f) => f.linkedIncomeTransactionId.id.sqlEquals(
            $_itemColumn<int>('id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _savingsMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SavingsIncomeReminderEventsTable,
    List<SavingsIncomeReminderEventEntry>
  >
  _savingsIncomeReminderEventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.savingsIncomeReminderEvents,
    aliasName:
        'transactions__id__savings_income_reminder_events__income_transaction_id',
  );

  $$SavingsIncomeReminderEventsTableProcessedTableManager
  get savingsIncomeReminderEventsRefs {
    final manager =
        $$SavingsIncomeReminderEventsTableTableManager(
          $_db,
          $_db.savingsIncomeReminderEvents,
        ).filter(
          (f) => f.incomeTransactionId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _savingsIncomeReminderEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnFilters(column),
  );

  $$WalletsTableFilterComposer get walletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transfersRefs(
    Expression<bool> Function($$TransfersTableFilterComposer f) f,
  ) {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.linkedIncomeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savingsMovementsRefs(
    Expression<bool> Function($$SavingsMovementsTableFilterComposer f) f,
  ) {
    final $$SavingsMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.linkedIncomeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableFilterComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savingsIncomeReminderEventsRefs(
    Expression<bool> Function(
      $$SavingsIncomeReminderEventsTableFilterComposer f,
    )
    f,
  ) {
    final $$SavingsIncomeReminderEventsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savingsIncomeReminderEvents,
          getReferencedColumn: (t) => t.incomeTransactionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavingsIncomeReminderEventsTableFilterComposer(
                $db: $db,
                $table: $db.savingsIncomeReminderEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnOrderings(column),
  );

  $$WalletsTableOrderingComposer get walletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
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

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => column,
  );

  $$WalletsTableAnnotationComposer get walletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transfersRefs<T extends Object>(
    Expression<T> Function($$TransfersTableAnnotationComposer a) f,
  ) {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.linkedIncomeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savingsMovementsRefs<T extends Object>(
    Expression<T> Function($$SavingsMovementsTableAnnotationComposer a) f,
  ) {
    final $$SavingsMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.linkedIncomeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savingsIncomeReminderEventsRefs<T extends Object>(
    Expression<T> Function(
      $$SavingsIncomeReminderEventsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$SavingsIncomeReminderEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savingsIncomeReminderEvents,
          getReferencedColumn: (t) => t.incomeTransactionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavingsIncomeReminderEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.savingsIncomeReminderEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          TransactionEntry,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (TransactionEntry, $$TransactionsTableReferences),
          TransactionEntry,
          PrefetchHooks Function({
            bool walletId,
            bool transfersRefs,
            bool savingsMovementsRefs,
            bool savingsIncomeReminderEventsRefs,
          })
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> transactionDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> walletId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> rewardMonth = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                title: title,
                amount: amount,
                type: type,
                category: category,
                transactionDate: transactionDate,
                note: note,
                walletId: walletId,
                createdAt: createdAt,
                rewardMonth: rewardMonth,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int amount,
                required String type,
                required String category,
                required DateTime transactionDate,
                Value<String?> note = const Value.absent(),
                Value<int?> walletId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> rewardMonth = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                title: title,
                amount: amount,
                type: type,
                category: category,
                transactionDate: transactionDate,
                note: note,
                walletId: walletId,
                createdAt: createdAt,
                rewardMonth: rewardMonth,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TransactionEntry>(table),
                  $$TransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                walletId = false,
                transfersRefs = false,
                savingsMovementsRefs = false,
                savingsIncomeReminderEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transfersRefs) db.transfers,
                    if (savingsMovementsRefs) db.savingsMovements,
                    if (savingsIncomeReminderEventsRefs)
                      db.savingsIncomeReminderEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (walletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.walletId,
                                    referencedTable:
                                        $$TransactionsTableReferences
                                            ._walletIdTable(db),
                                    referencedColumn:
                                        $$TransactionsTableReferences
                                            ._walletIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transfersRefs)
                        await $_getPrefetchedDataByColumns<
                          TransactionEntry,
                          $TransactionsTable,
                          TransferEntry,
                          $TransfersTable
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._transfersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).transfersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_income_transaction_id',
                          typedResults: items,
                        ),
                      if (savingsMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          TransactionEntry,
                          $TransactionsTable,
                          SavingsMovementEntry,
                          $SavingsMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._savingsMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_income_transaction_id',
                          typedResults: items,
                        ),
                      if (savingsIncomeReminderEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          TransactionEntry,
                          $TransactionsTable,
                          SavingsIncomeReminderEventEntry,
                          $SavingsIncomeReminderEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TransactionsTableReferences
                              ._savingsIncomeReminderEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsIncomeReminderEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'income_transaction_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      TransactionEntry,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (TransactionEntry, $$TransactionsTableReferences),
      TransactionEntry,
      PrefetchHooks Function({
        bool walletId,
        bool transfersRefs,
        bool savingsMovementsRefs,
        bool savingsIncomeReminderEventsRefs,
      })
    >;
typedef $$BudgetsTableCreateCompanionBuilder =
    BudgetsCompanion Function({
      Value<int> id,
      required String category,
      required int amount,
      required DateTime budgetMonth,
      Value<DateTime> createdAt,
    });
typedef $$BudgetsTableUpdateCompanionBuilder =
    BudgetsCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<int> amount,
      Value<DateTime> budgetMonth,
      Value<DateTime> createdAt,
    });

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get budgetMonth => $composableBuilder(
    column: $table.budgetMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get budgetMonth => $composableBuilder(
    column: $table.budgetMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get budgetMonth => $composableBuilder(
    column: $table.budgetMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          BudgetEntry,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (
            BudgetEntry,
            BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>,
          ),
          BudgetEntry,
          PrefetchHooks Function()
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> budgetMonth = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                category: category,
                amount: amount,
                budgetMonth: budgetMonth,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required int amount,
                required DateTime budgetMonth,
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetsCompanion.insert(
                id: id,
                category: category,
                amount: amount,
                budgetMonth: budgetMonth,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetsTable, BudgetEntry>(table),
                  BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>(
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

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      BudgetEntry,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (BudgetEntry, BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>),
      BudgetEntry,
      PrefetchHooks Function()
    >;
typedef $$SavingsGoalsTableCreateCompanionBuilder =
    SavingsGoalsCompanion Function({
      Value<int> id,
      required String name,
      required int targetAmount,
      required int fundingWalletId,
      Value<DateTime?> targetDate,
      Value<String?> description,
      Value<bool> reminderEnabled,
      Value<double> contributionPercentage,
      Value<bool> isArchived,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$SavingsGoalsTableUpdateCompanionBuilder =
    SavingsGoalsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> targetAmount,
      Value<int> fundingWalletId,
      Value<DateTime?> targetDate,
      Value<String?> description,
      Value<bool> reminderEnabled,
      Value<double> contributionPercentage,
      Value<bool> isArchived,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$SavingsGoalsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SavingsGoalsTable, SavingsGoalEntry> {
  $$SavingsGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _fundingWalletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('savings_goals__funding_wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get fundingWalletId {
    final $_column = $_itemColumn<int>('funding_wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fundingWalletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TransfersTable, List<TransferEntry>>
  _transfersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transfers,
    aliasName: 'savings_goals__id__transfers__savings_goal_id',
  );

  $$TransfersTableProcessedTableManager get transfersRefs {
    final manager = $$TransfersTableTableManager(
      $_db,
      $_db.transfers,
    ).filter((f) => f.savingsGoalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transfersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavingsMovementsTable, List<SavingsMovementEntry>>
  _savingsMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savingsMovements,
    aliasName: 'savings_goals__id__savings_movements__goal_id',
  );

  $$SavingsMovementsTableProcessedTableManager get savingsMovementsRefs {
    final manager = $$SavingsMovementsTableTableManager(
      $_db,
      $_db.savingsMovements,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savingsMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavingsGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get contributionPercentage => $composableBuilder(
    column: $table.contributionPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WalletsTableFilterComposer get fundingWalletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transfersRefs(
    Expression<bool> Function($$TransfersTableFilterComposer f) f,
  ) {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.savingsGoalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savingsMovementsRefs(
    Expression<bool> Function($$SavingsMovementsTableFilterComposer f) f,
  ) {
    final $$SavingsMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableFilterComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get contributionPercentage => $composableBuilder(
    column: $table.contributionPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WalletsTableOrderingComposer get fundingWalletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get contributionPercentage => $composableBuilder(
    column: $table.contributionPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WalletsTableAnnotationComposer get fundingWalletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundingWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transfersRefs<T extends Object>(
    Expression<T> Function($$TransfersTableAnnotationComposer a) f,
  ) {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.savingsGoalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savingsMovementsRefs<T extends Object>(
    Expression<T> Function($$SavingsMovementsTableAnnotationComposer a) f,
  ) {
    final $$SavingsMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingsGoalsTable,
          SavingsGoalEntry,
          $$SavingsGoalsTableFilterComposer,
          $$SavingsGoalsTableOrderingComposer,
          $$SavingsGoalsTableAnnotationComposer,
          $$SavingsGoalsTableCreateCompanionBuilder,
          $$SavingsGoalsTableUpdateCompanionBuilder,
          (SavingsGoalEntry, $$SavingsGoalsTableReferences),
          SavingsGoalEntry,
          PrefetchHooks Function({
            bool fundingWalletId,
            bool transfersRefs,
            bool savingsMovementsRefs,
          })
        > {
  $$SavingsGoalsTableTableManager(_$AppDatabase db, $SavingsGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<int> fundingWalletId = const Value.absent(),
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<double> contributionPercentage = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SavingsGoalsCompanion(
                id: id,
                name: name,
                targetAmount: targetAmount,
                fundingWalletId: fundingWalletId,
                targetDate: targetDate,
                description: description,
                reminderEnabled: reminderEnabled,
                contributionPercentage: contributionPercentage,
                isArchived: isArchived,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int targetAmount,
                required int fundingWalletId,
                Value<DateTime?> targetDate = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<double> contributionPercentage = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SavingsGoalsCompanion.insert(
                id: id,
                name: name,
                targetAmount: targetAmount,
                fundingWalletId: fundingWalletId,
                targetDate: targetDate,
                description: description,
                reminderEnabled: reminderEnabled,
                contributionPercentage: contributionPercentage,
                isArchived: isArchived,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsGoalsTable, SavingsGoalEntry>(table),
                  $$SavingsGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fundingWalletId = false,
                transfersRefs = false,
                savingsMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transfersRefs) db.transfers,
                    if (savingsMovementsRefs) db.savingsMovements,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (fundingWalletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.fundingWalletId,
                                    referencedTable:
                                        $$SavingsGoalsTableReferences
                                            ._fundingWalletIdTable(db),
                                    referencedColumn:
                                        $$SavingsGoalsTableReferences
                                            ._fundingWalletIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transfersRefs)
                        await $_getPrefetchedDataByColumns<
                          SavingsGoalEntry,
                          $SavingsGoalsTable,
                          TransferEntry,
                          $TransfersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavingsGoalsTableReferences
                              ._transfersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavingsGoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).transfersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'savings_goal_id',
                          typedResults: items,
                        ),
                      if (savingsMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          SavingsGoalEntry,
                          $SavingsGoalsTable,
                          SavingsMovementEntry,
                          $SavingsMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavingsGoalsTableReferences
                              ._savingsMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavingsGoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SavingsGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingsGoalsTable,
      SavingsGoalEntry,
      $$SavingsGoalsTableFilterComposer,
      $$SavingsGoalsTableOrderingComposer,
      $$SavingsGoalsTableAnnotationComposer,
      $$SavingsGoalsTableCreateCompanionBuilder,
      $$SavingsGoalsTableUpdateCompanionBuilder,
      (SavingsGoalEntry, $$SavingsGoalsTableReferences),
      SavingsGoalEntry,
      PrefetchHooks Function({
        bool fundingWalletId,
        bool transfersRefs,
        bool savingsMovementsRefs,
      })
    >;
typedef $$TransfersTableCreateCompanionBuilder =
    TransfersCompanion Function({
      Value<int> id,
      required int sourceWalletId,
      required int destinationWalletId,
      required int amount,
      required DateTime transferDate,
      Value<String?> note,
      Value<String> kind,
      Value<int?> savingsGoalId,
      Value<int?> linkedIncomeTransactionId,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });
typedef $$TransfersTableUpdateCompanionBuilder =
    TransfersCompanion Function({
      Value<int> id,
      Value<int> sourceWalletId,
      Value<int> destinationWalletId,
      Value<int> amount,
      Value<DateTime> transferDate,
      Value<String?> note,
      Value<String> kind,
      Value<int?> savingsGoalId,
      Value<int?> linkedIncomeTransactionId,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });

final class $$TransfersTableReferences
    extends BaseReferences<_$AppDatabase, $TransfersTable, TransferEntry> {
  $$TransfersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _sourceWalletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('transfers__source_wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get sourceWalletId {
    final $_column = $_itemColumn<int>('source_wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceWalletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WalletsTable _destinationWalletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('transfers__destination_wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get destinationWalletId {
    final $_column = $_itemColumn<int>('destination_wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationWalletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SavingsGoalsTable _savingsGoalIdTable(_$AppDatabase db) => db
      .savingsGoals
      .createAlias('transfers__savings_goal_id__savings_goals__id');

  $$SavingsGoalsTableProcessedTableManager? get savingsGoalId {
    final $_column = $_itemColumn<int>('savings_goal_id');
    if ($_column == null) return null;
    final manager = $$SavingsGoalsTableTableManager(
      $_db,
      $_db.savingsGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_savingsGoalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TransactionsTable _linkedIncomeTransactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        'transfers__linked_income_transaction_id__transactions__id',
      );

  $$TransactionsTableProcessedTableManager? get linkedIncomeTransactionId {
    final $_column = $_itemColumn<int>('linked_income_transaction_id');
    if ($_column == null) return null;
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _linkedIncomeTransactionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SavingsMovementsTable, List<SavingsMovementEntry>>
  _savingsMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savingsMovements,
    aliasName: 'transfers__id__savings_movements__transfer_id',
  );

  $$SavingsMovementsTableProcessedTableManager get savingsMovementsRefs {
    final manager = $$SavingsMovementsTableTableManager(
      $_db,
      $_db.savingsMovements,
    ).filter((f) => f.transferId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savingsMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TransfersTableFilterComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WalletsTableFilterComposer get sourceWalletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableFilterComposer get destinationWalletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsGoalsTableFilterComposer get savingsGoalId {
    final $$SavingsGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsGoalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableFilterComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableFilterComposer get linkedIncomeTransactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> savingsMovementsRefs(
    Expression<bool> Function($$SavingsMovementsTableFilterComposer f) f,
  ) {
    final $$SavingsMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.transferId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableFilterComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WalletsTableOrderingComposer get sourceWalletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableOrderingComposer get destinationWalletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsGoalsTableOrderingComposer get savingsGoalId {
    final $$SavingsGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsGoalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableOrderingComposer get linkedIncomeTransactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get transferDate => $composableBuilder(
    column: $table.transferDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WalletsTableAnnotationComposer get sourceWalletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableAnnotationComposer get destinationWalletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsGoalsTableAnnotationComposer get savingsGoalId {
    final $$SavingsGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsGoalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableAnnotationComposer get linkedIncomeTransactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> savingsMovementsRefs<T extends Object>(
    Expression<T> Function($$SavingsMovementsTableAnnotationComposer a) f,
  ) {
    final $$SavingsMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.transferId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransfersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransfersTable,
          TransferEntry,
          $$TransfersTableFilterComposer,
          $$TransfersTableOrderingComposer,
          $$TransfersTableAnnotationComposer,
          $$TransfersTableCreateCompanionBuilder,
          $$TransfersTableUpdateCompanionBuilder,
          (TransferEntry, $$TransfersTableReferences),
          TransferEntry,
          PrefetchHooks Function({
            bool sourceWalletId,
            bool destinationWalletId,
            bool savingsGoalId,
            bool linkedIncomeTransactionId,
            bool savingsMovementsRefs,
          })
        > {
  $$TransfersTableTableManager(_$AppDatabase db, $TransfersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceWalletId = const Value.absent(),
                Value<int> destinationWalletId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> transferDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> savingsGoalId = const Value.absent(),
                Value<int?> linkedIncomeTransactionId = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransfersCompanion(
                id: id,
                sourceWalletId: sourceWalletId,
                destinationWalletId: destinationWalletId,
                amount: amount,
                transferDate: transferDate,
                note: note,
                kind: kind,
                savingsGoalId: savingsGoalId,
                linkedIncomeTransactionId: linkedIncomeTransactionId,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceWalletId,
                required int destinationWalletId,
                required int amount,
                required DateTime transferDate,
                Value<String?> note = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> savingsGoalId = const Value.absent(),
                Value<int?> linkedIncomeTransactionId = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransfersCompanion.insert(
                id: id,
                sourceWalletId: sourceWalletId,
                destinationWalletId: destinationWalletId,
                amount: amount,
                transferDate: transferDate,
                note: note,
                kind: kind,
                savingsGoalId: savingsGoalId,
                linkedIncomeTransactionId: linkedIncomeTransactionId,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransfersTable, TransferEntry>(table),
                  $$TransfersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sourceWalletId = false,
                destinationWalletId = false,
                savingsGoalId = false,
                linkedIncomeTransactionId = false,
                savingsMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (savingsMovementsRefs) db.savingsMovements,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sourceWalletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sourceWalletId,
                                    referencedTable: $$TransfersTableReferences
                                        ._sourceWalletIdTable(db),
                                    referencedColumn: $$TransfersTableReferences
                                        ._sourceWalletIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (destinationWalletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.destinationWalletId,
                                    referencedTable: $$TransfersTableReferences
                                        ._destinationWalletIdTable(db),
                                    referencedColumn: $$TransfersTableReferences
                                        ._destinationWalletIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (savingsGoalId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.savingsGoalId,
                                    referencedTable: $$TransfersTableReferences
                                        ._savingsGoalIdTable(db),
                                    referencedColumn: $$TransfersTableReferences
                                        ._savingsGoalIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (linkedIncomeTransactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn:
                                        table.linkedIncomeTransactionId,
                                    referencedTable: $$TransfersTableReferences
                                        ._linkedIncomeTransactionIdTable(db),
                                    referencedColumn: $$TransfersTableReferences
                                        ._linkedIncomeTransactionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (savingsMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          TransferEntry,
                          $TransfersTable,
                          SavingsMovementEntry,
                          $SavingsMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TransfersTableReferences
                              ._savingsMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TransfersTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'transfer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransfersTable,
      TransferEntry,
      $$TransfersTableFilterComposer,
      $$TransfersTableOrderingComposer,
      $$TransfersTableAnnotationComposer,
      $$TransfersTableCreateCompanionBuilder,
      $$TransfersTableUpdateCompanionBuilder,
      (TransferEntry, $$TransfersTableReferences),
      TransferEntry,
      PrefetchHooks Function({
        bool sourceWalletId,
        bool destinationWalletId,
        bool savingsGoalId,
        bool linkedIncomeTransactionId,
        bool savingsMovementsRefs,
      })
    >;
typedef $$MikaMemoriesTableCreateCompanionBuilder =
    MikaMemoriesCompanion Function({
      Value<int> id,
      required String memoryKey,
      required String content,
      required String category,
      Value<String> sensitivity,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$MikaMemoriesTableUpdateCompanionBuilder =
    MikaMemoriesCompanion Function({
      Value<int> id,
      Value<String> memoryKey,
      Value<String> content,
      Value<String> category,
      Value<String> sensitivity,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$MikaMemoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MikaMemoriesTable> {
  $$MikaMemoriesTableFilterComposer({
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

  ColumnFilters<String> get memoryKey => $composableBuilder(
    column: $table.memoryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MikaMemoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MikaMemoriesTable> {
  $$MikaMemoriesTableOrderingComposer({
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

  ColumnOrderings<String> get memoryKey => $composableBuilder(
    column: $table.memoryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MikaMemoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MikaMemoriesTable> {
  $$MikaMemoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get memoryKey =>
      $composableBuilder(column: $table.memoryKey, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get sensitivity => $composableBuilder(
    column: $table.sensitivity,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MikaMemoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MikaMemoriesTable,
          MikaMemoryEntry,
          $$MikaMemoriesTableFilterComposer,
          $$MikaMemoriesTableOrderingComposer,
          $$MikaMemoriesTableAnnotationComposer,
          $$MikaMemoriesTableCreateCompanionBuilder,
          $$MikaMemoriesTableUpdateCompanionBuilder,
          (
            MikaMemoryEntry,
            BaseReferences<_$AppDatabase, $MikaMemoriesTable, MikaMemoryEntry>,
          ),
          MikaMemoryEntry,
          PrefetchHooks Function()
        > {
  $$MikaMemoriesTableTableManager(_$AppDatabase db, $MikaMemoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MikaMemoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MikaMemoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MikaMemoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> memoryKey = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> sensitivity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MikaMemoriesCompanion(
                id: id,
                memoryKey: memoryKey,
                content: content,
                category: category,
                sensitivity: sensitivity,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String memoryKey,
                required String content,
                required String category,
                Value<String> sensitivity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MikaMemoriesCompanion.insert(
                id: id,
                memoryKey: memoryKey,
                content: content,
                category: category,
                sensitivity: sensitivity,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MikaMemoriesTable, MikaMemoryEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MikaMemoriesTable,
                    MikaMemoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MikaMemoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MikaMemoriesTable,
      MikaMemoryEntry,
      $$MikaMemoriesTableFilterComposer,
      $$MikaMemoriesTableOrderingComposer,
      $$MikaMemoriesTableAnnotationComposer,
      $$MikaMemoriesTableCreateCompanionBuilder,
      $$MikaMemoriesTableUpdateCompanionBuilder,
      (
        MikaMemoryEntry,
        BaseReferences<_$AppDatabase, $MikaMemoriesTable, MikaMemoryEntry>,
      ),
      MikaMemoryEntry,
      PrefetchHooks Function()
    >;
typedef $$MikaConversationsTableCreateCompanionBuilder =
    MikaConversationsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$MikaConversationsTableUpdateCompanionBuilder =
    MikaConversationsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$MikaConversationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MikaConversationsTable,
          MikaStoredConversation
        > {
  $$MikaConversationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $MikaConversationMessagesTable,
    List<MikaStoredMessage>
  >
  _mikaConversationMessagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mikaConversationMessages,
    aliasName:
        'mika_conversations__id__mika_conversation_messages__conversation_id',
  );

  $$MikaConversationMessagesTableProcessedTableManager
  get mikaConversationMessagesRefs {
    final manager = $$MikaConversationMessagesTableTableManager(
      $_db,
      $_db.mikaConversationMessages,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _mikaConversationMessagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MikaConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $MikaConversationsTable> {
  $$MikaConversationsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mikaConversationMessagesRefs(
    Expression<bool> Function($$MikaConversationMessagesTableFilterComposer f)
    f,
  ) {
    final $$MikaConversationMessagesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.mikaConversationMessages,
          getReferencedColumn: (t) => t.conversationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MikaConversationMessagesTableFilterComposer(
                $db: $db,
                $table: $db.mikaConversationMessages,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MikaConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MikaConversationsTable> {
  $$MikaConversationsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MikaConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MikaConversationsTable> {
  $$MikaConversationsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> mikaConversationMessagesRefs<T extends Object>(
    Expression<T> Function($$MikaConversationMessagesTableAnnotationComposer a)
    f,
  ) {
    final $$MikaConversationMessagesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.mikaConversationMessages,
          getReferencedColumn: (t) => t.conversationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MikaConversationMessagesTableAnnotationComposer(
                $db: $db,
                $table: $db.mikaConversationMessages,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MikaConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MikaConversationsTable,
          MikaStoredConversation,
          $$MikaConversationsTableFilterComposer,
          $$MikaConversationsTableOrderingComposer,
          $$MikaConversationsTableAnnotationComposer,
          $$MikaConversationsTableCreateCompanionBuilder,
          $$MikaConversationsTableUpdateCompanionBuilder,
          (MikaStoredConversation, $$MikaConversationsTableReferences),
          MikaStoredConversation,
          PrefetchHooks Function({bool mikaConversationMessagesRefs})
        > {
  $$MikaConversationsTableTableManager(
    _$AppDatabase db,
    $MikaConversationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MikaConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MikaConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MikaConversationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MikaConversationsCompanion(
                id: id,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MikaConversationsCompanion.insert(
                id: id,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MikaConversationsTable, MikaStoredConversation>(
                    table,
                  ),
                  $$MikaConversationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mikaConversationMessagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (mikaConversationMessagesRefs) db.mikaConversationMessages,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mikaConversationMessagesRefs)
                    await $_getPrefetchedDataByColumns<
                      MikaStoredConversation,
                      $MikaConversationsTable,
                      MikaStoredMessage,
                      $MikaConversationMessagesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MikaConversationsTableReferences
                          ._mikaConversationMessagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MikaConversationsTableReferences(
                            db,
                            table,
                            p0,
                          ).mikaConversationMessagesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'conversation_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MikaConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MikaConversationsTable,
      MikaStoredConversation,
      $$MikaConversationsTableFilterComposer,
      $$MikaConversationsTableOrderingComposer,
      $$MikaConversationsTableAnnotationComposer,
      $$MikaConversationsTableCreateCompanionBuilder,
      $$MikaConversationsTableUpdateCompanionBuilder,
      (MikaStoredConversation, $$MikaConversationsTableReferences),
      MikaStoredConversation,
      PrefetchHooks Function({bool mikaConversationMessagesRefs})
    >;
typedef $$MikaConversationMessagesTableCreateCompanionBuilder =
    MikaConversationMessagesCompanion Function({
      Value<int> id,
      required int conversationId,
      required bool isUser,
      required String content,
      Value<DateTime> createdAt,
    });
typedef $$MikaConversationMessagesTableUpdateCompanionBuilder =
    MikaConversationMessagesCompanion Function({
      Value<int> id,
      Value<int> conversationId,
      Value<bool> isUser,
      Value<String> content,
      Value<DateTime> createdAt,
    });

final class $$MikaConversationMessagesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MikaConversationMessagesTable,
          MikaStoredMessage
        > {
  $$MikaConversationMessagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MikaConversationsTable _conversationIdTable(_$AppDatabase db) =>
      db.mikaConversations.createAlias(
        'mika_conversation_messages__conversation_id__mika_conversations__id',
      );

  $$MikaConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<int>('conversation_id')!;

    final manager = $$MikaConversationsTableTableManager(
      $_db,
      $_db.mikaConversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MikaConversationMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MikaConversationMessagesTable> {
  $$MikaConversationMessagesTableFilterComposer({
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

  ColumnFilters<bool> get isUser => $composableBuilder(
    column: $table.isUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MikaConversationsTableFilterComposer get conversationId {
    final $$MikaConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.mikaConversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MikaConversationsTableFilterComposer(
            $db: $db,
            $table: $db.mikaConversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MikaConversationMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MikaConversationMessagesTable> {
  $$MikaConversationMessagesTableOrderingComposer({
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

  ColumnOrderings<bool> get isUser => $composableBuilder(
    column: $table.isUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MikaConversationsTableOrderingComposer get conversationId {
    final $$MikaConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.mikaConversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MikaConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.mikaConversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MikaConversationMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MikaConversationMessagesTable> {
  $$MikaConversationMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isUser =>
      $composableBuilder(column: $table.isUser, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MikaConversationsTableAnnotationComposer get conversationId {
    final $$MikaConversationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.conversationId,
          referencedTable: $db.mikaConversations,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MikaConversationsTableAnnotationComposer(
                $db: $db,
                $table: $db.mikaConversations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MikaConversationMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MikaConversationMessagesTable,
          MikaStoredMessage,
          $$MikaConversationMessagesTableFilterComposer,
          $$MikaConversationMessagesTableOrderingComposer,
          $$MikaConversationMessagesTableAnnotationComposer,
          $$MikaConversationMessagesTableCreateCompanionBuilder,
          $$MikaConversationMessagesTableUpdateCompanionBuilder,
          (MikaStoredMessage, $$MikaConversationMessagesTableReferences),
          MikaStoredMessage,
          PrefetchHooks Function({bool conversationId})
        > {
  $$MikaConversationMessagesTableTableManager(
    _$AppDatabase db,
    $MikaConversationMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MikaConversationMessagesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MikaConversationMessagesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MikaConversationMessagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> conversationId = const Value.absent(),
                Value<bool> isUser = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MikaConversationMessagesCompanion(
                id: id,
                conversationId: conversationId,
                isUser: isUser,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int conversationId,
                required bool isUser,
                required String content,
                Value<DateTime> createdAt = const Value.absent(),
              }) => MikaConversationMessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                isUser: isUser,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MikaConversationMessagesTable,
                    MikaStoredMessage
                  >(table),
                  $$MikaConversationMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conversationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (conversationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.conversationId,
                                referencedTable:
                                    $$MikaConversationMessagesTableReferences
                                        ._conversationIdTable(db),
                                referencedColumn:
                                    $$MikaConversationMessagesTableReferences
                                        ._conversationIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MikaConversationMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MikaConversationMessagesTable,
      MikaStoredMessage,
      $$MikaConversationMessagesTableFilterComposer,
      $$MikaConversationMessagesTableOrderingComposer,
      $$MikaConversationMessagesTableAnnotationComposer,
      $$MikaConversationMessagesTableCreateCompanionBuilder,
      $$MikaConversationMessagesTableUpdateCompanionBuilder,
      (MikaStoredMessage, $$MikaConversationMessagesTableReferences),
      MikaStoredMessage,
      PrefetchHooks Function({bool conversationId})
    >;
typedef $$AppNotificationsTableCreateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      required String title,
      required String message,
      required String type,
      Value<String?> deduplicationKey,
      Value<bool> isRead,
      Value<DateTime> createdAt,
    });
typedef $$AppNotificationsTableUpdateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> message,
      Value<String> type,
      Value<String?> deduplicationKey,
      Value<bool> isRead,
      Value<DateTime> createdAt,
    });

class $$AppNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableFilterComposer({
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

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deduplicationKey => $composableBuilder(
    column: $table.deduplicationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableOrderingComposer({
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

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deduplicationKey => $composableBuilder(
    column: $table.deduplicationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableAnnotationComposer({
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

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get deduplicationKey => $composableBuilder(
    column: $table.deduplicationKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AppNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppNotificationsTable,
          AppNotificationEntry,
          $$AppNotificationsTableFilterComposer,
          $$AppNotificationsTableOrderingComposer,
          $$AppNotificationsTableAnnotationComposer,
          $$AppNotificationsTableCreateCompanionBuilder,
          $$AppNotificationsTableUpdateCompanionBuilder,
          (
            AppNotificationEntry,
            BaseReferences<
              _$AppDatabase,
              $AppNotificationsTable,
              AppNotificationEntry
            >,
          ),
          AppNotificationEntry,
          PrefetchHooks Function()
        > {
  $$AppNotificationsTableTableManager(
    _$AppDatabase db,
    $AppNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppNotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> deduplicationKey = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AppNotificationsCompanion(
                id: id,
                title: title,
                message: message,
                type: type,
                deduplicationKey: deduplicationKey,
                isRead: isRead,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String message,
                required String type,
                Value<String?> deduplicationKey = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AppNotificationsCompanion.insert(
                id: id,
                title: title,
                message: message,
                type: type,
                deduplicationKey: deduplicationKey,
                isRead: isRead,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppNotificationsTable, AppNotificationEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AppNotificationsTable,
                    AppNotificationEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppNotificationsTable,
      AppNotificationEntry,
      $$AppNotificationsTableFilterComposer,
      $$AppNotificationsTableOrderingComposer,
      $$AppNotificationsTableAnnotationComposer,
      $$AppNotificationsTableCreateCompanionBuilder,
      $$AppNotificationsTableUpdateCompanionBuilder,
      (
        AppNotificationEntry,
        BaseReferences<
          _$AppDatabase,
          $AppNotificationsTable,
          AppNotificationEntry
        >,
      ),
      AppNotificationEntry,
      PrefetchHooks Function()
    >;
typedef $$AppProfilesTableCreateCompanionBuilder =
    AppProfilesCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<DateTime> updatedAt,
    });
typedef $$AppProfilesTableUpdateCompanionBuilder =
    AppProfilesCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<DateTime> updatedAt,
    });

class $$AppProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $AppProfilesTable> {
  $$AppProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppProfilesTable> {
  $$AppProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppProfilesTable> {
  $$AppProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppProfilesTable,
          AppProfileEntry,
          $$AppProfilesTableFilterComposer,
          $$AppProfilesTableOrderingComposer,
          $$AppProfilesTableAnnotationComposer,
          $$AppProfilesTableCreateCompanionBuilder,
          $$AppProfilesTableUpdateCompanionBuilder,
          (
            AppProfileEntry,
            BaseReferences<_$AppDatabase, $AppProfilesTable, AppProfileEntry>,
          ),
          AppProfileEntry,
          PrefetchHooks Function()
        > {
  $$AppProfilesTableTableManager(_$AppDatabase db, $AppProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppProfilesCompanion(
                id: id,
                displayName: displayName,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppProfilesTable, AppProfileEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppProfilesTable,
                    AppProfileEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppProfilesTable,
      AppProfileEntry,
      $$AppProfilesTableFilterComposer,
      $$AppProfilesTableOrderingComposer,
      $$AppProfilesTableAnnotationComposer,
      $$AppProfilesTableCreateCompanionBuilder,
      $$AppProfilesTableUpdateCompanionBuilder,
      (
        AppProfileEntry,
        BaseReferences<_$AppDatabase, $AppProfilesTable, AppProfileEntry>,
      ),
      AppProfileEntry,
      PrefetchHooks Function()
    >;
typedef $$LoansTableCreateCompanionBuilder =
    LoansCompanion Function({
      Value<int> id,
      required String borrowerName,
      required int amount,
      required int sourceWalletId,
      required DateTime loanDate,
      Value<DateTime?> dueDate,
      Value<String?> note,
      Value<bool> isVoided,
      Value<bool> reminderEnabled,
      Value<DateTime?> reminderDateTime,
      Value<String> reminderRecurrence,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$LoansTableUpdateCompanionBuilder =
    LoansCompanion Function({
      Value<int> id,
      Value<String> borrowerName,
      Value<int> amount,
      Value<int> sourceWalletId,
      Value<DateTime> loanDate,
      Value<DateTime?> dueDate,
      Value<String?> note,
      Value<bool> isVoided,
      Value<bool> reminderEnabled,
      Value<DateTime?> reminderDateTime,
      Value<String> reminderRecurrence,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$LoansTableReferences
    extends BaseReferences<_$AppDatabase, $LoansTable, LoanEntry> {
  $$LoansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletsTable _sourceWalletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('loans__source_wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get sourceWalletId {
    final $_column = $_itemColumn<int>('source_wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceWalletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoanRepaymentsTable, List<LoanRepaymentEntry>>
  _loanRepaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loanRepayments,
    aliasName: 'loans__id__loan_repayments__loan_id',
  );

  $$LoanRepaymentsTableProcessedTableManager get loanRepaymentsRefs {
    final manager = $$LoanRepaymentsTableTableManager(
      $_db,
      $_db.loanRepayments,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loanRepaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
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

  ColumnFilters<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loanDate => $composableBuilder(
    column: $table.loanDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reminderDateTime => $composableBuilder(
    column: $table.reminderDateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderRecurrence => $composableBuilder(
    column: $table.reminderRecurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WalletsTableFilterComposer get sourceWalletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loanRepaymentsRefs(
    Expression<bool> Function($$LoanRepaymentsTableFilterComposer f) f,
  ) {
    final $$LoanRepaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRepayments,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRepaymentsTableFilterComposer(
            $db: $db,
            $table: $db.loanRepayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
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

  ColumnOrderings<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loanDate => $composableBuilder(
    column: $table.loanDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reminderDateTime => $composableBuilder(
    column: $table.reminderDateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderRecurrence => $composableBuilder(
    column: $table.reminderRecurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WalletsTableOrderingComposer get sourceWalletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get borrowerName => $composableBuilder(
    column: $table.borrowerName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get loanDate =>
      $composableBuilder(column: $table.loanDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reminderDateTime => $composableBuilder(
    column: $table.reminderDateTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderRecurrence => $composableBuilder(
    column: $table.reminderRecurrence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WalletsTableAnnotationComposer get sourceWalletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loanRepaymentsRefs<T extends Object>(
    Expression<T> Function($$LoanRepaymentsTableAnnotationComposer a) f,
  ) {
    final $$LoanRepaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanRepayments,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanRepaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.loanRepayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoansTable,
          LoanEntry,
          $$LoansTableFilterComposer,
          $$LoansTableOrderingComposer,
          $$LoansTableAnnotationComposer,
          $$LoansTableCreateCompanionBuilder,
          $$LoansTableUpdateCompanionBuilder,
          (LoanEntry, $$LoansTableReferences),
          LoanEntry,
          PrefetchHooks Function({bool sourceWalletId, bool loanRepaymentsRefs})
        > {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> borrowerName = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> sourceWalletId = const Value.absent(),
                Value<DateTime> loanDate = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<DateTime?> reminderDateTime = const Value.absent(),
                Value<String> reminderRecurrence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LoansCompanion(
                id: id,
                borrowerName: borrowerName,
                amount: amount,
                sourceWalletId: sourceWalletId,
                loanDate: loanDate,
                dueDate: dueDate,
                note: note,
                isVoided: isVoided,
                reminderEnabled: reminderEnabled,
                reminderDateTime: reminderDateTime,
                reminderRecurrence: reminderRecurrence,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String borrowerName,
                required int amount,
                required int sourceWalletId,
                required DateTime loanDate,
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<DateTime?> reminderDateTime = const Value.absent(),
                Value<String> reminderRecurrence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LoansCompanion.insert(
                id: id,
                borrowerName: borrowerName,
                amount: amount,
                sourceWalletId: sourceWalletId,
                loanDate: loanDate,
                dueDate: dueDate,
                note: note,
                isVoided: isVoided,
                reminderEnabled: reminderEnabled,
                reminderDateTime: reminderDateTime,
                reminderRecurrence: reminderRecurrence,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoansTable, LoanEntry>(table),
                  $$LoansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sourceWalletId = false, loanRepaymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (loanRepaymentsRefs) db.loanRepayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sourceWalletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sourceWalletId,
                                    referencedTable: $$LoansTableReferences
                                        ._sourceWalletIdTable(db),
                                    referencedColumn: $$LoansTableReferences
                                        ._sourceWalletIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (loanRepaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          LoanEntry,
                          $LoansTable,
                          LoanRepaymentEntry,
                          $LoanRepaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._loanRepaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).loanRepaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoansTable,
      LoanEntry,
      $$LoansTableFilterComposer,
      $$LoansTableOrderingComposer,
      $$LoansTableAnnotationComposer,
      $$LoansTableCreateCompanionBuilder,
      $$LoansTableUpdateCompanionBuilder,
      (LoanEntry, $$LoansTableReferences),
      LoanEntry,
      PrefetchHooks Function({bool sourceWalletId, bool loanRepaymentsRefs})
    >;
typedef $$LoanRepaymentsTableCreateCompanionBuilder =
    LoanRepaymentsCompanion Function({
      Value<int> id,
      required int loanId,
      required int destinationWalletId,
      required int amount,
      required DateTime repaymentDate,
      Value<String?> note,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });
typedef $$LoanRepaymentsTableUpdateCompanionBuilder =
    LoanRepaymentsCompanion Function({
      Value<int> id,
      Value<int> loanId,
      Value<int> destinationWalletId,
      Value<int> amount,
      Value<DateTime> repaymentDate,
      Value<String?> note,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });

final class $$LoanRepaymentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LoanRepaymentsTable,
          LoanRepaymentEntry
        > {
  $$LoanRepaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('loan_repayments__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WalletsTable _destinationWalletIdTable(_$AppDatabase db) => db.wallets
      .createAlias('loan_repayments__destination_wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get destinationWalletId {
    final $_column = $_itemColumn<int>('destination_wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinationWalletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoanRepaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LoanRepaymentsTable> {
  $$LoanRepaymentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get repaymentDate => $composableBuilder(
    column: $table.repaymentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableFilterComposer get destinationWalletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRepaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanRepaymentsTable> {
  $$LoanRepaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get repaymentDate => $composableBuilder(
    column: $table.repaymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableOrderingComposer get destinationWalletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRepaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanRepaymentsTable> {
  $$LoanRepaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get repaymentDate => $composableBuilder(
    column: $table.repaymentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableAnnotationComposer get destinationWalletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationWalletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanRepaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanRepaymentsTable,
          LoanRepaymentEntry,
          $$LoanRepaymentsTableFilterComposer,
          $$LoanRepaymentsTableOrderingComposer,
          $$LoanRepaymentsTableAnnotationComposer,
          $$LoanRepaymentsTableCreateCompanionBuilder,
          $$LoanRepaymentsTableUpdateCompanionBuilder,
          (LoanRepaymentEntry, $$LoanRepaymentsTableReferences),
          LoanRepaymentEntry,
          PrefetchHooks Function({bool loanId, bool destinationWalletId})
        > {
  $$LoanRepaymentsTableTableManager(
    _$AppDatabase db,
    $LoanRepaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanRepaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanRepaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanRepaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> destinationWalletId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> repaymentDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoanRepaymentsCompanion(
                id: id,
                loanId: loanId,
                destinationWalletId: destinationWalletId,
                amount: amount,
                repaymentDate: repaymentDate,
                note: note,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required int destinationWalletId,
                required int amount,
                required DateTime repaymentDate,
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LoanRepaymentsCompanion.insert(
                id: id,
                loanId: loanId,
                destinationWalletId: destinationWalletId,
                amount: amount,
                repaymentDate: repaymentDate,
                note: note,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoanRepaymentsTable, LoanRepaymentEntry>(table),
                  $$LoanRepaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({loanId = false, destinationWalletId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (loanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.loanId,
                                    referencedTable:
                                        $$LoanRepaymentsTableReferences
                                            ._loanIdTable(db),
                                    referencedColumn:
                                        $$LoanRepaymentsTableReferences
                                            ._loanIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (destinationWalletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.destinationWalletId,
                                    referencedTable:
                                        $$LoanRepaymentsTableReferences
                                            ._destinationWalletIdTable(db),
                                    referencedColumn:
                                        $$LoanRepaymentsTableReferences
                                            ._destinationWalletIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$LoanRepaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanRepaymentsTable,
      LoanRepaymentEntry,
      $$LoanRepaymentsTableFilterComposer,
      $$LoanRepaymentsTableOrderingComposer,
      $$LoanRepaymentsTableAnnotationComposer,
      $$LoanRepaymentsTableCreateCompanionBuilder,
      $$LoanRepaymentsTableUpdateCompanionBuilder,
      (LoanRepaymentEntry, $$LoanRepaymentsTableReferences),
      LoanRepaymentEntry,
      PrefetchHooks Function({bool loanId, bool destinationWalletId})
    >;
typedef $$SavingsMovementsTableCreateCompanionBuilder =
    SavingsMovementsCompanion Function({
      Value<int> id,
      required int goalId,
      required int walletId,
      required String type,
      required int amount,
      required DateTime movementDate,
      Value<int?> transferId,
      Value<bool> isLegacyVirtual,
      Value<int?> linkedIncomeTransactionId,
      Value<String?> note,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });
typedef $$SavingsMovementsTableUpdateCompanionBuilder =
    SavingsMovementsCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<int> walletId,
      Value<String> type,
      Value<int> amount,
      Value<DateTime> movementDate,
      Value<int?> transferId,
      Value<bool> isLegacyVirtual,
      Value<int?> linkedIncomeTransactionId,
      Value<String?> note,
      Value<bool> isVoided,
      Value<DateTime> createdAt,
    });

final class $$SavingsMovementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SavingsMovementsTable,
          SavingsMovementEntry
        > {
  $$SavingsMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavingsGoalsTable _goalIdTable(_$AppDatabase db) => db.savingsGoals
      .createAlias('savings_movements__goal_id__savings_goals__id');

  $$SavingsGoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$SavingsGoalsTableTableManager(
      $_db,
      $_db.savingsGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WalletsTable _walletIdTable(_$AppDatabase db) =>
      db.wallets.createAlias('savings_movements__wallet_id__wallets__id');

  $$WalletsTableProcessedTableManager get walletId {
    final $_column = $_itemColumn<int>('wallet_id')!;

    final manager = $$WalletsTableTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_walletIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TransfersTable _transferIdTable(_$AppDatabase db) =>
      db.transfers.createAlias('savings_movements__transfer_id__transfers__id');

  $$TransfersTableProcessedTableManager? get transferId {
    final $_column = $_itemColumn<int>('transfer_id');
    if ($_column == null) return null;
    final manager = $$TransfersTableTableManager(
      $_db,
      $_db.transfers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transferIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TransactionsTable _linkedIncomeTransactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        'savings_movements__linked_income_transaction_id__transactions__id',
      );

  $$TransactionsTableProcessedTableManager? get linkedIncomeTransactionId {
    final $_column = $_itemColumn<int>('linked_income_transaction_id');
    if ($_column == null) return null;
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _linkedIncomeTransactionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $SavingsIncomeReminderEventsTable,
    List<SavingsIncomeReminderEventEntry>
  >
  _savingsIncomeReminderEventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.savingsIncomeReminderEvents,
    aliasName:
        'savings_movements__id__savings_income_reminder_events__savings_movement_id',
  );

  $$SavingsIncomeReminderEventsTableProcessedTableManager
  get savingsIncomeReminderEventsRefs {
    final manager = $$SavingsIncomeReminderEventsTableTableManager(
      $_db,
      $_db.savingsIncomeReminderEvents,
    ).filter((f) => f.savingsMovementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _savingsIncomeReminderEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavingsMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsMovementsTable> {
  $$SavingsMovementsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get movementDate => $composableBuilder(
    column: $table.movementDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLegacyVirtual => $composableBuilder(
    column: $table.isLegacyVirtual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SavingsGoalsTableFilterComposer get goalId {
    final $$SavingsGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableFilterComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableFilterComposer get walletId {
    final $$WalletsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransfersTableFilterComposer get transferId {
    final $$TransfersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transferId,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableFilterComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableFilterComposer get linkedIncomeTransactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> savingsIncomeReminderEventsRefs(
    Expression<bool> Function(
      $$SavingsIncomeReminderEventsTableFilterComposer f,
    )
    f,
  ) {
    final $$SavingsIncomeReminderEventsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savingsIncomeReminderEvents,
          getReferencedColumn: (t) => t.savingsMovementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavingsIncomeReminderEventsTableFilterComposer(
                $db: $db,
                $table: $db.savingsIncomeReminderEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SavingsMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsMovementsTable> {
  $$SavingsMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get movementDate => $composableBuilder(
    column: $table.movementDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLegacyVirtual => $composableBuilder(
    column: $table.isLegacyVirtual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoided => $composableBuilder(
    column: $table.isVoided,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavingsGoalsTableOrderingComposer get goalId {
    final $$SavingsGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableOrderingComposer get walletId {
    final $$WalletsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableOrderingComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransfersTableOrderingComposer get transferId {
    final $$TransfersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transferId,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableOrderingComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableOrderingComposer get linkedIncomeTransactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsMovementsTable> {
  $$SavingsMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get movementDate => $composableBuilder(
    column: $table.movementDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLegacyVirtual => $composableBuilder(
    column: $table.isLegacyVirtual,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isVoided =>
      $composableBuilder(column: $table.isVoided, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SavingsGoalsTableAnnotationComposer get goalId {
    final $$SavingsGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.savingsGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletsTableAnnotationComposer get walletId {
    final $$WalletsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.walletId,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WalletsTableAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransfersTableAnnotationComposer get transferId {
    final $$TransfersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transferId,
      referencedTable: $db.transfers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransfersTableAnnotationComposer(
            $db: $db,
            $table: $db.transfers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TransactionsTableAnnotationComposer get linkedIncomeTransactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedIncomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> savingsIncomeReminderEventsRefs<T extends Object>(
    Expression<T> Function(
      $$SavingsIncomeReminderEventsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$SavingsIncomeReminderEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.savingsIncomeReminderEvents,
          getReferencedColumn: (t) => t.savingsMovementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SavingsIncomeReminderEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.savingsIncomeReminderEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SavingsMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingsMovementsTable,
          SavingsMovementEntry,
          $$SavingsMovementsTableFilterComposer,
          $$SavingsMovementsTableOrderingComposer,
          $$SavingsMovementsTableAnnotationComposer,
          $$SavingsMovementsTableCreateCompanionBuilder,
          $$SavingsMovementsTableUpdateCompanionBuilder,
          (SavingsMovementEntry, $$SavingsMovementsTableReferences),
          SavingsMovementEntry,
          PrefetchHooks Function({
            bool goalId,
            bool walletId,
            bool transferId,
            bool linkedIncomeTransactionId,
            bool savingsIncomeReminderEventsRefs,
          })
        > {
  $$SavingsMovementsTableTableManager(
    _$AppDatabase db,
    $SavingsMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<int> walletId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> movementDate = const Value.absent(),
                Value<int?> transferId = const Value.absent(),
                Value<bool> isLegacyVirtual = const Value.absent(),
                Value<int?> linkedIncomeTransactionId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsMovementsCompanion(
                id: id,
                goalId: goalId,
                walletId: walletId,
                type: type,
                amount: amount,
                movementDate: movementDate,
                transferId: transferId,
                isLegacyVirtual: isLegacyVirtual,
                linkedIncomeTransactionId: linkedIncomeTransactionId,
                note: note,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required int walletId,
                required String type,
                required int amount,
                required DateTime movementDate,
                Value<int?> transferId = const Value.absent(),
                Value<bool> isLegacyVirtual = const Value.absent(),
                Value<int?> linkedIncomeTransactionId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isVoided = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SavingsMovementsCompanion.insert(
                id: id,
                goalId: goalId,
                walletId: walletId,
                type: type,
                amount: amount,
                movementDate: movementDate,
                transferId: transferId,
                isLegacyVirtual: isLegacyVirtual,
                linkedIncomeTransactionId: linkedIncomeTransactionId,
                note: note,
                isVoided: isVoided,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsMovementsTable, SavingsMovementEntry>(
                    table,
                  ),
                  $$SavingsMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                goalId = false,
                walletId = false,
                transferId = false,
                linkedIncomeTransactionId = false,
                savingsIncomeReminderEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (savingsIncomeReminderEventsRefs)
                      db.savingsIncomeReminderEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (goalId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.goalId,
                                    referencedTable:
                                        $$SavingsMovementsTableReferences
                                            ._goalIdTable(db),
                                    referencedColumn:
                                        $$SavingsMovementsTableReferences
                                            ._goalIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (walletId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.walletId,
                                    referencedTable:
                                        $$SavingsMovementsTableReferences
                                            ._walletIdTable(db),
                                    referencedColumn:
                                        $$SavingsMovementsTableReferences
                                            ._walletIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (transferId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.transferId,
                                    referencedTable:
                                        $$SavingsMovementsTableReferences
                                            ._transferIdTable(db),
                                    referencedColumn:
                                        $$SavingsMovementsTableReferences
                                            ._transferIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (linkedIncomeTransactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn:
                                        table.linkedIncomeTransactionId,
                                    referencedTable:
                                        $$SavingsMovementsTableReferences
                                            ._linkedIncomeTransactionIdTable(
                                              db,
                                            ),
                                    referencedColumn:
                                        $$SavingsMovementsTableReferences
                                            ._linkedIncomeTransactionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (savingsIncomeReminderEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          SavingsMovementEntry,
                          $SavingsMovementsTable,
                          SavingsIncomeReminderEventEntry,
                          $SavingsIncomeReminderEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavingsMovementsTableReferences
                              ._savingsIncomeReminderEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavingsMovementsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsIncomeReminderEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'savings_movement_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SavingsMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingsMovementsTable,
      SavingsMovementEntry,
      $$SavingsMovementsTableFilterComposer,
      $$SavingsMovementsTableOrderingComposer,
      $$SavingsMovementsTableAnnotationComposer,
      $$SavingsMovementsTableCreateCompanionBuilder,
      $$SavingsMovementsTableUpdateCompanionBuilder,
      (SavingsMovementEntry, $$SavingsMovementsTableReferences),
      SavingsMovementEntry,
      PrefetchHooks Function({
        bool goalId,
        bool walletId,
        bool transferId,
        bool linkedIncomeTransactionId,
        bool savingsIncomeReminderEventsRefs,
      })
    >;
typedef $$SavingsIncomeReminderEventsTableCreateCompanionBuilder =
    SavingsIncomeReminderEventsCompanion Function({
      Value<int> id,
      required int incomeTransactionId,
      required String outcome,
      Value<int?> savingsMovementId,
      Value<DateTime> handledAt,
    });
typedef $$SavingsIncomeReminderEventsTableUpdateCompanionBuilder =
    SavingsIncomeReminderEventsCompanion Function({
      Value<int> id,
      Value<int> incomeTransactionId,
      Value<String> outcome,
      Value<int?> savingsMovementId,
      Value<DateTime> handledAt,
    });

final class $$SavingsIncomeReminderEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SavingsIncomeReminderEventsTable,
          SavingsIncomeReminderEventEntry
        > {
  $$SavingsIncomeReminderEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TransactionsTable _incomeTransactionIdTable(
    _$AppDatabase db,
  ) => db.transactions.createAlias(
    'savings_income_reminder_events__income_transaction_id__transactions__id',
  );

  $$TransactionsTableProcessedTableManager get incomeTransactionId {
    final $_column = $_itemColumn<int>('income_transaction_id')!;

    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incomeTransactionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SavingsMovementsTable _savingsMovementIdTable(
    _$AppDatabase db,
  ) => db.savingsMovements.createAlias(
    'savings_income_reminder_events__savings_movement_id__savings_movements__id',
  );

  $$SavingsMovementsTableProcessedTableManager? get savingsMovementId {
    final $_column = $_itemColumn<int>('savings_movement_id');
    if ($_column == null) return null;
    final manager = $$SavingsMovementsTableTableManager(
      $_db,
      $_db.savingsMovements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_savingsMovementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavingsIncomeReminderEventsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsIncomeReminderEventsTable> {
  $$SavingsIncomeReminderEventsTableFilterComposer({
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

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get handledAt => $composableBuilder(
    column: $table.handledAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get incomeTransactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsMovementsTableFilterComposer get savingsMovementId {
    final $$SavingsMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsMovementId,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableFilterComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsIncomeReminderEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsIncomeReminderEventsTable> {
  $$SavingsIncomeReminderEventsTableOrderingComposer({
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

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get handledAt => $composableBuilder(
    column: $table.handledAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get incomeTransactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsMovementsTableOrderingComposer get savingsMovementId {
    final $$SavingsMovementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsMovementId,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsIncomeReminderEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsIncomeReminderEventsTable> {
  $$SavingsIncomeReminderEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get handledAt =>
      $composableBuilder(column: $table.handledAt, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get incomeTransactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SavingsMovementsTableAnnotationComposer get savingsMovementId {
    final $$SavingsMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savingsMovementId,
      referencedTable: $db.savingsMovements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsIncomeReminderEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingsIncomeReminderEventsTable,
          SavingsIncomeReminderEventEntry,
          $$SavingsIncomeReminderEventsTableFilterComposer,
          $$SavingsIncomeReminderEventsTableOrderingComposer,
          $$SavingsIncomeReminderEventsTableAnnotationComposer,
          $$SavingsIncomeReminderEventsTableCreateCompanionBuilder,
          $$SavingsIncomeReminderEventsTableUpdateCompanionBuilder,
          (
            SavingsIncomeReminderEventEntry,
            $$SavingsIncomeReminderEventsTableReferences,
          ),
          SavingsIncomeReminderEventEntry,
          PrefetchHooks Function({
            bool incomeTransactionId,
            bool savingsMovementId,
          })
        > {
  $$SavingsIncomeReminderEventsTableTableManager(
    _$AppDatabase db,
    $SavingsIncomeReminderEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsIncomeReminderEventsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SavingsIncomeReminderEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SavingsIncomeReminderEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> incomeTransactionId = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int?> savingsMovementId = const Value.absent(),
                Value<DateTime> handledAt = const Value.absent(),
              }) => SavingsIncomeReminderEventsCompanion(
                id: id,
                incomeTransactionId: incomeTransactionId,
                outcome: outcome,
                savingsMovementId: savingsMovementId,
                handledAt: handledAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int incomeTransactionId,
                required String outcome,
                Value<int?> savingsMovementId = const Value.absent(),
                Value<DateTime> handledAt = const Value.absent(),
              }) => SavingsIncomeReminderEventsCompanion.insert(
                id: id,
                incomeTransactionId: incomeTransactionId,
                outcome: outcome,
                savingsMovementId: savingsMovementId,
                handledAt: handledAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SavingsIncomeReminderEventsTable,
                    SavingsIncomeReminderEventEntry
                  >(table),
                  $$SavingsIncomeReminderEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({incomeTransactionId = false, savingsMovementId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (incomeTransactionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.incomeTransactionId,
                                referencedTable:
                                    $$SavingsIncomeReminderEventsTableReferences
                                        ._incomeTransactionIdTable(db),
                                referencedColumn:
                                    $$SavingsIncomeReminderEventsTableReferences
                                        ._incomeTransactionIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (savingsMovementId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.savingsMovementId,
                                referencedTable:
                                    $$SavingsIncomeReminderEventsTableReferences
                                        ._savingsMovementIdTable(db),
                                referencedColumn:
                                    $$SavingsIncomeReminderEventsTableReferences
                                        ._savingsMovementIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavingsIncomeReminderEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingsIncomeReminderEventsTable,
      SavingsIncomeReminderEventEntry,
      $$SavingsIncomeReminderEventsTableFilterComposer,
      $$SavingsIncomeReminderEventsTableOrderingComposer,
      $$SavingsIncomeReminderEventsTableAnnotationComposer,
      $$SavingsIncomeReminderEventsTableCreateCompanionBuilder,
      $$SavingsIncomeReminderEventsTableUpdateCompanionBuilder,
      (
        SavingsIncomeReminderEventEntry,
        $$SavingsIncomeReminderEventsTableReferences,
      ),
      SavingsIncomeReminderEventEntry,
      PrefetchHooks Function({bool incomeTransactionId, bool savingsMovementId})
    >;
typedef $$ExpLedgerTableCreateCompanionBuilder =
    ExpLedgerCompanion Function({
      Value<int> id,
      required String eventKey,
      required String sourceEventType,
      Value<int?> sourceRecordId,
      required int expAmount,
      required String rewardCategory,
      Value<String?> rewardMonth,
      Value<DateTime> createdAt,
    });
typedef $$ExpLedgerTableUpdateCompanionBuilder =
    ExpLedgerCompanion Function({
      Value<int> id,
      Value<String> eventKey,
      Value<String> sourceEventType,
      Value<int?> sourceRecordId,
      Value<int> expAmount,
      Value<String> rewardCategory,
      Value<String?> rewardMonth,
      Value<DateTime> createdAt,
    });

class $$ExpLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $ExpLedgerTable> {
  $$ExpLedgerTableFilterComposer({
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

  ColumnFilters<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventType => $composableBuilder(
    column: $table.sourceEventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expAmount => $composableBuilder(
    column: $table.expAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardCategory => $composableBuilder(
    column: $table.rewardCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpLedgerTable> {
  $$ExpLedgerTableOrderingComposer({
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

  ColumnOrderings<String> get eventKey => $composableBuilder(
    column: $table.eventKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventType => $composableBuilder(
    column: $table.sourceEventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expAmount => $composableBuilder(
    column: $table.expAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardCategory => $composableBuilder(
    column: $table.rewardCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpLedgerTable> {
  $$ExpLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventKey =>
      $composableBuilder(column: $table.eventKey, builder: (column) => column);

  GeneratedColumn<String> get sourceEventType => $composableBuilder(
    column: $table.sourceEventType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expAmount =>
      $composableBuilder(column: $table.expAmount, builder: (column) => column);

  GeneratedColumn<String> get rewardCategory => $composableBuilder(
    column: $table.rewardCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpLedgerTable,
          ExpLedgerEntry,
          $$ExpLedgerTableFilterComposer,
          $$ExpLedgerTableOrderingComposer,
          $$ExpLedgerTableAnnotationComposer,
          $$ExpLedgerTableCreateCompanionBuilder,
          $$ExpLedgerTableUpdateCompanionBuilder,
          (
            ExpLedgerEntry,
            BaseReferences<_$AppDatabase, $ExpLedgerTable, ExpLedgerEntry>,
          ),
          ExpLedgerEntry,
          PrefetchHooks Function()
        > {
  $$ExpLedgerTableTableManager(_$AppDatabase db, $ExpLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventKey = const Value.absent(),
                Value<String> sourceEventType = const Value.absent(),
                Value<int?> sourceRecordId = const Value.absent(),
                Value<int> expAmount = const Value.absent(),
                Value<String> rewardCategory = const Value.absent(),
                Value<String?> rewardMonth = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpLedgerCompanion(
                id: id,
                eventKey: eventKey,
                sourceEventType: sourceEventType,
                sourceRecordId: sourceRecordId,
                expAmount: expAmount,
                rewardCategory: rewardCategory,
                rewardMonth: rewardMonth,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventKey,
                required String sourceEventType,
                Value<int?> sourceRecordId = const Value.absent(),
                required int expAmount,
                required String rewardCategory,
                Value<String?> rewardMonth = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpLedgerCompanion.insert(
                id: id,
                eventKey: eventKey,
                sourceEventType: sourceEventType,
                sourceRecordId: sourceRecordId,
                expAmount: expAmount,
                rewardCategory: rewardCategory,
                rewardMonth: rewardMonth,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpLedgerTable, ExpLedgerEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpLedgerTable,
                    ExpLedgerEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpLedgerTable,
      ExpLedgerEntry,
      $$ExpLedgerTableFilterComposer,
      $$ExpLedgerTableOrderingComposer,
      $$ExpLedgerTableAnnotationComposer,
      $$ExpLedgerTableCreateCompanionBuilder,
      $$ExpLedgerTableUpdateCompanionBuilder,
      (
        ExpLedgerEntry,
        BaseReferences<_$AppDatabase, $ExpLedgerTable, ExpLedgerEntry>,
      ),
      ExpLedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$MonthlyIncomeExpBucketsTableCreateCompanionBuilder =
    MonthlyIncomeExpBucketsCompanion Function({
      required String rewardMonth,
      Value<int> eligibleIncomeTotal,
      Value<int> grantedExp,
      Value<int> adjustmentSeq,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$MonthlyIncomeExpBucketsTableUpdateCompanionBuilder =
    MonthlyIncomeExpBucketsCompanion Function({
      Value<String> rewardMonth,
      Value<int> eligibleIncomeTotal,
      Value<int> grantedExp,
      Value<int> adjustmentSeq,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MonthlyIncomeExpBucketsTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyIncomeExpBucketsTable> {
  $$MonthlyIncomeExpBucketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eligibleIncomeTotal => $composableBuilder(
    column: $table.eligibleIncomeTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grantedExp => $composableBuilder(
    column: $table.grantedExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adjustmentSeq => $composableBuilder(
    column: $table.adjustmentSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlyIncomeExpBucketsTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyIncomeExpBucketsTable> {
  $$MonthlyIncomeExpBucketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eligibleIncomeTotal => $composableBuilder(
    column: $table.eligibleIncomeTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grantedExp => $composableBuilder(
    column: $table.grantedExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adjustmentSeq => $composableBuilder(
    column: $table.adjustmentSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyIncomeExpBucketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyIncomeExpBucketsTable> {
  $$MonthlyIncomeExpBucketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get rewardMonth => $composableBuilder(
    column: $table.rewardMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eligibleIncomeTotal => $composableBuilder(
    column: $table.eligibleIncomeTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get grantedExp => $composableBuilder(
    column: $table.grantedExp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get adjustmentSeq => $composableBuilder(
    column: $table.adjustmentSeq,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MonthlyIncomeExpBucketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyIncomeExpBucketsTable,
          MonthlyIncomeExpBucketEntry,
          $$MonthlyIncomeExpBucketsTableFilterComposer,
          $$MonthlyIncomeExpBucketsTableOrderingComposer,
          $$MonthlyIncomeExpBucketsTableAnnotationComposer,
          $$MonthlyIncomeExpBucketsTableCreateCompanionBuilder,
          $$MonthlyIncomeExpBucketsTableUpdateCompanionBuilder,
          (
            MonthlyIncomeExpBucketEntry,
            BaseReferences<
              _$AppDatabase,
              $MonthlyIncomeExpBucketsTable,
              MonthlyIncomeExpBucketEntry
            >,
          ),
          MonthlyIncomeExpBucketEntry,
          PrefetchHooks Function()
        > {
  $$MonthlyIncomeExpBucketsTableTableManager(
    _$AppDatabase db,
    $MonthlyIncomeExpBucketsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyIncomeExpBucketsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MonthlyIncomeExpBucketsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MonthlyIncomeExpBucketsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> rewardMonth = const Value.absent(),
                Value<int> eligibleIncomeTotal = const Value.absent(),
                Value<int> grantedExp = const Value.absent(),
                Value<int> adjustmentSeq = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyIncomeExpBucketsCompanion(
                rewardMonth: rewardMonth,
                eligibleIncomeTotal: eligibleIncomeTotal,
                grantedExp: grantedExp,
                adjustmentSeq: adjustmentSeq,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String rewardMonth,
                Value<int> eligibleIncomeTotal = const Value.absent(),
                Value<int> grantedExp = const Value.absent(),
                Value<int> adjustmentSeq = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyIncomeExpBucketsCompanion.insert(
                rewardMonth: rewardMonth,
                eligibleIncomeTotal: eligibleIncomeTotal,
                grantedExp: grantedExp,
                adjustmentSeq: adjustmentSeq,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MonthlyIncomeExpBucketsTable,
                    MonthlyIncomeExpBucketEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MonthlyIncomeExpBucketsTable,
                    MonthlyIncomeExpBucketEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlyIncomeExpBucketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyIncomeExpBucketsTable,
      MonthlyIncomeExpBucketEntry,
      $$MonthlyIncomeExpBucketsTableFilterComposer,
      $$MonthlyIncomeExpBucketsTableOrderingComposer,
      $$MonthlyIncomeExpBucketsTableAnnotationComposer,
      $$MonthlyIncomeExpBucketsTableCreateCompanionBuilder,
      $$MonthlyIncomeExpBucketsTableUpdateCompanionBuilder,
      (
        MonthlyIncomeExpBucketEntry,
        BaseReferences<
          _$AppDatabase,
          $MonthlyIncomeExpBucketsTable,
          MonthlyIncomeExpBucketEntry
        >,
      ),
      MonthlyIncomeExpBucketEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtBadgeUnlocksTableCreateCompanionBuilder =
    DemonCourtBadgeUnlocksCompanion Function({
      Value<int> rankLevel,
      required String rankSlug,
      required DateTime unlockedAt,
      Value<int> unlockedAtExp,
      Value<DateTime?> popupShownAt,
    });
typedef $$DemonCourtBadgeUnlocksTableUpdateCompanionBuilder =
    DemonCourtBadgeUnlocksCompanion Function({
      Value<int> rankLevel,
      Value<String> rankSlug,
      Value<DateTime> unlockedAt,
      Value<int> unlockedAtExp,
      Value<DateTime?> popupShownAt,
    });

class $$DemonCourtBadgeUnlocksTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtBadgeUnlocksTable> {
  $$DemonCourtBadgeUnlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rankLevel => $composableBuilder(
    column: $table.rankLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rankSlug => $composableBuilder(
    column: $table.rankSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAtExp => $composableBuilder(
    column: $table.unlockedAtExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get popupShownAt => $composableBuilder(
    column: $table.popupShownAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtBadgeUnlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtBadgeUnlocksTable> {
  $$DemonCourtBadgeUnlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rankLevel => $composableBuilder(
    column: $table.rankLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rankSlug => $composableBuilder(
    column: $table.rankSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAtExp => $composableBuilder(
    column: $table.unlockedAtExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get popupShownAt => $composableBuilder(
    column: $table.popupShownAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtBadgeUnlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtBadgeUnlocksTable> {
  $$DemonCourtBadgeUnlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rankLevel =>
      $composableBuilder(column: $table.rankLevel, builder: (column) => column);

  GeneratedColumn<String> get rankSlug =>
      $composableBuilder(column: $table.rankSlug, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlockedAtExp => $composableBuilder(
    column: $table.unlockedAtExp,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get popupShownAt => $composableBuilder(
    column: $table.popupShownAt,
    builder: (column) => column,
  );
}

class $$DemonCourtBadgeUnlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtBadgeUnlocksTable,
          DemonCourtBadgeUnlockEntry,
          $$DemonCourtBadgeUnlocksTableFilterComposer,
          $$DemonCourtBadgeUnlocksTableOrderingComposer,
          $$DemonCourtBadgeUnlocksTableAnnotationComposer,
          $$DemonCourtBadgeUnlocksTableCreateCompanionBuilder,
          $$DemonCourtBadgeUnlocksTableUpdateCompanionBuilder,
          (
            DemonCourtBadgeUnlockEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtBadgeUnlocksTable,
              DemonCourtBadgeUnlockEntry
            >,
          ),
          DemonCourtBadgeUnlockEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtBadgeUnlocksTableTableManager(
    _$AppDatabase db,
    $DemonCourtBadgeUnlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtBadgeUnlocksTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtBadgeUnlocksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtBadgeUnlocksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> rankLevel = const Value.absent(),
                Value<String> rankSlug = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<int> unlockedAtExp = const Value.absent(),
                Value<DateTime?> popupShownAt = const Value.absent(),
              }) => DemonCourtBadgeUnlocksCompanion(
                rankLevel: rankLevel,
                rankSlug: rankSlug,
                unlockedAt: unlockedAt,
                unlockedAtExp: unlockedAtExp,
                popupShownAt: popupShownAt,
              ),
          createCompanionCallback:
              ({
                Value<int> rankLevel = const Value.absent(),
                required String rankSlug,
                required DateTime unlockedAt,
                Value<int> unlockedAtExp = const Value.absent(),
                Value<DateTime?> popupShownAt = const Value.absent(),
              }) => DemonCourtBadgeUnlocksCompanion.insert(
                rankLevel: rankLevel,
                rankSlug: rankSlug,
                unlockedAt: unlockedAt,
                unlockedAtExp: unlockedAtExp,
                popupShownAt: popupShownAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtBadgeUnlocksTable,
                    DemonCourtBadgeUnlockEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtBadgeUnlocksTable,
                    DemonCourtBadgeUnlockEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtBadgeUnlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtBadgeUnlocksTable,
      DemonCourtBadgeUnlockEntry,
      $$DemonCourtBadgeUnlocksTableFilterComposer,
      $$DemonCourtBadgeUnlocksTableOrderingComposer,
      $$DemonCourtBadgeUnlocksTableAnnotationComposer,
      $$DemonCourtBadgeUnlocksTableCreateCompanionBuilder,
      $$DemonCourtBadgeUnlocksTableUpdateCompanionBuilder,
      (
        DemonCourtBadgeUnlockEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtBadgeUnlocksTable,
          DemonCourtBadgeUnlockEntry
        >,
      ),
      DemonCourtBadgeUnlockEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtBackfillRunsTableCreateCompanionBuilder =
    DemonCourtBackfillRunsCompanion Function({
      required String backfillVersion,
      required String status,
      Value<int> historicalExpEarned,
      Value<int> fixedExpEarned,
      Value<int> incomeExpEarned,
      Value<int> previousLifetimeExp,
      Value<int> finalLifetimeExp,
      Value<int> previousRankLevel,
      Value<int> newRankLevel,
      Value<String> newlyUnlockedLevelsCsv,
      Value<int> processedEligibleCount,
      required DateTime completedAt,
      Value<DateTime?> acknowledgedAt,
      Value<int> rowid,
    });
typedef $$DemonCourtBackfillRunsTableUpdateCompanionBuilder =
    DemonCourtBackfillRunsCompanion Function({
      Value<String> backfillVersion,
      Value<String> status,
      Value<int> historicalExpEarned,
      Value<int> fixedExpEarned,
      Value<int> incomeExpEarned,
      Value<int> previousLifetimeExp,
      Value<int> finalLifetimeExp,
      Value<int> previousRankLevel,
      Value<int> newRankLevel,
      Value<String> newlyUnlockedLevelsCsv,
      Value<int> processedEligibleCount,
      Value<DateTime> completedAt,
      Value<DateTime?> acknowledgedAt,
      Value<int> rowid,
    });

class $$DemonCourtBackfillRunsTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtBackfillRunsTable> {
  $$DemonCourtBackfillRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get backfillVersion => $composableBuilder(
    column: $table.backfillVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get historicalExpEarned => $composableBuilder(
    column: $table.historicalExpEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedExpEarned => $composableBuilder(
    column: $table.fixedExpEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incomeExpEarned => $composableBuilder(
    column: $table.incomeExpEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousLifetimeExp => $composableBuilder(
    column: $table.previousLifetimeExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finalLifetimeExp => $composableBuilder(
    column: $table.finalLifetimeExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousRankLevel => $composableBuilder(
    column: $table.previousRankLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newRankLevel => $composableBuilder(
    column: $table.newRankLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newlyUnlockedLevelsCsv => $composableBuilder(
    column: $table.newlyUnlockedLevelsCsv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get processedEligibleCount => $composableBuilder(
    column: $table.processedEligibleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtBackfillRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtBackfillRunsTable> {
  $$DemonCourtBackfillRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get backfillVersion => $composableBuilder(
    column: $table.backfillVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get historicalExpEarned => $composableBuilder(
    column: $table.historicalExpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedExpEarned => $composableBuilder(
    column: $table.fixedExpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incomeExpEarned => $composableBuilder(
    column: $table.incomeExpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousLifetimeExp => $composableBuilder(
    column: $table.previousLifetimeExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finalLifetimeExp => $composableBuilder(
    column: $table.finalLifetimeExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousRankLevel => $composableBuilder(
    column: $table.previousRankLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newRankLevel => $composableBuilder(
    column: $table.newRankLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newlyUnlockedLevelsCsv => $composableBuilder(
    column: $table.newlyUnlockedLevelsCsv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get processedEligibleCount => $composableBuilder(
    column: $table.processedEligibleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtBackfillRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtBackfillRunsTable> {
  $$DemonCourtBackfillRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get backfillVersion => $composableBuilder(
    column: $table.backfillVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get historicalExpEarned => $composableBuilder(
    column: $table.historicalExpEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fixedExpEarned => $composableBuilder(
    column: $table.fixedExpEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incomeExpEarned => $composableBuilder(
    column: $table.incomeExpEarned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousLifetimeExp => $composableBuilder(
    column: $table.previousLifetimeExp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finalLifetimeExp => $composableBuilder(
    column: $table.finalLifetimeExp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousRankLevel => $composableBuilder(
    column: $table.previousRankLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newRankLevel => $composableBuilder(
    column: $table.newRankLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newlyUnlockedLevelsCsv => $composableBuilder(
    column: $table.newlyUnlockedLevelsCsv,
    builder: (column) => column,
  );

  GeneratedColumn<int> get processedEligibleCount => $composableBuilder(
    column: $table.processedEligibleCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => column,
  );
}

class $$DemonCourtBackfillRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtBackfillRunsTable,
          DemonCourtBackfillRunEntry,
          $$DemonCourtBackfillRunsTableFilterComposer,
          $$DemonCourtBackfillRunsTableOrderingComposer,
          $$DemonCourtBackfillRunsTableAnnotationComposer,
          $$DemonCourtBackfillRunsTableCreateCompanionBuilder,
          $$DemonCourtBackfillRunsTableUpdateCompanionBuilder,
          (
            DemonCourtBackfillRunEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtBackfillRunsTable,
              DemonCourtBackfillRunEntry
            >,
          ),
          DemonCourtBackfillRunEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtBackfillRunsTableTableManager(
    _$AppDatabase db,
    $DemonCourtBackfillRunsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtBackfillRunsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtBackfillRunsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtBackfillRunsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> backfillVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> historicalExpEarned = const Value.absent(),
                Value<int> fixedExpEarned = const Value.absent(),
                Value<int> incomeExpEarned = const Value.absent(),
                Value<int> previousLifetimeExp = const Value.absent(),
                Value<int> finalLifetimeExp = const Value.absent(),
                Value<int> previousRankLevel = const Value.absent(),
                Value<int> newRankLevel = const Value.absent(),
                Value<String> newlyUnlockedLevelsCsv = const Value.absent(),
                Value<int> processedEligibleCount = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<DateTime?> acknowledgedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtBackfillRunsCompanion(
                backfillVersion: backfillVersion,
                status: status,
                historicalExpEarned: historicalExpEarned,
                fixedExpEarned: fixedExpEarned,
                incomeExpEarned: incomeExpEarned,
                previousLifetimeExp: previousLifetimeExp,
                finalLifetimeExp: finalLifetimeExp,
                previousRankLevel: previousRankLevel,
                newRankLevel: newRankLevel,
                newlyUnlockedLevelsCsv: newlyUnlockedLevelsCsv,
                processedEligibleCount: processedEligibleCount,
                completedAt: completedAt,
                acknowledgedAt: acknowledgedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String backfillVersion,
                required String status,
                Value<int> historicalExpEarned = const Value.absent(),
                Value<int> fixedExpEarned = const Value.absent(),
                Value<int> incomeExpEarned = const Value.absent(),
                Value<int> previousLifetimeExp = const Value.absent(),
                Value<int> finalLifetimeExp = const Value.absent(),
                Value<int> previousRankLevel = const Value.absent(),
                Value<int> newRankLevel = const Value.absent(),
                Value<String> newlyUnlockedLevelsCsv = const Value.absent(),
                Value<int> processedEligibleCount = const Value.absent(),
                required DateTime completedAt,
                Value<DateTime?> acknowledgedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtBackfillRunsCompanion.insert(
                backfillVersion: backfillVersion,
                status: status,
                historicalExpEarned: historicalExpEarned,
                fixedExpEarned: fixedExpEarned,
                incomeExpEarned: incomeExpEarned,
                previousLifetimeExp: previousLifetimeExp,
                finalLifetimeExp: finalLifetimeExp,
                previousRankLevel: previousRankLevel,
                newRankLevel: newRankLevel,
                newlyUnlockedLevelsCsv: newlyUnlockedLevelsCsv,
                processedEligibleCount: processedEligibleCount,
                completedAt: completedAt,
                acknowledgedAt: acknowledgedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtBackfillRunsTable,
                    DemonCourtBackfillRunEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtBackfillRunsTable,
                    DemonCourtBackfillRunEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtBackfillRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtBackfillRunsTable,
      DemonCourtBackfillRunEntry,
      $$DemonCourtBackfillRunsTableFilterComposer,
      $$DemonCourtBackfillRunsTableOrderingComposer,
      $$DemonCourtBackfillRunsTableAnnotationComposer,
      $$DemonCourtBackfillRunsTableCreateCompanionBuilder,
      $$DemonCourtBackfillRunsTableUpdateCompanionBuilder,
      (
        DemonCourtBackfillRunEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtBackfillRunsTable,
          DemonCourtBackfillRunEntry
        >,
      ),
      DemonCourtBackfillRunEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtQuestRecordsTableCreateCompanionBuilder =
    DemonCourtQuestRecordsCompanion Function({
      required String instanceKey,
      required String questId,
      required String periodType,
      required String periodKey,
      Value<int> progress,
      required int target,
      required int rewardExp,
      Value<DateTime?> completedAt,
      Value<DateTime?> claimedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DemonCourtQuestRecordsTableUpdateCompanionBuilder =
    DemonCourtQuestRecordsCompanion Function({
      Value<String> instanceKey,
      Value<String> questId,
      Value<String> periodType,
      Value<String> periodKey,
      Value<int> progress,
      Value<int> target,
      Value<int> rewardExp,
      Value<DateTime?> completedAt,
      Value<DateTime?> claimedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DemonCourtQuestRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtQuestRecordsTable> {
  $$DemonCourtQuestRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get instanceKey => $composableBuilder(
    column: $table.instanceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardExp => $composableBuilder(
    column: $table.rewardExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get claimedAt => $composableBuilder(
    column: $table.claimedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtQuestRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtQuestRecordsTable> {
  $$DemonCourtQuestRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get instanceKey => $composableBuilder(
    column: $table.instanceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questId => $composableBuilder(
    column: $table.questId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodKey => $composableBuilder(
    column: $table.periodKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardExp => $composableBuilder(
    column: $table.rewardExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get claimedAt => $composableBuilder(
    column: $table.claimedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtQuestRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtQuestRecordsTable> {
  $$DemonCourtQuestRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get instanceKey => $composableBuilder(
    column: $table.instanceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questId =>
      $composableBuilder(column: $table.questId, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodKey =>
      $composableBuilder(column: $table.periodKey, builder: (column) => column);

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get rewardExp =>
      $composableBuilder(column: $table.rewardExp, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get claimedAt =>
      $composableBuilder(column: $table.claimedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DemonCourtQuestRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtQuestRecordsTable,
          DemonCourtQuestRecordEntry,
          $$DemonCourtQuestRecordsTableFilterComposer,
          $$DemonCourtQuestRecordsTableOrderingComposer,
          $$DemonCourtQuestRecordsTableAnnotationComposer,
          $$DemonCourtQuestRecordsTableCreateCompanionBuilder,
          $$DemonCourtQuestRecordsTableUpdateCompanionBuilder,
          (
            DemonCourtQuestRecordEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtQuestRecordsTable,
              DemonCourtQuestRecordEntry
            >,
          ),
          DemonCourtQuestRecordEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtQuestRecordsTableTableManager(
    _$AppDatabase db,
    $DemonCourtQuestRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtQuestRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtQuestRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtQuestRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> instanceKey = const Value.absent(),
                Value<String> questId = const Value.absent(),
                Value<String> periodType = const Value.absent(),
                Value<String> periodKey = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> rewardExp = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> claimedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtQuestRecordsCompanion(
                instanceKey: instanceKey,
                questId: questId,
                periodType: periodType,
                periodKey: periodKey,
                progress: progress,
                target: target,
                rewardExp: rewardExp,
                completedAt: completedAt,
                claimedAt: claimedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String instanceKey,
                required String questId,
                required String periodType,
                required String periodKey,
                Value<int> progress = const Value.absent(),
                required int target,
                required int rewardExp,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> claimedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtQuestRecordsCompanion.insert(
                instanceKey: instanceKey,
                questId: questId,
                periodType: periodType,
                periodKey: periodKey,
                progress: progress,
                target: target,
                rewardExp: rewardExp,
                completedAt: completedAt,
                claimedAt: claimedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtQuestRecordsTable,
                    DemonCourtQuestRecordEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtQuestRecordsTable,
                    DemonCourtQuestRecordEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtQuestRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtQuestRecordsTable,
      DemonCourtQuestRecordEntry,
      $$DemonCourtQuestRecordsTableFilterComposer,
      $$DemonCourtQuestRecordsTableOrderingComposer,
      $$DemonCourtQuestRecordsTableAnnotationComposer,
      $$DemonCourtQuestRecordsTableCreateCompanionBuilder,
      $$DemonCourtQuestRecordsTableUpdateCompanionBuilder,
      (
        DemonCourtQuestRecordEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtQuestRecordsTable,
          DemonCourtQuestRecordEntry
        >,
      ),
      DemonCourtQuestRecordEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtAchievementsTableCreateCompanionBuilder =
    DemonCourtAchievementsCompanion Function({
      required String achievementId,
      required String category,
      Value<int> rewardExp,
      Value<int> progressValue,
      required DateTime unlockedAt,
      Value<int> rowid,
    });
typedef $$DemonCourtAchievementsTableUpdateCompanionBuilder =
    DemonCourtAchievementsCompanion Function({
      Value<String> achievementId,
      Value<String> category,
      Value<int> rewardExp,
      Value<int> progressValue,
      Value<DateTime> unlockedAt,
      Value<int> rowid,
    });

class $$DemonCourtAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtAchievementsTable> {
  $$DemonCourtAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardExp => $composableBuilder(
    column: $table.rewardExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtAchievementsTable> {
  $$DemonCourtAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardExp => $composableBuilder(
    column: $table.rewardExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtAchievementsTable> {
  $$DemonCourtAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get rewardExp =>
      $composableBuilder(column: $table.rewardExp, builder: (column) => column);

  GeneratedColumn<int> get progressValue => $composableBuilder(
    column: $table.progressValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$DemonCourtAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtAchievementsTable,
          DemonCourtAchievementEntry,
          $$DemonCourtAchievementsTableFilterComposer,
          $$DemonCourtAchievementsTableOrderingComposer,
          $$DemonCourtAchievementsTableAnnotationComposer,
          $$DemonCourtAchievementsTableCreateCompanionBuilder,
          $$DemonCourtAchievementsTableUpdateCompanionBuilder,
          (
            DemonCourtAchievementEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtAchievementsTable,
              DemonCourtAchievementEntry
            >,
          ),
          DemonCourtAchievementEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtAchievementsTableTableManager(
    _$AppDatabase db,
    $DemonCourtAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtAchievementsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtAchievementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtAchievementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> rewardExp = const Value.absent(),
                Value<int> progressValue = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtAchievementsCompanion(
                achievementId: achievementId,
                category: category,
                rewardExp: rewardExp,
                progressValue: progressValue,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required String category,
                Value<int> rewardExp = const Value.absent(),
                Value<int> progressValue = const Value.absent(),
                required DateTime unlockedAt,
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtAchievementsCompanion.insert(
                achievementId: achievementId,
                category: category,
                rewardExp: rewardExp,
                progressValue: progressValue,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtAchievementsTable,
                    DemonCourtAchievementEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtAchievementsTable,
                    DemonCourtAchievementEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtAchievementsTable,
      DemonCourtAchievementEntry,
      $$DemonCourtAchievementsTableFilterComposer,
      $$DemonCourtAchievementsTableOrderingComposer,
      $$DemonCourtAchievementsTableAnnotationComposer,
      $$DemonCourtAchievementsTableCreateCompanionBuilder,
      $$DemonCourtAchievementsTableUpdateCompanionBuilder,
      (
        DemonCourtAchievementEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtAchievementsTable,
          DemonCourtAchievementEntry
        >,
      ),
      DemonCourtAchievementEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtStreakDaysTableCreateCompanionBuilder =
    DemonCourtStreakDaysCompanion Function({
      required String dateKey,
      required String triggerSource,
      required DateTime qualifiedAt,
      Value<int> rowid,
    });
typedef $$DemonCourtStreakDaysTableUpdateCompanionBuilder =
    DemonCourtStreakDaysCompanion Function({
      Value<String> dateKey,
      Value<String> triggerSource,
      Value<DateTime> qualifiedAt,
      Value<int> rowid,
    });

class $$DemonCourtStreakDaysTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakDaysTable> {
  $$DemonCourtStreakDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get qualifiedAt => $composableBuilder(
    column: $table.qualifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtStreakDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakDaysTable> {
  $$DemonCourtStreakDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get qualifiedAt => $composableBuilder(
    column: $table.qualifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtStreakDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakDaysTable> {
  $$DemonCourtStreakDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get triggerSource => $composableBuilder(
    column: $table.triggerSource,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get qualifiedAt => $composableBuilder(
    column: $table.qualifiedAt,
    builder: (column) => column,
  );
}

class $$DemonCourtStreakDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtStreakDaysTable,
          DemonCourtStreakDayEntry,
          $$DemonCourtStreakDaysTableFilterComposer,
          $$DemonCourtStreakDaysTableOrderingComposer,
          $$DemonCourtStreakDaysTableAnnotationComposer,
          $$DemonCourtStreakDaysTableCreateCompanionBuilder,
          $$DemonCourtStreakDaysTableUpdateCompanionBuilder,
          (
            DemonCourtStreakDayEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtStreakDaysTable,
              DemonCourtStreakDayEntry
            >,
          ),
          DemonCourtStreakDayEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtStreakDaysTableTableManager(
    _$AppDatabase db,
    $DemonCourtStreakDaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtStreakDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemonCourtStreakDaysTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtStreakDaysTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<String> triggerSource = const Value.absent(),
                Value<DateTime> qualifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtStreakDaysCompanion(
                dateKey: dateKey,
                triggerSource: triggerSource,
                qualifiedAt: qualifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required String triggerSource,
                required DateTime qualifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => DemonCourtStreakDaysCompanion.insert(
                dateKey: dateKey,
                triggerSource: triggerSource,
                qualifiedAt: qualifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtStreakDaysTable,
                    DemonCourtStreakDayEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtStreakDaysTable,
                    DemonCourtStreakDayEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtStreakDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtStreakDaysTable,
      DemonCourtStreakDayEntry,
      $$DemonCourtStreakDaysTableFilterComposer,
      $$DemonCourtStreakDaysTableOrderingComposer,
      $$DemonCourtStreakDaysTableAnnotationComposer,
      $$DemonCourtStreakDaysTableCreateCompanionBuilder,
      $$DemonCourtStreakDaysTableUpdateCompanionBuilder,
      (
        DemonCourtStreakDayEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtStreakDaysTable,
          DemonCourtStreakDayEntry
        >,
      ),
      DemonCourtStreakDayEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtStreakStateTableCreateCompanionBuilder =
    DemonCourtStreakStateCompanion Function({
      Value<int> id,
      Value<int> currentStreak,
      Value<int> bestStreak,
      Value<String?> lastQualifyingDate,
      Value<DateTime> updatedAt,
    });
typedef $$DemonCourtStreakStateTableUpdateCompanionBuilder =
    DemonCourtStreakStateCompanion Function({
      Value<int> id,
      Value<int> currentStreak,
      Value<int> bestStreak,
      Value<String?> lastQualifyingDate,
      Value<DateTime> updatedAt,
    });

class $$DemonCourtStreakStateTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakStateTable> {
  $$DemonCourtStreakStateTableFilterComposer({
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

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastQualifyingDate => $composableBuilder(
    column: $table.lastQualifyingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtStreakStateTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakStateTable> {
  $$DemonCourtStreakStateTableOrderingComposer({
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

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastQualifyingDate => $composableBuilder(
    column: $table.lastQualifyingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtStreakStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtStreakStateTable> {
  $$DemonCourtStreakStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestStreak => $composableBuilder(
    column: $table.bestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastQualifyingDate => $composableBuilder(
    column: $table.lastQualifyingDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DemonCourtStreakStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtStreakStateTable,
          DemonCourtStreakStateEntry,
          $$DemonCourtStreakStateTableFilterComposer,
          $$DemonCourtStreakStateTableOrderingComposer,
          $$DemonCourtStreakStateTableAnnotationComposer,
          $$DemonCourtStreakStateTableCreateCompanionBuilder,
          $$DemonCourtStreakStateTableUpdateCompanionBuilder,
          (
            DemonCourtStreakStateEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtStreakStateTable,
              DemonCourtStreakStateEntry
            >,
          ),
          DemonCourtStreakStateEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtStreakStateTableTableManager(
    _$AppDatabase db,
    $DemonCourtStreakStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtStreakStateTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtStreakStateTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtStreakStateTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
                Value<String?> lastQualifyingDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DemonCourtStreakStateCompanion(
                id: id,
                currentStreak: currentStreak,
                bestStreak: bestStreak,
                lastQualifyingDate: lastQualifyingDate,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> bestStreak = const Value.absent(),
                Value<String?> lastQualifyingDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DemonCourtStreakStateCompanion.insert(
                id: id,
                currentStreak: currentStreak,
                bestStreak: bestStreak,
                lastQualifyingDate: lastQualifyingDate,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtStreakStateTable,
                    DemonCourtStreakStateEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtStreakStateTable,
                    DemonCourtStreakStateEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtStreakStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtStreakStateTable,
      DemonCourtStreakStateEntry,
      $$DemonCourtStreakStateTableFilterComposer,
      $$DemonCourtStreakStateTableOrderingComposer,
      $$DemonCourtStreakStateTableAnnotationComposer,
      $$DemonCourtStreakStateTableCreateCompanionBuilder,
      $$DemonCourtStreakStateTableUpdateCompanionBuilder,
      (
        DemonCourtStreakStateEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtStreakStateTable,
          DemonCourtStreakStateEntry
        >,
      ),
      DemonCourtStreakStateEntry,
      PrefetchHooks Function()
    >;
typedef $$DemonCourtProfileCosmeticsTableCreateCompanionBuilder =
    DemonCourtProfileCosmeticsCompanion Function({
      Value<int> id,
      Value<String?> equippedTitleId,
      Value<String?> featuredAchievementId,
      Value<String?> selectedFrameId,
      Value<DateTime> updatedAt,
    });
typedef $$DemonCourtProfileCosmeticsTableUpdateCompanionBuilder =
    DemonCourtProfileCosmeticsCompanion Function({
      Value<int> id,
      Value<String?> equippedTitleId,
      Value<String?> featuredAchievementId,
      Value<String?> selectedFrameId,
      Value<DateTime> updatedAt,
    });

class $$DemonCourtProfileCosmeticsTableFilterComposer
    extends Composer<_$AppDatabase, $DemonCourtProfileCosmeticsTable> {
  $$DemonCourtProfileCosmeticsTableFilterComposer({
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

  ColumnFilters<String> get equippedTitleId => $composableBuilder(
    column: $table.equippedTitleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featuredAchievementId => $composableBuilder(
    column: $table.featuredAchievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedFrameId => $composableBuilder(
    column: $table.selectedFrameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemonCourtProfileCosmeticsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemonCourtProfileCosmeticsTable> {
  $$DemonCourtProfileCosmeticsTableOrderingComposer({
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

  ColumnOrderings<String> get equippedTitleId => $composableBuilder(
    column: $table.equippedTitleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featuredAchievementId => $composableBuilder(
    column: $table.featuredAchievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedFrameId => $composableBuilder(
    column: $table.selectedFrameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemonCourtProfileCosmeticsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemonCourtProfileCosmeticsTable> {
  $$DemonCourtProfileCosmeticsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get equippedTitleId => $composableBuilder(
    column: $table.equippedTitleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get featuredAchievementId => $composableBuilder(
    column: $table.featuredAchievementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedFrameId => $composableBuilder(
    column: $table.selectedFrameId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DemonCourtProfileCosmeticsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemonCourtProfileCosmeticsTable,
          DemonCourtProfileCosmeticEntry,
          $$DemonCourtProfileCosmeticsTableFilterComposer,
          $$DemonCourtProfileCosmeticsTableOrderingComposer,
          $$DemonCourtProfileCosmeticsTableAnnotationComposer,
          $$DemonCourtProfileCosmeticsTableCreateCompanionBuilder,
          $$DemonCourtProfileCosmeticsTableUpdateCompanionBuilder,
          (
            DemonCourtProfileCosmeticEntry,
            BaseReferences<
              _$AppDatabase,
              $DemonCourtProfileCosmeticsTable,
              DemonCourtProfileCosmeticEntry
            >,
          ),
          DemonCourtProfileCosmeticEntry,
          PrefetchHooks Function()
        > {
  $$DemonCourtProfileCosmeticsTableTableManager(
    _$AppDatabase db,
    $DemonCourtProfileCosmeticsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemonCourtProfileCosmeticsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DemonCourtProfileCosmeticsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DemonCourtProfileCosmeticsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> equippedTitleId = const Value.absent(),
                Value<String?> featuredAchievementId = const Value.absent(),
                Value<String?> selectedFrameId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DemonCourtProfileCosmeticsCompanion(
                id: id,
                equippedTitleId: equippedTitleId,
                featuredAchievementId: featuredAchievementId,
                selectedFrameId: selectedFrameId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> equippedTitleId = const Value.absent(),
                Value<String?> featuredAchievementId = const Value.absent(),
                Value<String?> selectedFrameId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DemonCourtProfileCosmeticsCompanion.insert(
                id: id,
                equippedTitleId: equippedTitleId,
                featuredAchievementId: featuredAchievementId,
                selectedFrameId: selectedFrameId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DemonCourtProfileCosmeticsTable,
                    DemonCourtProfileCosmeticEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemonCourtProfileCosmeticsTable,
                    DemonCourtProfileCosmeticEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemonCourtProfileCosmeticsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemonCourtProfileCosmeticsTable,
      DemonCourtProfileCosmeticEntry,
      $$DemonCourtProfileCosmeticsTableFilterComposer,
      $$DemonCourtProfileCosmeticsTableOrderingComposer,
      $$DemonCourtProfileCosmeticsTableAnnotationComposer,
      $$DemonCourtProfileCosmeticsTableCreateCompanionBuilder,
      $$DemonCourtProfileCosmeticsTableUpdateCompanionBuilder,
      (
        DemonCourtProfileCosmeticEntry,
        BaseReferences<
          _$AppDatabase,
          $DemonCourtProfileCosmeticsTable,
          DemonCourtProfileCosmeticEntry
        >,
      ),
      DemonCourtProfileCosmeticEntry,
      PrefetchHooks Function()
    >;
typedef $$BikeProfilesTableCreateCompanionBuilder =
    BikeProfilesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> plateNumber,
      required double initialOdometerKm,
      required DateTime initialReadingAt,
      required double currentConfirmedOdometerKm,
      required double lastConfirmedOdometerKm,
      required DateTime lastCheckpointAt,
      Value<bool> reminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> reminderFrequencyDays,
      Value<int> snoozeHours,
      Value<DateTime?> nextReminderAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$BikeProfilesTableUpdateCompanionBuilder =
    BikeProfilesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> plateNumber,
      Value<double> initialOdometerKm,
      Value<DateTime> initialReadingAt,
      Value<double> currentConfirmedOdometerKm,
      Value<double> lastConfirmedOdometerKm,
      Value<DateTime> lastCheckpointAt,
      Value<bool> reminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> reminderFrequencyDays,
      Value<int> snoozeHours,
      Value<DateTime?> nextReminderAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BikeProfilesTableReferences
    extends
        BaseReferences<_$AppDatabase, $BikeProfilesTable, BikeProfileEntry> {
  $$BikeProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $BikeOdometerCheckpointsTable,
    List<BikeOdometerCheckpointEntry>
  >
  _bikeOdometerCheckpointsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bikeOdometerCheckpoints,
        aliasName: 'bike_profiles__id__bike_odometer_checkpoints__bike_id',
      );

  $$BikeOdometerCheckpointsTableProcessedTableManager
  get bikeOdometerCheckpointsRefs {
    final manager = $$BikeOdometerCheckpointsTableTableManager(
      $_db,
      $_db.bikeOdometerCheckpoints,
    ).filter((f) => f.bikeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bikeOdometerCheckpointsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BikeGpsRidesTable, List<BikeGpsRideEntry>>
  _bikeGpsRidesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bikeGpsRides,
    aliasName: 'bike_profiles__id__bike_gps_rides__bike_id',
  );

  $$BikeGpsRidesTableProcessedTableManager get bikeGpsRidesRefs {
    final manager = $$BikeGpsRidesTableTableManager(
      $_db,
      $_db.bikeGpsRides,
    ).filter((f) => f.bikeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bikeGpsRidesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BikeMaintenanceSchedulesTable,
    List<BikeMaintenanceScheduleEntry>
  >
  _bikeMaintenanceSchedulesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bikeMaintenanceSchedules,
        aliasName: 'bike_profiles__id__bike_maintenance_schedules__bike_id',
      );

  $$BikeMaintenanceSchedulesTableProcessedTableManager
  get bikeMaintenanceSchedulesRefs {
    final manager = $$BikeMaintenanceSchedulesTableTableManager(
      $_db,
      $_db.bikeMaintenanceSchedules,
    ).filter((f) => f.bikeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bikeMaintenanceSchedulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BikeMaintenanceLogsTable,
    List<BikeMaintenanceLogEntry>
  >
  _bikeMaintenanceLogsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bikeMaintenanceLogs,
        aliasName: 'bike_profiles__id__bike_maintenance_logs__bike_id',
      );

  $$BikeMaintenanceLogsTableProcessedTableManager get bikeMaintenanceLogsRefs {
    final manager = $$BikeMaintenanceLogsTableTableManager(
      $_db,
      $_db.bikeMaintenanceLogs,
    ).filter((f) => f.bikeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bikeMaintenanceLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BikeProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $BikeProfilesTable> {
  $$BikeProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get initialOdometerKm => $composableBuilder(
    column: $table.initialOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get initialReadingAt => $composableBuilder(
    column: $table.initialReadingAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentConfirmedOdometerKm => $composableBuilder(
    column: $table.currentConfirmedOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastConfirmedOdometerKm => $composableBuilder(
    column: $table.lastConfirmedOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeHours => $composableBuilder(
    column: $table.snoozeHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReminderAt => $composableBuilder(
    column: $table.nextReminderAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bikeOdometerCheckpointsRefs(
    Expression<bool> Function($$BikeOdometerCheckpointsTableFilterComposer f) f,
  ) {
    final $$BikeOdometerCheckpointsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeOdometerCheckpoints,
          getReferencedColumn: (t) => t.bikeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeOdometerCheckpointsTableFilterComposer(
                $db: $db,
                $table: $db.bikeOdometerCheckpoints,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> bikeGpsRidesRefs(
    Expression<bool> Function($$BikeGpsRidesTableFilterComposer f) f,
  ) {
    final $$BikeGpsRidesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bikeGpsRides,
      getReferencedColumn: (t) => t.bikeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeGpsRidesTableFilterComposer(
            $db: $db,
            $table: $db.bikeGpsRides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bikeMaintenanceSchedulesRefs(
    Expression<bool> Function($$BikeMaintenanceSchedulesTableFilterComposer f)
    f,
  ) {
    final $$BikeMaintenanceSchedulesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeMaintenanceSchedules,
          getReferencedColumn: (t) => t.bikeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceSchedulesTableFilterComposer(
                $db: $db,
                $table: $db.bikeMaintenanceSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> bikeMaintenanceLogsRefs(
    Expression<bool> Function($$BikeMaintenanceLogsTableFilterComposer f) f,
  ) {
    final $$BikeMaintenanceLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bikeMaintenanceLogs,
      getReferencedColumn: (t) => t.bikeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeMaintenanceLogsTableFilterComposer(
            $db: $db,
            $table: $db.bikeMaintenanceLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BikeProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $BikeProfilesTable> {
  $$BikeProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get initialOdometerKm => $composableBuilder(
    column: $table.initialOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get initialReadingAt => $composableBuilder(
    column: $table.initialReadingAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentConfirmedOdometerKm => $composableBuilder(
    column: $table.currentConfirmedOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastConfirmedOdometerKm => $composableBuilder(
    column: $table.lastConfirmedOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeHours => $composableBuilder(
    column: $table.snoozeHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReminderAt => $composableBuilder(
    column: $table.nextReminderAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BikeProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikeProfilesTable> {
  $$BikeProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get initialOdometerKm => $composableBuilder(
    column: $table.initialOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get initialReadingAt => $composableBuilder(
    column: $table.initialReadingAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentConfirmedOdometerKm => $composableBuilder(
    column: $table.currentConfirmedOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastConfirmedOdometerKm => $composableBuilder(
    column: $table.lastConfirmedOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCheckpointAt => $composableBuilder(
    column: $table.lastCheckpointAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeHours => $composableBuilder(
    column: $table.snoozeHours,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReminderAt => $composableBuilder(
    column: $table.nextReminderAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> bikeOdometerCheckpointsRefs<T extends Object>(
    Expression<T> Function($$BikeOdometerCheckpointsTableAnnotationComposer a)
    f,
  ) {
    final $$BikeOdometerCheckpointsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeOdometerCheckpoints,
          getReferencedColumn: (t) => t.bikeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeOdometerCheckpointsTableAnnotationComposer(
                $db: $db,
                $table: $db.bikeOdometerCheckpoints,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bikeGpsRidesRefs<T extends Object>(
    Expression<T> Function($$BikeGpsRidesTableAnnotationComposer a) f,
  ) {
    final $$BikeGpsRidesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bikeGpsRides,
      getReferencedColumn: (t) => t.bikeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeGpsRidesTableAnnotationComposer(
            $db: $db,
            $table: $db.bikeGpsRides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bikeMaintenanceSchedulesRefs<T extends Object>(
    Expression<T> Function($$BikeMaintenanceSchedulesTableAnnotationComposer a)
    f,
  ) {
    final $$BikeMaintenanceSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeMaintenanceSchedules,
          getReferencedColumn: (t) => t.bikeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.bikeMaintenanceSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bikeMaintenanceLogsRefs<T extends Object>(
    Expression<T> Function($$BikeMaintenanceLogsTableAnnotationComposer a) f,
  ) {
    final $$BikeMaintenanceLogsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeMaintenanceLogs,
          getReferencedColumn: (t) => t.bikeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceLogsTableAnnotationComposer(
                $db: $db,
                $table: $db.bikeMaintenanceLogs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BikeProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BikeProfilesTable,
          BikeProfileEntry,
          $$BikeProfilesTableFilterComposer,
          $$BikeProfilesTableOrderingComposer,
          $$BikeProfilesTableAnnotationComposer,
          $$BikeProfilesTableCreateCompanionBuilder,
          $$BikeProfilesTableUpdateCompanionBuilder,
          (BikeProfileEntry, $$BikeProfilesTableReferences),
          BikeProfileEntry,
          PrefetchHooks Function({
            bool bikeOdometerCheckpointsRefs,
            bool bikeGpsRidesRefs,
            bool bikeMaintenanceSchedulesRefs,
            bool bikeMaintenanceLogsRefs,
          })
        > {
  $$BikeProfilesTableTableManager(_$AppDatabase db, $BikeProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikeProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BikeProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BikeProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                Value<double> initialOdometerKm = const Value.absent(),
                Value<DateTime> initialReadingAt = const Value.absent(),
                Value<double> currentConfirmedOdometerKm = const Value.absent(),
                Value<double> lastConfirmedOdometerKm = const Value.absent(),
                Value<DateTime> lastCheckpointAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<int> snoozeHours = const Value.absent(),
                Value<DateTime?> nextReminderAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BikeProfilesCompanion(
                id: id,
                name: name,
                plateNumber: plateNumber,
                initialOdometerKm: initialOdometerKm,
                initialReadingAt: initialReadingAt,
                currentConfirmedOdometerKm: currentConfirmedOdometerKm,
                lastConfirmedOdometerKm: lastConfirmedOdometerKm,
                lastCheckpointAt: lastCheckpointAt,
                reminderEnabled: reminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                reminderFrequencyDays: reminderFrequencyDays,
                snoozeHours: snoozeHours,
                nextReminderAt: nextReminderAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                required double initialOdometerKm,
                required DateTime initialReadingAt,
                required double currentConfirmedOdometerKm,
                required double lastConfirmedOdometerKm,
                required DateTime lastCheckpointAt,
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<int> snoozeHours = const Value.absent(),
                Value<DateTime?> nextReminderAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BikeProfilesCompanion.insert(
                id: id,
                name: name,
                plateNumber: plateNumber,
                initialOdometerKm: initialOdometerKm,
                initialReadingAt: initialReadingAt,
                currentConfirmedOdometerKm: currentConfirmedOdometerKm,
                lastConfirmedOdometerKm: lastConfirmedOdometerKm,
                lastCheckpointAt: lastCheckpointAt,
                reminderEnabled: reminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                reminderFrequencyDays: reminderFrequencyDays,
                snoozeHours: snoozeHours,
                nextReminderAt: nextReminderAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BikeProfilesTable, BikeProfileEntry>(table),
                  $$BikeProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bikeOdometerCheckpointsRefs = false,
                bikeGpsRidesRefs = false,
                bikeMaintenanceSchedulesRefs = false,
                bikeMaintenanceLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bikeOdometerCheckpointsRefs) db.bikeOdometerCheckpoints,
                    if (bikeGpsRidesRefs) db.bikeGpsRides,
                    if (bikeMaintenanceSchedulesRefs)
                      db.bikeMaintenanceSchedules,
                    if (bikeMaintenanceLogsRefs) db.bikeMaintenanceLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bikeOdometerCheckpointsRefs)
                        await $_getPrefetchedDataByColumns<
                          BikeProfileEntry,
                          $BikeProfilesTable,
                          BikeOdometerCheckpointEntry,
                          $BikeOdometerCheckpointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BikeProfilesTableReferences
                              ._bikeOdometerCheckpointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BikeProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).bikeOdometerCheckpointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bike_id',
                          typedResults: items,
                        ),
                      if (bikeGpsRidesRefs)
                        await $_getPrefetchedDataByColumns<
                          BikeProfileEntry,
                          $BikeProfilesTable,
                          BikeGpsRideEntry,
                          $BikeGpsRidesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BikeProfilesTableReferences
                              ._bikeGpsRidesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BikeProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).bikeGpsRidesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bike_id',
                          typedResults: items,
                        ),
                      if (bikeMaintenanceSchedulesRefs)
                        await $_getPrefetchedDataByColumns<
                          BikeProfileEntry,
                          $BikeProfilesTable,
                          BikeMaintenanceScheduleEntry,
                          $BikeMaintenanceSchedulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BikeProfilesTableReferences
                              ._bikeMaintenanceSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BikeProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).bikeMaintenanceSchedulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bike_id',
                          typedResults: items,
                        ),
                      if (bikeMaintenanceLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          BikeProfileEntry,
                          $BikeProfilesTable,
                          BikeMaintenanceLogEntry,
                          $BikeMaintenanceLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BikeProfilesTableReferences
                              ._bikeMaintenanceLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BikeProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).bikeMaintenanceLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bike_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BikeProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BikeProfilesTable,
      BikeProfileEntry,
      $$BikeProfilesTableFilterComposer,
      $$BikeProfilesTableOrderingComposer,
      $$BikeProfilesTableAnnotationComposer,
      $$BikeProfilesTableCreateCompanionBuilder,
      $$BikeProfilesTableUpdateCompanionBuilder,
      (BikeProfileEntry, $$BikeProfilesTableReferences),
      BikeProfileEntry,
      PrefetchHooks Function({
        bool bikeOdometerCheckpointsRefs,
        bool bikeGpsRidesRefs,
        bool bikeMaintenanceSchedulesRefs,
        bool bikeMaintenanceLogsRefs,
      })
    >;
typedef $$BikeOdometerCheckpointsTableCreateCompanionBuilder =
    BikeOdometerCheckpointsCompanion Function({
      Value<int> id,
      required int bikeId,
      required double previousReadingKm,
      required double newReadingKm,
      required double distanceDeltaKm,
      required DateTime readingAt,
      required String source,
      Value<String?> dedupKey,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$BikeOdometerCheckpointsTableUpdateCompanionBuilder =
    BikeOdometerCheckpointsCompanion Function({
      Value<int> id,
      Value<int> bikeId,
      Value<double> previousReadingKm,
      Value<double> newReadingKm,
      Value<double> distanceDeltaKm,
      Value<DateTime> readingAt,
      Value<String> source,
      Value<String?> dedupKey,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

final class $$BikeOdometerCheckpointsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BikeOdometerCheckpointsTable,
          BikeOdometerCheckpointEntry
        > {
  $$BikeOdometerCheckpointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BikeProfilesTable _bikeIdTable(_$AppDatabase db) => db.bikeProfiles
      .createAlias('bike_odometer_checkpoints__bike_id__bike_profiles__id');

  $$BikeProfilesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<int>('bike_id')!;

    final manager = $$BikeProfilesTableTableManager(
      $_db,
      $_db.bikeProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BikeOdometerCheckpointsTableFilterComposer
    extends Composer<_$AppDatabase, $BikeOdometerCheckpointsTable> {
  $$BikeOdometerCheckpointsTableFilterComposer({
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

  ColumnFilters<double> get previousReadingKm => $composableBuilder(
    column: $table.previousReadingKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newReadingKm => $composableBuilder(
    column: $table.newReadingKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceDeltaKm => $composableBuilder(
    column: $table.distanceDeltaKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readingAt => $composableBuilder(
    column: $table.readingAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BikeProfilesTableFilterComposer get bikeId {
    final $$BikeProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableFilterComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeOdometerCheckpointsTableOrderingComposer
    extends Composer<_$AppDatabase, $BikeOdometerCheckpointsTable> {
  $$BikeOdometerCheckpointsTableOrderingComposer({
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

  ColumnOrderings<double> get previousReadingKm => $composableBuilder(
    column: $table.previousReadingKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newReadingKm => $composableBuilder(
    column: $table.newReadingKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceDeltaKm => $composableBuilder(
    column: $table.distanceDeltaKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readingAt => $composableBuilder(
    column: $table.readingAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupKey => $composableBuilder(
    column: $table.dedupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BikeProfilesTableOrderingComposer get bikeId {
    final $$BikeProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeOdometerCheckpointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikeOdometerCheckpointsTable> {
  $$BikeOdometerCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get previousReadingKm => $composableBuilder(
    column: $table.previousReadingKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get newReadingKm => $composableBuilder(
    column: $table.newReadingKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceDeltaKm => $composableBuilder(
    column: $table.distanceDeltaKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get readingAt =>
      $composableBuilder(column: $table.readingAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get dedupKey =>
      $composableBuilder(column: $table.dedupKey, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BikeProfilesTableAnnotationComposer get bikeId {
    final $$BikeProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeOdometerCheckpointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BikeOdometerCheckpointsTable,
          BikeOdometerCheckpointEntry,
          $$BikeOdometerCheckpointsTableFilterComposer,
          $$BikeOdometerCheckpointsTableOrderingComposer,
          $$BikeOdometerCheckpointsTableAnnotationComposer,
          $$BikeOdometerCheckpointsTableCreateCompanionBuilder,
          $$BikeOdometerCheckpointsTableUpdateCompanionBuilder,
          (
            BikeOdometerCheckpointEntry,
            $$BikeOdometerCheckpointsTableReferences,
          ),
          BikeOdometerCheckpointEntry,
          PrefetchHooks Function({bool bikeId})
        > {
  $$BikeOdometerCheckpointsTableTableManager(
    _$AppDatabase db,
    $BikeOdometerCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikeOdometerCheckpointsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BikeOdometerCheckpointsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BikeOdometerCheckpointsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bikeId = const Value.absent(),
                Value<double> previousReadingKm = const Value.absent(),
                Value<double> newReadingKm = const Value.absent(),
                Value<double> distanceDeltaKm = const Value.absent(),
                Value<DateTime> readingAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> dedupKey = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeOdometerCheckpointsCompanion(
                id: id,
                bikeId: bikeId,
                previousReadingKm: previousReadingKm,
                newReadingKm: newReadingKm,
                distanceDeltaKm: distanceDeltaKm,
                readingAt: readingAt,
                source: source,
                dedupKey: dedupKey,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bikeId,
                required double previousReadingKm,
                required double newReadingKm,
                required double distanceDeltaKm,
                required DateTime readingAt,
                required String source,
                Value<String?> dedupKey = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeOdometerCheckpointsCompanion.insert(
                id: id,
                bikeId: bikeId,
                previousReadingKm: previousReadingKm,
                newReadingKm: newReadingKm,
                distanceDeltaKm: distanceDeltaKm,
                readingAt: readingAt,
                source: source,
                dedupKey: dedupKey,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BikeOdometerCheckpointsTable,
                    BikeOdometerCheckpointEntry
                  >(table),
                  $$BikeOdometerCheckpointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bikeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bikeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bikeId,
                                referencedTable:
                                    $$BikeOdometerCheckpointsTableReferences
                                        ._bikeIdTable(db),
                                referencedColumn:
                                    $$BikeOdometerCheckpointsTableReferences
                                        ._bikeIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BikeOdometerCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BikeOdometerCheckpointsTable,
      BikeOdometerCheckpointEntry,
      $$BikeOdometerCheckpointsTableFilterComposer,
      $$BikeOdometerCheckpointsTableOrderingComposer,
      $$BikeOdometerCheckpointsTableAnnotationComposer,
      $$BikeOdometerCheckpointsTableCreateCompanionBuilder,
      $$BikeOdometerCheckpointsTableUpdateCompanionBuilder,
      (BikeOdometerCheckpointEntry, $$BikeOdometerCheckpointsTableReferences),
      BikeOdometerCheckpointEntry,
      PrefetchHooks Function({bool bikeId})
    >;
typedef $$BikeGpsRidesTableCreateCompanionBuilder =
    BikeGpsRidesCompanion Function({
      Value<int> id,
      required int bikeId,
      required DateTime startedAt,
      required DateTime endedAt,
      required double distanceKm,
      required int durationSeconds,
      Value<int> pointCount,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$BikeGpsRidesTableUpdateCompanionBuilder =
    BikeGpsRidesCompanion Function({
      Value<int> id,
      Value<int> bikeId,
      Value<DateTime> startedAt,
      Value<DateTime> endedAt,
      Value<double> distanceKm,
      Value<int> durationSeconds,
      Value<int> pointCount,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

final class $$BikeGpsRidesTableReferences
    extends
        BaseReferences<_$AppDatabase, $BikeGpsRidesTable, BikeGpsRideEntry> {
  $$BikeGpsRidesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BikeProfilesTable _bikeIdTable(_$AppDatabase db) =>
      db.bikeProfiles.createAlias('bike_gps_rides__bike_id__bike_profiles__id');

  $$BikeProfilesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<int>('bike_id')!;

    final manager = $$BikeProfilesTableTableManager(
      $_db,
      $_db.bikeProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BikeGpsRidesTableFilterComposer
    extends Composer<_$AppDatabase, $BikeGpsRidesTable> {
  $$BikeGpsRidesTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BikeProfilesTableFilterComposer get bikeId {
    final $$BikeProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableFilterComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeGpsRidesTableOrderingComposer
    extends Composer<_$AppDatabase, $BikeGpsRidesTable> {
  $$BikeGpsRidesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BikeProfilesTableOrderingComposer get bikeId {
    final $$BikeProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeGpsRidesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikeGpsRidesTable> {
  $$BikeGpsRidesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pointCount => $composableBuilder(
    column: $table.pointCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BikeProfilesTableAnnotationComposer get bikeId {
    final $$BikeProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeGpsRidesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BikeGpsRidesTable,
          BikeGpsRideEntry,
          $$BikeGpsRidesTableFilterComposer,
          $$BikeGpsRidesTableOrderingComposer,
          $$BikeGpsRidesTableAnnotationComposer,
          $$BikeGpsRidesTableCreateCompanionBuilder,
          $$BikeGpsRidesTableUpdateCompanionBuilder,
          (BikeGpsRideEntry, $$BikeGpsRidesTableReferences),
          BikeGpsRideEntry,
          PrefetchHooks Function({bool bikeId})
        > {
  $$BikeGpsRidesTableTableManager(_$AppDatabase db, $BikeGpsRidesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikeGpsRidesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BikeGpsRidesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BikeGpsRidesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bikeId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> pointCount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeGpsRidesCompanion(
                id: id,
                bikeId: bikeId,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceKm: distanceKm,
                durationSeconds: durationSeconds,
                pointCount: pointCount,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bikeId,
                required DateTime startedAt,
                required DateTime endedAt,
                required double distanceKm,
                required int durationSeconds,
                Value<int> pointCount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeGpsRidesCompanion.insert(
                id: id,
                bikeId: bikeId,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceKm: distanceKm,
                durationSeconds: durationSeconds,
                pointCount: pointCount,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BikeGpsRidesTable, BikeGpsRideEntry>(table),
                  $$BikeGpsRidesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bikeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bikeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bikeId,
                                referencedTable: $$BikeGpsRidesTableReferences
                                    ._bikeIdTable(db),
                                referencedColumn: $$BikeGpsRidesTableReferences
                                    ._bikeIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BikeGpsRidesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BikeGpsRidesTable,
      BikeGpsRideEntry,
      $$BikeGpsRidesTableFilterComposer,
      $$BikeGpsRidesTableOrderingComposer,
      $$BikeGpsRidesTableAnnotationComposer,
      $$BikeGpsRidesTableCreateCompanionBuilder,
      $$BikeGpsRidesTableUpdateCompanionBuilder,
      (BikeGpsRideEntry, $$BikeGpsRidesTableReferences),
      BikeGpsRideEntry,
      PrefetchHooks Function({bool bikeId})
    >;
typedef $$BikeMaintenanceSchedulesTableCreateCompanionBuilder =
    BikeMaintenanceSchedulesCompanion Function({
      Value<int> id,
      required int bikeId,
      required String title,
      Value<double?> intervalKm,
      Value<int?> intervalDays,
      Value<double> warningBeforeKm,
      Value<int> warningBeforeDays,
      Value<double?> lastServiceOdometerKm,
      Value<DateTime?> lastServiceAt,
      Value<double?> nextDueOdometerKm,
      Value<DateTime?> nextDueAt,
      Value<String> cachedStatus,
      Value<bool> reminderEnabled,
      Value<String?> lastNotifiedStatus,
      Value<DateTime?> lastNotifiedAt,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$BikeMaintenanceSchedulesTableUpdateCompanionBuilder =
    BikeMaintenanceSchedulesCompanion Function({
      Value<int> id,
      Value<int> bikeId,
      Value<String> title,
      Value<double?> intervalKm,
      Value<int?> intervalDays,
      Value<double> warningBeforeKm,
      Value<int> warningBeforeDays,
      Value<double?> lastServiceOdometerKm,
      Value<DateTime?> lastServiceAt,
      Value<double?> nextDueOdometerKm,
      Value<DateTime?> nextDueAt,
      Value<String> cachedStatus,
      Value<bool> reminderEnabled,
      Value<String?> lastNotifiedStatus,
      Value<DateTime?> lastNotifiedAt,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BikeMaintenanceSchedulesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BikeMaintenanceSchedulesTable,
          BikeMaintenanceScheduleEntry
        > {
  $$BikeMaintenanceSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BikeProfilesTable _bikeIdTable(_$AppDatabase db) => db.bikeProfiles
      .createAlias('bike_maintenance_schedules__bike_id__bike_profiles__id');

  $$BikeProfilesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<int>('bike_id')!;

    final manager = $$BikeProfilesTableTableManager(
      $_db,
      $_db.bikeProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $BikeMaintenanceLogsTable,
    List<BikeMaintenanceLogEntry>
  >
  _bikeMaintenanceLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bikeMaintenanceLogs,
    aliasName:
        'bike_maintenance_schedules__id__bike_maintenance_logs__schedule_id',
  );

  $$BikeMaintenanceLogsTableProcessedTableManager get bikeMaintenanceLogsRefs {
    final manager = $$BikeMaintenanceLogsTableTableManager(
      $_db,
      $_db.bikeMaintenanceLogs,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bikeMaintenanceLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BikeMaintenanceSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceSchedulesTable> {
  $$BikeMaintenanceSchedulesTableFilterComposer({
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

  ColumnFilters<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get warningBeforeKm => $composableBuilder(
    column: $table.warningBeforeKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warningBeforeDays => $composableBuilder(
    column: $table.warningBeforeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastServiceOdometerKm => $composableBuilder(
    column: $table.lastServiceOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastServiceAt => $composableBuilder(
    column: $table.lastServiceAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get nextDueOdometerKm => $composableBuilder(
    column: $table.nextDueOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cachedStatus => $composableBuilder(
    column: $table.cachedStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastNotifiedStatus => $composableBuilder(
    column: $table.lastNotifiedStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BikeProfilesTableFilterComposer get bikeId {
    final $$BikeProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableFilterComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> bikeMaintenanceLogsRefs(
    Expression<bool> Function($$BikeMaintenanceLogsTableFilterComposer f) f,
  ) {
    final $$BikeMaintenanceLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bikeMaintenanceLogs,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeMaintenanceLogsTableFilterComposer(
            $db: $db,
            $table: $db.bikeMaintenanceLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BikeMaintenanceSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceSchedulesTable> {
  $$BikeMaintenanceSchedulesTableOrderingComposer({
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

  ColumnOrderings<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get warningBeforeKm => $composableBuilder(
    column: $table.warningBeforeKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warningBeforeDays => $composableBuilder(
    column: $table.warningBeforeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastServiceOdometerKm => $composableBuilder(
    column: $table.lastServiceOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastServiceAt => $composableBuilder(
    column: $table.lastServiceAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get nextDueOdometerKm => $composableBuilder(
    column: $table.nextDueOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cachedStatus => $composableBuilder(
    column: $table.cachedStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastNotifiedStatus => $composableBuilder(
    column: $table.lastNotifiedStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BikeProfilesTableOrderingComposer get bikeId {
    final $$BikeProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeMaintenanceSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceSchedulesTable> {
  $$BikeMaintenanceSchedulesTableAnnotationComposer({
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

  GeneratedColumn<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get warningBeforeKm => $composableBuilder(
    column: $table.warningBeforeKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get warningBeforeDays => $composableBuilder(
    column: $table.warningBeforeDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastServiceOdometerKm => $composableBuilder(
    column: $table.lastServiceOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastServiceAt => $composableBuilder(
    column: $table.lastServiceAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get nextDueOdometerKm => $composableBuilder(
    column: $table.nextDueOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<String> get cachedStatus => $composableBuilder(
    column: $table.cachedStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastNotifiedStatus => $composableBuilder(
    column: $table.lastNotifiedStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BikeProfilesTableAnnotationComposer get bikeId {
    final $$BikeProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> bikeMaintenanceLogsRefs<T extends Object>(
    Expression<T> Function($$BikeMaintenanceLogsTableAnnotationComposer a) f,
  ) {
    final $$BikeMaintenanceLogsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bikeMaintenanceLogs,
          getReferencedColumn: (t) => t.scheduleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceLogsTableAnnotationComposer(
                $db: $db,
                $table: $db.bikeMaintenanceLogs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BikeMaintenanceSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BikeMaintenanceSchedulesTable,
          BikeMaintenanceScheduleEntry,
          $$BikeMaintenanceSchedulesTableFilterComposer,
          $$BikeMaintenanceSchedulesTableOrderingComposer,
          $$BikeMaintenanceSchedulesTableAnnotationComposer,
          $$BikeMaintenanceSchedulesTableCreateCompanionBuilder,
          $$BikeMaintenanceSchedulesTableUpdateCompanionBuilder,
          (
            BikeMaintenanceScheduleEntry,
            $$BikeMaintenanceSchedulesTableReferences,
          ),
          BikeMaintenanceScheduleEntry,
          PrefetchHooks Function({bool bikeId, bool bikeMaintenanceLogsRefs})
        > {
  $$BikeMaintenanceSchedulesTableTableManager(
    _$AppDatabase db,
    $BikeMaintenanceSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikeMaintenanceSchedulesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BikeMaintenanceSchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BikeMaintenanceSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bikeId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double?> intervalKm = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<double> warningBeforeKm = const Value.absent(),
                Value<int> warningBeforeDays = const Value.absent(),
                Value<double?> lastServiceOdometerKm = const Value.absent(),
                Value<DateTime?> lastServiceAt = const Value.absent(),
                Value<double?> nextDueOdometerKm = const Value.absent(),
                Value<DateTime?> nextDueAt = const Value.absent(),
                Value<String> cachedStatus = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String?> lastNotifiedStatus = const Value.absent(),
                Value<DateTime?> lastNotifiedAt = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BikeMaintenanceSchedulesCompanion(
                id: id,
                bikeId: bikeId,
                title: title,
                intervalKm: intervalKm,
                intervalDays: intervalDays,
                warningBeforeKm: warningBeforeKm,
                warningBeforeDays: warningBeforeDays,
                lastServiceOdometerKm: lastServiceOdometerKm,
                lastServiceAt: lastServiceAt,
                nextDueOdometerKm: nextDueOdometerKm,
                nextDueAt: nextDueAt,
                cachedStatus: cachedStatus,
                reminderEnabled: reminderEnabled,
                lastNotifiedStatus: lastNotifiedStatus,
                lastNotifiedAt: lastNotifiedAt,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bikeId,
                required String title,
                Value<double?> intervalKm = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<double> warningBeforeKm = const Value.absent(),
                Value<int> warningBeforeDays = const Value.absent(),
                Value<double?> lastServiceOdometerKm = const Value.absent(),
                Value<DateTime?> lastServiceAt = const Value.absent(),
                Value<double?> nextDueOdometerKm = const Value.absent(),
                Value<DateTime?> nextDueAt = const Value.absent(),
                Value<String> cachedStatus = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<String?> lastNotifiedStatus = const Value.absent(),
                Value<DateTime?> lastNotifiedAt = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BikeMaintenanceSchedulesCompanion.insert(
                id: id,
                bikeId: bikeId,
                title: title,
                intervalKm: intervalKm,
                intervalDays: intervalDays,
                warningBeforeKm: warningBeforeKm,
                warningBeforeDays: warningBeforeDays,
                lastServiceOdometerKm: lastServiceOdometerKm,
                lastServiceAt: lastServiceAt,
                nextDueOdometerKm: nextDueOdometerKm,
                nextDueAt: nextDueAt,
                cachedStatus: cachedStatus,
                reminderEnabled: reminderEnabled,
                lastNotifiedStatus: lastNotifiedStatus,
                lastNotifiedAt: lastNotifiedAt,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BikeMaintenanceSchedulesTable,
                    BikeMaintenanceScheduleEntry
                  >(table),
                  $$BikeMaintenanceSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({bikeId = false, bikeMaintenanceLogsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bikeMaintenanceLogsRefs) db.bikeMaintenanceLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (bikeId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.bikeId,
                                    referencedTable:
                                        $$BikeMaintenanceSchedulesTableReferences
                                            ._bikeIdTable(db),
                                    referencedColumn:
                                        $$BikeMaintenanceSchedulesTableReferences
                                            ._bikeIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bikeMaintenanceLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          BikeMaintenanceScheduleEntry,
                          $BikeMaintenanceSchedulesTable,
                          BikeMaintenanceLogEntry,
                          $BikeMaintenanceLogsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$BikeMaintenanceSchedulesTableReferences
                                  ._bikeMaintenanceLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BikeMaintenanceSchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).bikeMaintenanceLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'schedule_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BikeMaintenanceSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BikeMaintenanceSchedulesTable,
      BikeMaintenanceScheduleEntry,
      $$BikeMaintenanceSchedulesTableFilterComposer,
      $$BikeMaintenanceSchedulesTableOrderingComposer,
      $$BikeMaintenanceSchedulesTableAnnotationComposer,
      $$BikeMaintenanceSchedulesTableCreateCompanionBuilder,
      $$BikeMaintenanceSchedulesTableUpdateCompanionBuilder,
      (BikeMaintenanceScheduleEntry, $$BikeMaintenanceSchedulesTableReferences),
      BikeMaintenanceScheduleEntry,
      PrefetchHooks Function({bool bikeId, bool bikeMaintenanceLogsRefs})
    >;
typedef $$BikeMaintenanceLogsTableCreateCompanionBuilder =
    BikeMaintenanceLogsCompanion Function({
      Value<int> id,
      required int scheduleId,
      required int bikeId,
      required double serviceOdometerKm,
      required DateTime serviceDate,
      Value<int?> costAmount,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$BikeMaintenanceLogsTableUpdateCompanionBuilder =
    BikeMaintenanceLogsCompanion Function({
      Value<int> id,
      Value<int> scheduleId,
      Value<int> bikeId,
      Value<double> serviceOdometerKm,
      Value<DateTime> serviceDate,
      Value<int?> costAmount,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

final class $$BikeMaintenanceLogsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BikeMaintenanceLogsTable,
          BikeMaintenanceLogEntry
        > {
  $$BikeMaintenanceLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BikeMaintenanceSchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.bikeMaintenanceSchedules.createAlias(
        'bike_maintenance_logs__schedule_id__bike_maintenance_schedules__id',
      );

  $$BikeMaintenanceSchedulesTableProcessedTableManager get scheduleId {
    final $_column = $_itemColumn<int>('schedule_id')!;

    final manager = $$BikeMaintenanceSchedulesTableTableManager(
      $_db,
      $_db.bikeMaintenanceSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BikeProfilesTable _bikeIdTable(_$AppDatabase db) => db.bikeProfiles
      .createAlias('bike_maintenance_logs__bike_id__bike_profiles__id');

  $$BikeProfilesTableProcessedTableManager get bikeId {
    final $_column = $_itemColumn<int>('bike_id')!;

    final manager = $$BikeProfilesTableTableManager(
      $_db,
      $_db.bikeProfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bikeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BikeMaintenanceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceLogsTable> {
  $$BikeMaintenanceLogsTableFilterComposer({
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

  ColumnFilters<double> get serviceOdometerKm => $composableBuilder(
    column: $table.serviceOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BikeMaintenanceSchedulesTableFilterComposer get scheduleId {
    final $$BikeMaintenanceSchedulesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.bikeMaintenanceSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceSchedulesTableFilterComposer(
                $db: $db,
                $table: $db.bikeMaintenanceSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$BikeProfilesTableFilterComposer get bikeId {
    final $$BikeProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableFilterComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeMaintenanceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceLogsTable> {
  $$BikeMaintenanceLogsTableOrderingComposer({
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

  ColumnOrderings<double> get serviceOdometerKm => $composableBuilder(
    column: $table.serviceOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BikeMaintenanceSchedulesTableOrderingComposer get scheduleId {
    final $$BikeMaintenanceSchedulesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.bikeMaintenanceSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceSchedulesTableOrderingComposer(
                $db: $db,
                $table: $db.bikeMaintenanceSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$BikeProfilesTableOrderingComposer get bikeId {
    final $$BikeProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeMaintenanceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BikeMaintenanceLogsTable> {
  $$BikeMaintenanceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get serviceOdometerKm => $composableBuilder(
    column: $table.serviceOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serviceDate => $composableBuilder(
    column: $table.serviceDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BikeMaintenanceSchedulesTableAnnotationComposer get scheduleId {
    final $$BikeMaintenanceSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.bikeMaintenanceSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BikeMaintenanceSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.bikeMaintenanceSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$BikeProfilesTableAnnotationComposer get bikeId {
    final $$BikeProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bikeId,
      referencedTable: $db.bikeProfiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BikeProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.bikeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BikeMaintenanceLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BikeMaintenanceLogsTable,
          BikeMaintenanceLogEntry,
          $$BikeMaintenanceLogsTableFilterComposer,
          $$BikeMaintenanceLogsTableOrderingComposer,
          $$BikeMaintenanceLogsTableAnnotationComposer,
          $$BikeMaintenanceLogsTableCreateCompanionBuilder,
          $$BikeMaintenanceLogsTableUpdateCompanionBuilder,
          (BikeMaintenanceLogEntry, $$BikeMaintenanceLogsTableReferences),
          BikeMaintenanceLogEntry,
          PrefetchHooks Function({bool scheduleId, bool bikeId})
        > {
  $$BikeMaintenanceLogsTableTableManager(
    _$AppDatabase db,
    $BikeMaintenanceLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BikeMaintenanceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BikeMaintenanceLogsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BikeMaintenanceLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> scheduleId = const Value.absent(),
                Value<int> bikeId = const Value.absent(),
                Value<double> serviceOdometerKm = const Value.absent(),
                Value<DateTime> serviceDate = const Value.absent(),
                Value<int?> costAmount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeMaintenanceLogsCompanion(
                id: id,
                scheduleId: scheduleId,
                bikeId: bikeId,
                serviceOdometerKm: serviceOdometerKm,
                serviceDate: serviceDate,
                costAmount: costAmount,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int scheduleId,
                required int bikeId,
                required double serviceOdometerKm,
                required DateTime serviceDate,
                Value<int?> costAmount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BikeMaintenanceLogsCompanion.insert(
                id: id,
                scheduleId: scheduleId,
                bikeId: bikeId,
                serviceOdometerKm: serviceOdometerKm,
                serviceDate: serviceDate,
                costAmount: costAmount,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BikeMaintenanceLogsTable,
                    BikeMaintenanceLogEntry
                  >(table),
                  $$BikeMaintenanceLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scheduleId = false, bikeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (scheduleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleId,
                                referencedTable:
                                    $$BikeMaintenanceLogsTableReferences
                                        ._scheduleIdTable(db),
                                referencedColumn:
                                    $$BikeMaintenanceLogsTableReferences
                                        ._scheduleIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (bikeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bikeId,
                                referencedTable:
                                    $$BikeMaintenanceLogsTableReferences
                                        ._bikeIdTable(db),
                                referencedColumn:
                                    $$BikeMaintenanceLogsTableReferences
                                        ._bikeIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BikeMaintenanceLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BikeMaintenanceLogsTable,
      BikeMaintenanceLogEntry,
      $$BikeMaintenanceLogsTableFilterComposer,
      $$BikeMaintenanceLogsTableOrderingComposer,
      $$BikeMaintenanceLogsTableAnnotationComposer,
      $$BikeMaintenanceLogsTableCreateCompanionBuilder,
      $$BikeMaintenanceLogsTableUpdateCompanionBuilder,
      (BikeMaintenanceLogEntry, $$BikeMaintenanceLogsTableReferences),
      BikeMaintenanceLogEntry,
      PrefetchHooks Function({bool scheduleId, bool bikeId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WalletsTableTableManager get wallets =>
      $$WalletsTableTableManager(_db, _db.wallets);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$SavingsGoalsTableTableManager get savingsGoals =>
      $$SavingsGoalsTableTableManager(_db, _db.savingsGoals);
  $$TransfersTableTableManager get transfers =>
      $$TransfersTableTableManager(_db, _db.transfers);
  $$MikaMemoriesTableTableManager get mikaMemories =>
      $$MikaMemoriesTableTableManager(_db, _db.mikaMemories);
  $$MikaConversationsTableTableManager get mikaConversations =>
      $$MikaConversationsTableTableManager(_db, _db.mikaConversations);
  $$MikaConversationMessagesTableTableManager get mikaConversationMessages =>
      $$MikaConversationMessagesTableTableManager(
        _db,
        _db.mikaConversationMessages,
      );
  $$AppNotificationsTableTableManager get appNotifications =>
      $$AppNotificationsTableTableManager(_db, _db.appNotifications);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db, _db.appProfiles);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$LoanRepaymentsTableTableManager get loanRepayments =>
      $$LoanRepaymentsTableTableManager(_db, _db.loanRepayments);
  $$SavingsMovementsTableTableManager get savingsMovements =>
      $$SavingsMovementsTableTableManager(_db, _db.savingsMovements);
  $$SavingsIncomeReminderEventsTableTableManager
  get savingsIncomeReminderEvents =>
      $$SavingsIncomeReminderEventsTableTableManager(
        _db,
        _db.savingsIncomeReminderEvents,
      );
  $$ExpLedgerTableTableManager get expLedger =>
      $$ExpLedgerTableTableManager(_db, _db.expLedger);
  $$MonthlyIncomeExpBucketsTableTableManager get monthlyIncomeExpBuckets =>
      $$MonthlyIncomeExpBucketsTableTableManager(
        _db,
        _db.monthlyIncomeExpBuckets,
      );
  $$DemonCourtBadgeUnlocksTableTableManager get demonCourtBadgeUnlocks =>
      $$DemonCourtBadgeUnlocksTableTableManager(
        _db,
        _db.demonCourtBadgeUnlocks,
      );
  $$DemonCourtBackfillRunsTableTableManager get demonCourtBackfillRuns =>
      $$DemonCourtBackfillRunsTableTableManager(
        _db,
        _db.demonCourtBackfillRuns,
      );
  $$DemonCourtQuestRecordsTableTableManager get demonCourtQuestRecords =>
      $$DemonCourtQuestRecordsTableTableManager(
        _db,
        _db.demonCourtQuestRecords,
      );
  $$DemonCourtAchievementsTableTableManager get demonCourtAchievements =>
      $$DemonCourtAchievementsTableTableManager(
        _db,
        _db.demonCourtAchievements,
      );
  $$DemonCourtStreakDaysTableTableManager get demonCourtStreakDays =>
      $$DemonCourtStreakDaysTableTableManager(_db, _db.demonCourtStreakDays);
  $$DemonCourtStreakStateTableTableManager get demonCourtStreakState =>
      $$DemonCourtStreakStateTableTableManager(_db, _db.demonCourtStreakState);
  $$DemonCourtProfileCosmeticsTableTableManager
  get demonCourtProfileCosmetics =>
      $$DemonCourtProfileCosmeticsTableTableManager(
        _db,
        _db.demonCourtProfileCosmetics,
      );
  $$BikeProfilesTableTableManager get bikeProfiles =>
      $$BikeProfilesTableTableManager(_db, _db.bikeProfiles);
  $$BikeOdometerCheckpointsTableTableManager get bikeOdometerCheckpoints =>
      $$BikeOdometerCheckpointsTableTableManager(
        _db,
        _db.bikeOdometerCheckpoints,
      );
  $$BikeGpsRidesTableTableManager get bikeGpsRides =>
      $$BikeGpsRidesTableTableManager(_db, _db.bikeGpsRides);
  $$BikeMaintenanceSchedulesTableTableManager get bikeMaintenanceSchedules =>
      $$BikeMaintenanceSchedulesTableTableManager(
        _db,
        _db.bikeMaintenanceSchedules,
      );
  $$BikeMaintenanceLogsTableTableManager get bikeMaintenanceLogs =>
      $$BikeMaintenanceLogsTableTableManager(_db, _db.bikeMaintenanceLogs);
}

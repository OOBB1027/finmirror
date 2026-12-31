// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountTableTable extends AccountTable
    with TableInfo<$AccountTableTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMaskedMeta = const VerificationMeta(
    'numberMasked',
  );
  @override
  late final GeneratedColumn<String> numberMasked = GeneratedColumn<String>(
    'number_masked',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberHashMeta = const VerificationMeta(
    'numberHash',
  );
  @override
  late final GeneratedColumn<String> numberHash = GeneratedColumn<String>(
    'number_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('CNY'),
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditLimitMinorMeta = const VerificationMeta(
    'creditLimitMinor',
  );
  @override
  late final GeneratedColumn<int> creditLimitMinor = GeneratedColumn<int>(
    'credit_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableMinorMeta = const VerificationMeta(
    'availableMinor',
  );
  @override
  late final GeneratedColumn<int> availableMinor = GeneratedColumn<int>(
    'available_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billDayMeta = const VerificationMeta(
    'billDay',
  );
  @override
  late final GeneratedColumn<int> billDay = GeneratedColumn<int>(
    'bill_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repayDayMeta = const VerificationMeta(
    'repayDay',
  );
  @override
  late final GeneratedColumn<int> repayDay = GeneratedColumn<int>(
    'repay_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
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
  late final GeneratedColumn<int> isArchived = GeneratedColumn<int>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    numberMasked,
    numberHash,
    institution,
    type,
    currency,
    balanceMinor,
    creditLimitMinor,
    availableMinor,
    billDay,
    repayDay,
    colorIndex,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account';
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
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('number_masked')) {
      context.handle(
        _numberMaskedMeta,
        numberMasked.isAcceptableOrUnknown(
          data['number_masked']!,
          _numberMaskedMeta,
        ),
      );
    }
    if (data.containsKey('number_hash')) {
      context.handle(
        _numberHashMeta,
        numberHash.isAcceptableOrUnknown(data['number_hash']!, _numberHashMeta),
      );
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('credit_limit_minor')) {
      context.handle(
        _creditLimitMinorMeta,
        creditLimitMinor.isAcceptableOrUnknown(
          data['credit_limit_minor']!,
          _creditLimitMinorMeta,
        ),
      );
    }
    if (data.containsKey('available_minor')) {
      context.handle(
        _availableMinorMeta,
        availableMinor.isAcceptableOrUnknown(
          data['available_minor']!,
          _availableMinorMeta,
        ),
      );
    }
    if (data.containsKey('bill_day')) {
      context.handle(
        _billDayMeta,
        billDay.isAcceptableOrUnknown(data['bill_day']!, _billDayMeta),
      );
    }
    if (data.containsKey('repay_day')) {
      context.handle(
        _repayDayMeta,
        repayDay.isAcceptableOrUnknown(data['repay_day']!, _repayDayMeta),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      numberMasked: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number_masked'],
      ),
      numberHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number_hash'],
      ),
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      )!,
      creditLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_minor'],
      ),
      availableMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_minor'],
      ),
      billDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_day'],
      ),
      repayDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repay_day'],
      ),
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AccountTableTable createAlias(String alias) {
    return $AccountTableTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String name;
  final String? numberMasked;
  final String? numberHash;
  final String? institution;

  /// debit | credit | internet | cash | other
  final String type;
  final String currency;
  final int balanceMinor;
  final int? creditLimitMinor;
  final int? availableMinor;
  final int? billDay;
  final int? repayDay;
  final int colorIndex;
  final int sortOrder;
  final int isArchived;
  final int createdAt;
  final int updatedAt;
  const Account({
    required this.id,
    required this.name,
    this.numberMasked,
    this.numberHash,
    this.institution,
    required this.type,
    required this.currency,
    required this.balanceMinor,
    this.creditLimitMinor,
    this.availableMinor,
    this.billDay,
    this.repayDay,
    required this.colorIndex,
    required this.sortOrder,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || numberMasked != null) {
      map['number_masked'] = Variable<String>(numberMasked);
    }
    if (!nullToAbsent || numberHash != null) {
      map['number_hash'] = Variable<String>(numberHash);
    }
    if (!nullToAbsent || institution != null) {
      map['institution'] = Variable<String>(institution);
    }
    map['type'] = Variable<String>(type);
    map['currency'] = Variable<String>(currency);
    map['balance_minor'] = Variable<int>(balanceMinor);
    if (!nullToAbsent || creditLimitMinor != null) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor);
    }
    if (!nullToAbsent || availableMinor != null) {
      map['available_minor'] = Variable<int>(availableMinor);
    }
    if (!nullToAbsent || billDay != null) {
      map['bill_day'] = Variable<int>(billDay);
    }
    if (!nullToAbsent || repayDay != null) {
      map['repay_day'] = Variable<int>(repayDay);
    }
    map['color_index'] = Variable<int>(colorIndex);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<int>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AccountTableCompanion toCompanion(bool nullToAbsent) {
    return AccountTableCompanion(
      id: Value(id),
      name: Value(name),
      numberMasked: numberMasked == null && nullToAbsent
          ? const Value.absent()
          : Value(numberMasked),
      numberHash: numberHash == null && nullToAbsent
          ? const Value.absent()
          : Value(numberHash),
      institution: institution == null && nullToAbsent
          ? const Value.absent()
          : Value(institution),
      type: Value(type),
      currency: Value(currency),
      balanceMinor: Value(balanceMinor),
      creditLimitMinor: creditLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitMinor),
      availableMinor: availableMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(availableMinor),
      billDay: billDay == null && nullToAbsent
          ? const Value.absent()
          : Value(billDay),
      repayDay: repayDay == null && nullToAbsent
          ? const Value.absent()
          : Value(repayDay),
      colorIndex: Value(colorIndex),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      numberMasked: serializer.fromJson<String?>(json['numberMasked']),
      numberHash: serializer.fromJson<String?>(json['numberHash']),
      institution: serializer.fromJson<String?>(json['institution']),
      type: serializer.fromJson<String>(json['type']),
      currency: serializer.fromJson<String>(json['currency']),
      balanceMinor: serializer.fromJson<int>(json['balanceMinor']),
      creditLimitMinor: serializer.fromJson<int?>(json['creditLimitMinor']),
      availableMinor: serializer.fromJson<int?>(json['availableMinor']),
      billDay: serializer.fromJson<int?>(json['billDay']),
      repayDay: serializer.fromJson<int?>(json['repayDay']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<int>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'numberMasked': serializer.toJson<String?>(numberMasked),
      'numberHash': serializer.toJson<String?>(numberHash),
      'institution': serializer.toJson<String?>(institution),
      'type': serializer.toJson<String>(type),
      'currency': serializer.toJson<String>(currency),
      'balanceMinor': serializer.toJson<int>(balanceMinor),
      'creditLimitMinor': serializer.toJson<int?>(creditLimitMinor),
      'availableMinor': serializer.toJson<int?>(availableMinor),
      'billDay': serializer.toJson<int?>(billDay),
      'repayDay': serializer.toJson<int?>(repayDay),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<int>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Account copyWith({
    String? id,
    String? name,
    Value<String?> numberMasked = const Value.absent(),
    Value<String?> numberHash = const Value.absent(),
    Value<String?> institution = const Value.absent(),
    String? type,
    String? currency,
    int? balanceMinor,
    Value<int?> creditLimitMinor = const Value.absent(),
    Value<int?> availableMinor = const Value.absent(),
    Value<int?> billDay = const Value.absent(),
    Value<int?> repayDay = const Value.absent(),
    int? colorIndex,
    int? sortOrder,
    int? isArchived,
    int? createdAt,
    int? updatedAt,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    numberMasked: numberMasked.present ? numberMasked.value : this.numberMasked,
    numberHash: numberHash.present ? numberHash.value : this.numberHash,
    institution: institution.present ? institution.value : this.institution,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    balanceMinor: balanceMinor ?? this.balanceMinor,
    creditLimitMinor: creditLimitMinor.present
        ? creditLimitMinor.value
        : this.creditLimitMinor,
    availableMinor: availableMinor.present
        ? availableMinor.value
        : this.availableMinor,
    billDay: billDay.present ? billDay.value : this.billDay,
    repayDay: repayDay.present ? repayDay.value : this.repayDay,
    colorIndex: colorIndex ?? this.colorIndex,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Account copyWithCompanion(AccountTableCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      numberMasked: data.numberMasked.present
          ? data.numberMasked.value
          : this.numberMasked,
      numberHash: data.numberHash.present
          ? data.numberHash.value
          : this.numberHash,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      creditLimitMinor: data.creditLimitMinor.present
          ? data.creditLimitMinor.value
          : this.creditLimitMinor,
      availableMinor: data.availableMinor.present
          ? data.availableMinor.value
          : this.availableMinor,
      billDay: data.billDay.present ? data.billDay.value : this.billDay,
      repayDay: data.repayDay.present ? data.repayDay.value : this.repayDay,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('numberMasked: $numberMasked, ')
          ..write('numberHash: $numberHash, ')
          ..write('institution: $institution, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('billDay: $billDay, ')
          ..write('repayDay: $repayDay, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    numberMasked,
    numberHash,
    institution,
    type,
    currency,
    balanceMinor,
    creditLimitMinor,
    availableMinor,
    billDay,
    repayDay,
    colorIndex,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.numberMasked == this.numberMasked &&
          other.numberHash == this.numberHash &&
          other.institution == this.institution &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.balanceMinor == this.balanceMinor &&
          other.creditLimitMinor == this.creditLimitMinor &&
          other.availableMinor == this.availableMinor &&
          other.billDay == this.billDay &&
          other.repayDay == this.repayDay &&
          other.colorIndex == this.colorIndex &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AccountTableCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> numberMasked;
  final Value<String?> numberHash;
  final Value<String?> institution;
  final Value<String> type;
  final Value<String> currency;
  final Value<int> balanceMinor;
  final Value<int?> creditLimitMinor;
  final Value<int?> availableMinor;
  final Value<int?> billDay;
  final Value<int?> repayDay;
  final Value<int> colorIndex;
  final Value<int> sortOrder;
  final Value<int> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AccountTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.numberMasked = const Value.absent(),
    this.numberHash = const Value.absent(),
    this.institution = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.billDay = const Value.absent(),
    this.repayDay = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountTableCompanion.insert({
    required String id,
    required String name,
    this.numberMasked = const Value.absent(),
    this.numberHash = const Value.absent(),
    this.institution = const Value.absent(),
    required String type,
    this.currency = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.billDay = const Value.absent(),
    this.repayDay = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? numberMasked,
    Expression<String>? numberHash,
    Expression<String>? institution,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<int>? balanceMinor,
    Expression<int>? creditLimitMinor,
    Expression<int>? availableMinor,
    Expression<int>? billDay,
    Expression<int>? repayDay,
    Expression<int>? colorIndex,
    Expression<int>? sortOrder,
    Expression<int>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (numberMasked != null) 'number_masked': numberMasked,
      if (numberHash != null) 'number_hash': numberHash,
      if (institution != null) 'institution': institution,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (creditLimitMinor != null) 'credit_limit_minor': creditLimitMinor,
      if (availableMinor != null) 'available_minor': availableMinor,
      if (billDay != null) 'bill_day': billDay,
      if (repayDay != null) 'repay_day': repayDay,
      if (colorIndex != null) 'color_index': colorIndex,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? numberMasked,
    Value<String?>? numberHash,
    Value<String?>? institution,
    Value<String>? type,
    Value<String>? currency,
    Value<int>? balanceMinor,
    Value<int?>? creditLimitMinor,
    Value<int?>? availableMinor,
    Value<int?>? billDay,
    Value<int?>? repayDay,
    Value<int>? colorIndex,
    Value<int>? sortOrder,
    Value<int>? isArchived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AccountTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      numberMasked: numberMasked ?? this.numberMasked,
      numberHash: numberHash ?? this.numberHash,
      institution: institution ?? this.institution,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      creditLimitMinor: creditLimitMinor ?? this.creditLimitMinor,
      availableMinor: availableMinor ?? this.availableMinor,
      billDay: billDay ?? this.billDay,
      repayDay: repayDay ?? this.repayDay,
      colorIndex: colorIndex ?? this.colorIndex,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (numberMasked.present) {
      map['number_masked'] = Variable<String>(numberMasked.value);
    }
    if (numberHash.present) {
      map['number_hash'] = Variable<String>(numberHash.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (creditLimitMinor.present) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor.value);
    }
    if (availableMinor.present) {
      map['available_minor'] = Variable<int>(availableMinor.value);
    }
    if (billDay.present) {
      map['bill_day'] = Variable<int>(billDay.value);
    }
    if (repayDay.present) {
      map['repay_day'] = Variable<int>(repayDay.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<int>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('numberMasked: $numberMasked, ')
          ..write('numberHash: $numberHash, ')
          ..write('institution: $institution, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('billDay: $billDay, ')
          ..write('repayDay: $repayDay, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryTableTable extends CategoryTable
    with TableInfo<$CategoryTableTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<int> isSystem = GeneratedColumn<int>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    icon,
    colorIndex,
    sortOrder,
    isSystem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorIndexMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_system'],
      )!,
    );
  }

  @override
  $CategoryTableTable createAlias(String alias) {
    return $CategoryTableTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;

  /// expense | income | both
  final String kind;
  final String icon;
  final int colorIndex;
  final int sortOrder;
  final int isSystem;
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.colorIndex,
    required this.sortOrder,
    required this.isSystem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['icon'] = Variable<String>(icon);
    map['color_index'] = Variable<int>(colorIndex);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_system'] = Variable<int>(isSystem);
    return map;
  }

  CategoryTableCompanion toCompanion(bool nullToAbsent) {
    return CategoryTableCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      icon: Value(icon),
      colorIndex: Value(colorIndex),
      sortOrder: Value(sortOrder),
      isSystem: Value(isSystem),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      icon: serializer.fromJson<String>(json['icon']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isSystem: serializer.fromJson<int>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'icon': serializer.toJson<String>(icon),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isSystem': serializer.toJson<int>(isSystem),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? kind,
    String? icon,
    int? colorIndex,
    int? sortOrder,
    int? isSystem,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    icon: icon ?? this.icon,
    colorIndex: colorIndex ?? this.colorIndex,
    sortOrder: sortOrder ?? this.sortOrder,
    isSystem: isSystem ?? this.isSystem,
  );
  Category copyWithCompanion(CategoryTableCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      icon: data.icon.present ? data.icon.value : this.icon,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, kind, icon, colorIndex, sortOrder, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.icon == this.icon &&
          other.colorIndex == this.colorIndex &&
          other.sortOrder == this.sortOrder &&
          other.isSystem == this.isSystem);
}

class CategoryTableCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> icon;
  final Value<int> colorIndex;
  final Value<int> sortOrder;
  final Value<int> isSystem;
  final Value<int> rowid;
  const CategoryTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.icon = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryTableCompanion.insert({
    required String id,
    required String name,
    required String kind,
    required String icon,
    required int colorIndex,
    this.sortOrder = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       icon = Value(icon),
       colorIndex = Value(colorIndex);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? icon,
    Expression<int>? colorIndex,
    Expression<int>? sortOrder,
    Expression<int>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (icon != null) 'icon': icon,
      if (colorIndex != null) 'color_index': colorIndex,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isSystem != null) 'is_system': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? icon,
    Value<int>? colorIndex,
    Value<int>? sortOrder,
    Value<int>? isSystem,
    Value<int>? rowid,
  }) {
    return CategoryTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      icon: icon ?? this.icon,
      colorIndex: colorIndex ?? this.colorIndex,
      sortOrder: sortOrder ?? this.sortOrder,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<int>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchTableTable extends ImportBatchTable
    with TableInfo<$ImportBatchTableTable, ImportBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileHashMeta = const VerificationMeta(
    'fileHash',
  );
  @override
  late final GeneratedColumn<String> fileHash = GeneratedColumn<String>(
    'file_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encodingMeta = const VerificationMeta(
    'encoding',
  );
  @override
  late final GeneratedColumn<String> encoding = GeneratedColumn<String>(
    'encoding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowTotalMeta = const VerificationMeta(
    'rowTotal',
  );
  @override
  late final GeneratedColumn<int> rowTotal = GeneratedColumn<int>(
    'row_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowOkMeta = const VerificationMeta('rowOk');
  @override
  late final GeneratedColumn<int> rowOk = GeneratedColumn<int>(
    'row_ok',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowSkipMeta = const VerificationMeta(
    'rowSkip',
  );
  @override
  late final GeneratedColumn<int> rowSkip = GeneratedColumn<int>(
    'row_skip',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowFailMeta = const VerificationMeta(
    'rowFail',
  );
  @override
  late final GeneratedColumn<int> rowFail = GeneratedColumn<int>(
    'row_fail',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strategyMeta = const VerificationMeta(
    'strategy',
  );
  @override
  late final GeneratedColumn<String> strategy = GeneratedColumn<String>(
    'strategy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fileName,
    fileHash,
    fileSize,
    encoding,
    format,
    rowTotal,
    rowOk,
    rowSkip,
    rowFail,
    strategy,
    startedAt,
    finishedAt,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batch';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_hash')) {
      context.handle(
        _fileHashMeta,
        fileHash.isAcceptableOrUnknown(data['file_hash']!, _fileHashMeta),
      );
    } else if (isInserting) {
      context.missing(_fileHashMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('encoding')) {
      context.handle(
        _encodingMeta,
        encoding.isAcceptableOrUnknown(data['encoding']!, _encodingMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('row_total')) {
      context.handle(
        _rowTotalMeta,
        rowTotal.isAcceptableOrUnknown(data['row_total']!, _rowTotalMeta),
      );
    } else if (isInserting) {
      context.missing(_rowTotalMeta);
    }
    if (data.containsKey('row_ok')) {
      context.handle(
        _rowOkMeta,
        rowOk.isAcceptableOrUnknown(data['row_ok']!, _rowOkMeta),
      );
    } else if (isInserting) {
      context.missing(_rowOkMeta);
    }
    if (data.containsKey('row_skip')) {
      context.handle(
        _rowSkipMeta,
        rowSkip.isAcceptableOrUnknown(data['row_skip']!, _rowSkipMeta),
      );
    } else if (isInserting) {
      context.missing(_rowSkipMeta);
    }
    if (data.containsKey('row_fail')) {
      context.handle(
        _rowFailMeta,
        rowFail.isAcceptableOrUnknown(data['row_fail']!, _rowFailMeta),
      );
    } else if (isInserting) {
      context.missing(_rowFailMeta);
    }
    if (data.containsKey('strategy')) {
      context.handle(
        _strategyMeta,
        strategy.isAcceptableOrUnknown(data['strategy']!, _strategyMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      fileHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_hash'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      encoding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encoding'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      rowTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_total'],
      )!,
      rowOk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_ok'],
      )!,
      rowSkip: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_skip'],
      )!,
      rowFail: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_fail'],
      )!,
      strategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strategy'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ImportBatchTableTable createAlias(String alias) {
    return $ImportBatchTableTable(attachedDatabase, alias);
  }
}

class ImportBatch extends DataClass implements Insertable<ImportBatch> {
  final String id;
  final String fileName;
  final String fileHash;
  final int fileSize;
  final String? encoding;

  /// csv_standard | csv_generic | json | xlsx | ofx | unknown
  final String format;
  final int rowTotal;
  final int rowOk;
  final int rowSkip;
  final int rowFail;

  /// skip | keep | overwrite
  final String? strategy;
  final int startedAt;
  final int? finishedAt;

  /// running | success | partial | failed | cancelled
  final String status;
  const ImportBatch({
    required this.id,
    required this.fileName,
    required this.fileHash,
    required this.fileSize,
    this.encoding,
    required this.format,
    required this.rowTotal,
    required this.rowOk,
    required this.rowSkip,
    required this.rowFail,
    this.strategy,
    required this.startedAt,
    this.finishedAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['file_hash'] = Variable<String>(fileHash);
    map['file_size'] = Variable<int>(fileSize);
    if (!nullToAbsent || encoding != null) {
      map['encoding'] = Variable<String>(encoding);
    }
    map['format'] = Variable<String>(format);
    map['row_total'] = Variable<int>(rowTotal);
    map['row_ok'] = Variable<int>(rowOk);
    map['row_skip'] = Variable<int>(rowSkip);
    map['row_fail'] = Variable<int>(rowFail);
    if (!nullToAbsent || strategy != null) {
      map['strategy'] = Variable<String>(strategy);
    }
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  ImportBatchTableCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchTableCompanion(
      id: Value(id),
      fileName: Value(fileName),
      fileHash: Value(fileHash),
      fileSize: Value(fileSize),
      encoding: encoding == null && nullToAbsent
          ? const Value.absent()
          : Value(encoding),
      format: Value(format),
      rowTotal: Value(rowTotal),
      rowOk: Value(rowOk),
      rowSkip: Value(rowSkip),
      rowFail: Value(rowFail),
      strategy: strategy == null && nullToAbsent
          ? const Value.absent()
          : Value(strategy),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      status: Value(status),
    );
  }

  factory ImportBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatch(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      fileHash: serializer.fromJson<String>(json['fileHash']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      encoding: serializer.fromJson<String?>(json['encoding']),
      format: serializer.fromJson<String>(json['format']),
      rowTotal: serializer.fromJson<int>(json['rowTotal']),
      rowOk: serializer.fromJson<int>(json['rowOk']),
      rowSkip: serializer.fromJson<int>(json['rowSkip']),
      rowFail: serializer.fromJson<int>(json['rowFail']),
      strategy: serializer.fromJson<String?>(json['strategy']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      finishedAt: serializer.fromJson<int?>(json['finishedAt']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'fileHash': serializer.toJson<String>(fileHash),
      'fileSize': serializer.toJson<int>(fileSize),
      'encoding': serializer.toJson<String?>(encoding),
      'format': serializer.toJson<String>(format),
      'rowTotal': serializer.toJson<int>(rowTotal),
      'rowOk': serializer.toJson<int>(rowOk),
      'rowSkip': serializer.toJson<int>(rowSkip),
      'rowFail': serializer.toJson<int>(rowFail),
      'strategy': serializer.toJson<String?>(strategy),
      'startedAt': serializer.toJson<int>(startedAt),
      'finishedAt': serializer.toJson<int?>(finishedAt),
      'status': serializer.toJson<String>(status),
    };
  }

  ImportBatch copyWith({
    String? id,
    String? fileName,
    String? fileHash,
    int? fileSize,
    Value<String?> encoding = const Value.absent(),
    String? format,
    int? rowTotal,
    int? rowOk,
    int? rowSkip,
    int? rowFail,
    Value<String?> strategy = const Value.absent(),
    int? startedAt,
    Value<int?> finishedAt = const Value.absent(),
    String? status,
  }) => ImportBatch(
    id: id ?? this.id,
    fileName: fileName ?? this.fileName,
    fileHash: fileHash ?? this.fileHash,
    fileSize: fileSize ?? this.fileSize,
    encoding: encoding.present ? encoding.value : this.encoding,
    format: format ?? this.format,
    rowTotal: rowTotal ?? this.rowTotal,
    rowOk: rowOk ?? this.rowOk,
    rowSkip: rowSkip ?? this.rowSkip,
    rowFail: rowFail ?? this.rowFail,
    strategy: strategy.present ? strategy.value : this.strategy,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    status: status ?? this.status,
  );
  ImportBatch copyWithCompanion(ImportBatchTableCompanion data) {
    return ImportBatch(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      fileHash: data.fileHash.present ? data.fileHash.value : this.fileHash,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      encoding: data.encoding.present ? data.encoding.value : this.encoding,
      format: data.format.present ? data.format.value : this.format,
      rowTotal: data.rowTotal.present ? data.rowTotal.value : this.rowTotal,
      rowOk: data.rowOk.present ? data.rowOk.value : this.rowOk,
      rowSkip: data.rowSkip.present ? data.rowSkip.value : this.rowSkip,
      rowFail: data.rowFail.present ? data.rowFail.value : this.rowFail,
      strategy: data.strategy.present ? data.strategy.value : this.strategy,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatch(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('fileHash: $fileHash, ')
          ..write('fileSize: $fileSize, ')
          ..write('encoding: $encoding, ')
          ..write('format: $format, ')
          ..write('rowTotal: $rowTotal, ')
          ..write('rowOk: $rowOk, ')
          ..write('rowSkip: $rowSkip, ')
          ..write('rowFail: $rowFail, ')
          ..write('strategy: $strategy, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fileName,
    fileHash,
    fileSize,
    encoding,
    format,
    rowTotal,
    rowOk,
    rowSkip,
    rowFail,
    strategy,
    startedAt,
    finishedAt,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatch &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.fileHash == this.fileHash &&
          other.fileSize == this.fileSize &&
          other.encoding == this.encoding &&
          other.format == this.format &&
          other.rowTotal == this.rowTotal &&
          other.rowOk == this.rowOk &&
          other.rowSkip == this.rowSkip &&
          other.rowFail == this.rowFail &&
          other.strategy == this.strategy &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.status == this.status);
}

class ImportBatchTableCompanion extends UpdateCompanion<ImportBatch> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<String> fileHash;
  final Value<int> fileSize;
  final Value<String?> encoding;
  final Value<String> format;
  final Value<int> rowTotal;
  final Value<int> rowOk;
  final Value<int> rowSkip;
  final Value<int> rowFail;
  final Value<String?> strategy;
  final Value<int> startedAt;
  final Value<int?> finishedAt;
  final Value<String> status;
  final Value<int> rowid;
  const ImportBatchTableCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.fileHash = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.encoding = const Value.absent(),
    this.format = const Value.absent(),
    this.rowTotal = const Value.absent(),
    this.rowOk = const Value.absent(),
    this.rowSkip = const Value.absent(),
    this.rowFail = const Value.absent(),
    this.strategy = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportBatchTableCompanion.insert({
    required String id,
    required String fileName,
    required String fileHash,
    required int fileSize,
    this.encoding = const Value.absent(),
    required String format,
    required int rowTotal,
    required int rowOk,
    required int rowSkip,
    required int rowFail,
    this.strategy = const Value.absent(),
    required int startedAt,
    this.finishedAt = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       fileHash = Value(fileHash),
       fileSize = Value(fileSize),
       format = Value(format),
       rowTotal = Value(rowTotal),
       rowOk = Value(rowOk),
       rowSkip = Value(rowSkip),
       rowFail = Value(rowFail),
       startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<ImportBatch> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<String>? fileHash,
    Expression<int>? fileSize,
    Expression<String>? encoding,
    Expression<String>? format,
    Expression<int>? rowTotal,
    Expression<int>? rowOk,
    Expression<int>? rowSkip,
    Expression<int>? rowFail,
    Expression<String>? strategy,
    Expression<int>? startedAt,
    Expression<int>? finishedAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (fileHash != null) 'file_hash': fileHash,
      if (fileSize != null) 'file_size': fileSize,
      if (encoding != null) 'encoding': encoding,
      if (format != null) 'format': format,
      if (rowTotal != null) 'row_total': rowTotal,
      if (rowOk != null) 'row_ok': rowOk,
      if (rowSkip != null) 'row_skip': rowSkip,
      if (rowFail != null) 'row_fail': rowFail,
      if (strategy != null) 'strategy': strategy,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportBatchTableCompanion copyWith({
    Value<String>? id,
    Value<String>? fileName,
    Value<String>? fileHash,
    Value<int>? fileSize,
    Value<String?>? encoding,
    Value<String>? format,
    Value<int>? rowTotal,
    Value<int>? rowOk,
    Value<int>? rowSkip,
    Value<int>? rowFail,
    Value<String?>? strategy,
    Value<int>? startedAt,
    Value<int?>? finishedAt,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return ImportBatchTableCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      fileHash: fileHash ?? this.fileHash,
      fileSize: fileSize ?? this.fileSize,
      encoding: encoding ?? this.encoding,
      format: format ?? this.format,
      rowTotal: rowTotal ?? this.rowTotal,
      rowOk: rowOk ?? this.rowOk,
      rowSkip: rowSkip ?? this.rowSkip,
      rowFail: rowFail ?? this.rowFail,
      strategy: strategy ?? this.strategy,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (fileHash.present) {
      map['file_hash'] = Variable<String>(fileHash.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (encoding.present) {
      map['encoding'] = Variable<String>(encoding.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (rowTotal.present) {
      map['row_total'] = Variable<int>(rowTotal.value);
    }
    if (rowOk.present) {
      map['row_ok'] = Variable<int>(rowOk.value);
    }
    if (rowSkip.present) {
      map['row_skip'] = Variable<int>(rowSkip.value);
    }
    if (rowFail.present) {
      map['row_fail'] = Variable<int>(rowFail.value);
    }
    if (strategy.present) {
      map['strategy'] = Variable<String>(strategy.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchTableCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('fileHash: $fileHash, ')
          ..write('fileSize: $fileSize, ')
          ..write('encoding: $encoding, ')
          ..write('format: $format, ')
          ..write('rowTotal: $rowTotal, ')
          ..write('rowOk: $rowOk, ')
          ..write('rowSkip: $rowSkip, ')
          ..write('rowFail: $rowFail, ')
          ..write('strategy: $strategy, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TxnTableTable extends TxnTable with TableInfo<$TxnTableTable, Txn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TxnTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES account (id)',
    ),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('CNY'),
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _counterpartyMeta = const VerificationMeta(
    'counterparty',
  );
  @override
  late final GeneratedColumn<String> counterparty = GeneratedColumn<String>(
    'counterparty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _counterpartyAcctMeta = const VerificationMeta(
    'counterpartyAcct',
  );
  @override
  late final GeneratedColumn<String> counterpartyAcct = GeneratedColumn<String>(
    'counterparty_acct',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _counterpartyBankMeta = const VerificationMeta(
    'counterpartyBank',
  );
  @override
  late final GeneratedColumn<String> counterpartyBank = GeneratedColumn<String>(
    'counterparty_bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serialNoMeta = const VerificationMeta(
    'serialNo',
  );
  @override
  late final GeneratedColumn<String> serialNo = GeneratedColumn<String>(
    'serial_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unionpayNoMeta = const VerificationMeta(
    'unionpayNo',
  );
  @override
  late final GeneratedColumn<String> unionpayNo = GeneratedColumn<String>(
    'unionpay_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id)',
    ),
  );
  static const VerificationMeta _balanceAfterMinorMeta = const VerificationMeta(
    'balanceAfterMinor',
  );
  @override
  late final GeneratedColumn<int> balanceAfterMinor = GeneratedColumn<int>(
    'balance_after_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _importBatchIdMeta = const VerificationMeta(
    'importBatchId',
  );
  @override
  late final GeneratedColumn<String> importBatchId = GeneratedColumn<String>(
    'import_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES import_batch (id)',
    ),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTimeMeta = const VerificationMeta(
    'rawTime',
  );
  @override
  late final GeneratedColumn<String> rawTime = GeneratedColumn<String>(
    'raw_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    occurredAt,
    amountMinor,
    currency,
    direction,
    type,
    counterparty,
    counterpartyAcct,
    counterpartyBank,
    serialNo,
    unionpayNo,
    note,
    categoryId,
    balanceAfterMinor,
    source,
    importBatchId,
    fingerprint,
    rawTime,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'txn';
  @override
  VerificationContext validateIntegrity(
    Insertable<Txn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('counterparty')) {
      context.handle(
        _counterpartyMeta,
        counterparty.isAcceptableOrUnknown(
          data['counterparty']!,
          _counterpartyMeta,
        ),
      );
    }
    if (data.containsKey('counterparty_acct')) {
      context.handle(
        _counterpartyAcctMeta,
        counterpartyAcct.isAcceptableOrUnknown(
          data['counterparty_acct']!,
          _counterpartyAcctMeta,
        ),
      );
    }
    if (data.containsKey('counterparty_bank')) {
      context.handle(
        _counterpartyBankMeta,
        counterpartyBank.isAcceptableOrUnknown(
          data['counterparty_bank']!,
          _counterpartyBankMeta,
        ),
      );
    }
    if (data.containsKey('serial_no')) {
      context.handle(
        _serialNoMeta,
        serialNo.isAcceptableOrUnknown(data['serial_no']!, _serialNoMeta),
      );
    }
    if (data.containsKey('unionpay_no')) {
      context.handle(
        _unionpayNoMeta,
        unionpayNo.isAcceptableOrUnknown(data['unionpay_no']!, _unionpayNoMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('balance_after_minor')) {
      context.handle(
        _balanceAfterMinorMeta,
        balanceAfterMinor.isAcceptableOrUnknown(
          data['balance_after_minor']!,
          _balanceAfterMinorMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('import_batch_id')) {
      context.handle(
        _importBatchIdMeta,
        importBatchId.isAcceptableOrUnknown(
          data['import_batch_id']!,
          _importBatchIdMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('raw_time')) {
      context.handle(
        _rawTimeMeta,
        rawTime.isAcceptableOrUnknown(data['raw_time']!, _rawTimeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Txn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Txn(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      counterparty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty'],
      ),
      counterpartyAcct: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty_acct'],
      ),
      counterpartyBank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterparty_bank'],
      ),
      serialNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_no'],
      ),
      unionpayNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unionpay_no'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      balanceAfterMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_after_minor'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      importBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_batch_id'],
      ),
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      rawTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_time'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TxnTableTable createAlias(String alias) {
    return $TxnTableTable(attachedDatabase, alias);
  }
}

class Txn extends DataClass implements Insertable<Txn> {
  final String id;
  final String accountId;
  final int occurredAt;

  /// 有符号：收入 > 0，支出 < 0
  final int amountMinor;
  final String currency;

  /// income | expense | transfer | refund
  final String direction;
  final String? type;
  final String? counterparty;
  final String? counterpartyAcct;

  /// 对方银行（如「平安银行」「交通银行」）；v2 起单独存，不再从户名字串拆。
  final String? counterpartyBank;

  /// 流水号（银行流水号 / 交易流水号）。
  final String? serialNo;

  /// 银联指令号（转账详情页用）。
  final String? unionpayNo;
  final String? note;
  final String? categoryId;
  final int? balanceAfterMinor;

  /// import | manual
  final String source;
  final String? importBatchId;
  final String fingerprint;
  final String? rawTime;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const Txn({
    required this.id,
    required this.accountId,
    required this.occurredAt,
    required this.amountMinor,
    required this.currency,
    required this.direction,
    this.type,
    this.counterparty,
    this.counterpartyAcct,
    this.counterpartyBank,
    this.serialNo,
    this.unionpayNo,
    this.note,
    this.categoryId,
    this.balanceAfterMinor,
    required this.source,
    this.importBatchId,
    required this.fingerprint,
    this.rawTime,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    map['direction'] = Variable<String>(direction);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || counterparty != null) {
      map['counterparty'] = Variable<String>(counterparty);
    }
    if (!nullToAbsent || counterpartyAcct != null) {
      map['counterparty_acct'] = Variable<String>(counterpartyAcct);
    }
    if (!nullToAbsent || counterpartyBank != null) {
      map['counterparty_bank'] = Variable<String>(counterpartyBank);
    }
    if (!nullToAbsent || serialNo != null) {
      map['serial_no'] = Variable<String>(serialNo);
    }
    if (!nullToAbsent || unionpayNo != null) {
      map['unionpay_no'] = Variable<String>(unionpayNo);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || balanceAfterMinor != null) {
      map['balance_after_minor'] = Variable<int>(balanceAfterMinor);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || importBatchId != null) {
      map['import_batch_id'] = Variable<String>(importBatchId);
    }
    map['fingerprint'] = Variable<String>(fingerprint);
    if (!nullToAbsent || rawTime != null) {
      map['raw_time'] = Variable<String>(rawTime);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TxnTableCompanion toCompanion(bool nullToAbsent) {
    return TxnTableCompanion(
      id: Value(id),
      accountId: Value(accountId),
      occurredAt: Value(occurredAt),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      direction: Value(direction),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      counterparty: counterparty == null && nullToAbsent
          ? const Value.absent()
          : Value(counterparty),
      counterpartyAcct: counterpartyAcct == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyAcct),
      counterpartyBank: counterpartyBank == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyBank),
      serialNo: serialNo == null && nullToAbsent
          ? const Value.absent()
          : Value(serialNo),
      unionpayNo: unionpayNo == null && nullToAbsent
          ? const Value.absent()
          : Value(unionpayNo),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      balanceAfterMinor: balanceAfterMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceAfterMinor),
      source: Value(source),
      importBatchId: importBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(importBatchId),
      fingerprint: Value(fingerprint),
      rawTime: rawTime == null && nullToAbsent
          ? const Value.absent()
          : Value(rawTime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Txn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Txn(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      direction: serializer.fromJson<String>(json['direction']),
      type: serializer.fromJson<String?>(json['type']),
      counterparty: serializer.fromJson<String?>(json['counterparty']),
      counterpartyAcct: serializer.fromJson<String?>(json['counterpartyAcct']),
      counterpartyBank: serializer.fromJson<String?>(json['counterpartyBank']),
      serialNo: serializer.fromJson<String?>(json['serialNo']),
      unionpayNo: serializer.fromJson<String?>(json['unionpayNo']),
      note: serializer.fromJson<String?>(json['note']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      balanceAfterMinor: serializer.fromJson<int?>(json['balanceAfterMinor']),
      source: serializer.fromJson<String>(json['source']),
      importBatchId: serializer.fromJson<String?>(json['importBatchId']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      rawTime: serializer.fromJson<String?>(json['rawTime']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'direction': serializer.toJson<String>(direction),
      'type': serializer.toJson<String?>(type),
      'counterparty': serializer.toJson<String?>(counterparty),
      'counterpartyAcct': serializer.toJson<String?>(counterpartyAcct),
      'counterpartyBank': serializer.toJson<String?>(counterpartyBank),
      'serialNo': serializer.toJson<String?>(serialNo),
      'unionpayNo': serializer.toJson<String?>(unionpayNo),
      'note': serializer.toJson<String?>(note),
      'categoryId': serializer.toJson<String?>(categoryId),
      'balanceAfterMinor': serializer.toJson<int?>(balanceAfterMinor),
      'source': serializer.toJson<String>(source),
      'importBatchId': serializer.toJson<String?>(importBatchId),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'rawTime': serializer.toJson<String?>(rawTime),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Txn copyWith({
    String? id,
    String? accountId,
    int? occurredAt,
    int? amountMinor,
    String? currency,
    String? direction,
    Value<String?> type = const Value.absent(),
    Value<String?> counterparty = const Value.absent(),
    Value<String?> counterpartyAcct = const Value.absent(),
    Value<String?> counterpartyBank = const Value.absent(),
    Value<String?> serialNo = const Value.absent(),
    Value<String?> unionpayNo = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<int?> balanceAfterMinor = const Value.absent(),
    String? source,
    Value<String?> importBatchId = const Value.absent(),
    String? fingerprint,
    Value<String?> rawTime = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => Txn(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    occurredAt: occurredAt ?? this.occurredAt,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    direction: direction ?? this.direction,
    type: type.present ? type.value : this.type,
    counterparty: counterparty.present ? counterparty.value : this.counterparty,
    counterpartyAcct: counterpartyAcct.present
        ? counterpartyAcct.value
        : this.counterpartyAcct,
    counterpartyBank: counterpartyBank.present
        ? counterpartyBank.value
        : this.counterpartyBank,
    serialNo: serialNo.present ? serialNo.value : this.serialNo,
    unionpayNo: unionpayNo.present ? unionpayNo.value : this.unionpayNo,
    note: note.present ? note.value : this.note,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    balanceAfterMinor: balanceAfterMinor.present
        ? balanceAfterMinor.value
        : this.balanceAfterMinor,
    source: source ?? this.source,
    importBatchId: importBatchId.present
        ? importBatchId.value
        : this.importBatchId,
    fingerprint: fingerprint ?? this.fingerprint,
    rawTime: rawTime.present ? rawTime.value : this.rawTime,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Txn copyWithCompanion(TxnTableCompanion data) {
    return Txn(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      direction: data.direction.present ? data.direction.value : this.direction,
      type: data.type.present ? data.type.value : this.type,
      counterparty: data.counterparty.present
          ? data.counterparty.value
          : this.counterparty,
      counterpartyAcct: data.counterpartyAcct.present
          ? data.counterpartyAcct.value
          : this.counterpartyAcct,
      counterpartyBank: data.counterpartyBank.present
          ? data.counterpartyBank.value
          : this.counterpartyBank,
      serialNo: data.serialNo.present ? data.serialNo.value : this.serialNo,
      unionpayNo: data.unionpayNo.present
          ? data.unionpayNo.value
          : this.unionpayNo,
      note: data.note.present ? data.note.value : this.note,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      balanceAfterMinor: data.balanceAfterMinor.present
          ? data.balanceAfterMinor.value
          : this.balanceAfterMinor,
      source: data.source.present ? data.source.value : this.source,
      importBatchId: data.importBatchId.present
          ? data.importBatchId.value
          : this.importBatchId,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      rawTime: data.rawTime.present ? data.rawTime.value : this.rawTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Txn(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('counterparty: $counterparty, ')
          ..write('counterpartyAcct: $counterpartyAcct, ')
          ..write('counterpartyBank: $counterpartyBank, ')
          ..write('serialNo: $serialNo, ')
          ..write('unionpayNo: $unionpayNo, ')
          ..write('note: $note, ')
          ..write('categoryId: $categoryId, ')
          ..write('balanceAfterMinor: $balanceAfterMinor, ')
          ..write('source: $source, ')
          ..write('importBatchId: $importBatchId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rawTime: $rawTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    accountId,
    occurredAt,
    amountMinor,
    currency,
    direction,
    type,
    counterparty,
    counterpartyAcct,
    counterpartyBank,
    serialNo,
    unionpayNo,
    note,
    categoryId,
    balanceAfterMinor,
    source,
    importBatchId,
    fingerprint,
    rawTime,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Txn &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.occurredAt == this.occurredAt &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.direction == this.direction &&
          other.type == this.type &&
          other.counterparty == this.counterparty &&
          other.counterpartyAcct == this.counterpartyAcct &&
          other.counterpartyBank == this.counterpartyBank &&
          other.serialNo == this.serialNo &&
          other.unionpayNo == this.unionpayNo &&
          other.note == this.note &&
          other.categoryId == this.categoryId &&
          other.balanceAfterMinor == this.balanceAfterMinor &&
          other.source == this.source &&
          other.importBatchId == this.importBatchId &&
          other.fingerprint == this.fingerprint &&
          other.rawTime == this.rawTime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TxnTableCompanion extends UpdateCompanion<Txn> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<int> occurredAt;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<String> direction;
  final Value<String?> type;
  final Value<String?> counterparty;
  final Value<String?> counterpartyAcct;
  final Value<String?> counterpartyBank;
  final Value<String?> serialNo;
  final Value<String?> unionpayNo;
  final Value<String?> note;
  final Value<String?> categoryId;
  final Value<int?> balanceAfterMinor;
  final Value<String> source;
  final Value<String?> importBatchId;
  final Value<String> fingerprint;
  final Value<String?> rawTime;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const TxnTableCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.direction = const Value.absent(),
    this.type = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.counterpartyAcct = const Value.absent(),
    this.counterpartyBank = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.unionpayNo = const Value.absent(),
    this.note = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.balanceAfterMinor = const Value.absent(),
    this.source = const Value.absent(),
    this.importBatchId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rawTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TxnTableCompanion.insert({
    required String id,
    required String accountId,
    required int occurredAt,
    required int amountMinor,
    this.currency = const Value.absent(),
    required String direction,
    this.type = const Value.absent(),
    this.counterparty = const Value.absent(),
    this.counterpartyAcct = const Value.absent(),
    this.counterpartyBank = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.unionpayNo = const Value.absent(),
    this.note = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.balanceAfterMinor = const Value.absent(),
    required String source,
    this.importBatchId = const Value.absent(),
    required String fingerprint,
    this.rawTime = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       occurredAt = Value(occurredAt),
       amountMinor = Value(amountMinor),
       direction = Value(direction),
       source = Value(source),
       fingerprint = Value(fingerprint),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Txn> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<int>? occurredAt,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? direction,
    Expression<String>? type,
    Expression<String>? counterparty,
    Expression<String>? counterpartyAcct,
    Expression<String>? counterpartyBank,
    Expression<String>? serialNo,
    Expression<String>? unionpayNo,
    Expression<String>? note,
    Expression<String>? categoryId,
    Expression<int>? balanceAfterMinor,
    Expression<String>? source,
    Expression<String>? importBatchId,
    Expression<String>? fingerprint,
    Expression<String>? rawTime,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (direction != null) 'direction': direction,
      if (type != null) 'type': type,
      if (counterparty != null) 'counterparty': counterparty,
      if (counterpartyAcct != null) 'counterparty_acct': counterpartyAcct,
      if (counterpartyBank != null) 'counterparty_bank': counterpartyBank,
      if (serialNo != null) 'serial_no': serialNo,
      if (unionpayNo != null) 'unionpay_no': unionpayNo,
      if (note != null) 'note': note,
      if (categoryId != null) 'category_id': categoryId,
      if (balanceAfterMinor != null) 'balance_after_minor': balanceAfterMinor,
      if (source != null) 'source': source,
      if (importBatchId != null) 'import_batch_id': importBatchId,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (rawTime != null) 'raw_time': rawTime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TxnTableCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<int>? occurredAt,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<String>? direction,
    Value<String?>? type,
    Value<String?>? counterparty,
    Value<String?>? counterpartyAcct,
    Value<String?>? counterpartyBank,
    Value<String?>? serialNo,
    Value<String?>? unionpayNo,
    Value<String?>? note,
    Value<String?>? categoryId,
    Value<int?>? balanceAfterMinor,
    Value<String>? source,
    Value<String?>? importBatchId,
    Value<String>? fingerprint,
    Value<String?>? rawTime,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TxnTableCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      occurredAt: occurredAt ?? this.occurredAt,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      direction: direction ?? this.direction,
      type: type ?? this.type,
      counterparty: counterparty ?? this.counterparty,
      counterpartyAcct: counterpartyAcct ?? this.counterpartyAcct,
      counterpartyBank: counterpartyBank ?? this.counterpartyBank,
      serialNo: serialNo ?? this.serialNo,
      unionpayNo: unionpayNo ?? this.unionpayNo,
      note: note ?? this.note,
      categoryId: categoryId ?? this.categoryId,
      balanceAfterMinor: balanceAfterMinor ?? this.balanceAfterMinor,
      source: source ?? this.source,
      importBatchId: importBatchId ?? this.importBatchId,
      fingerprint: fingerprint ?? this.fingerprint,
      rawTime: rawTime ?? this.rawTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (counterparty.present) {
      map['counterparty'] = Variable<String>(counterparty.value);
    }
    if (counterpartyAcct.present) {
      map['counterparty_acct'] = Variable<String>(counterpartyAcct.value);
    }
    if (counterpartyBank.present) {
      map['counterparty_bank'] = Variable<String>(counterpartyBank.value);
    }
    if (serialNo.present) {
      map['serial_no'] = Variable<String>(serialNo.value);
    }
    if (unionpayNo.present) {
      map['unionpay_no'] = Variable<String>(unionpayNo.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (balanceAfterMinor.present) {
      map['balance_after_minor'] = Variable<int>(balanceAfterMinor.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (importBatchId.present) {
      map['import_batch_id'] = Variable<String>(importBatchId.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (rawTime.present) {
      map['raw_time'] = Variable<String>(rawTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TxnTableCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('counterparty: $counterparty, ')
          ..write('counterpartyAcct: $counterpartyAcct, ')
          ..write('counterpartyBank: $counterpartyBank, ')
          ..write('serialNo: $serialNo, ')
          ..write('unionpayNo: $unionpayNo, ')
          ..write('note: $note, ')
          ..write('categoryId: $categoryId, ')
          ..write('balanceAfterMinor: $balanceAfterMinor, ')
          ..write('source: $source, ')
          ..write('importBatchId: $importBatchId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rawTime: $rawTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportErrorTableTable extends ImportErrorTable
    with TableInfo<$ImportErrorTableTable, ImportError> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportErrorTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES import_batch (id)',
    ),
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  @override
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, batchId, lineNo, code, detail];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_error';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportError> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportError map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportError(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
    );
  }

  @override
  $ImportErrorTableTable createAlias(String alias) {
    return $ImportErrorTableTable(attachedDatabase, alias);
  }
}

class ImportError extends DataClass implements Insertable<ImportError> {
  final String id;
  final String batchId;
  final int lineNo;
  final String code;
  final String? detail;
  const ImportError({
    required this.id,
    required this.batchId,
    required this.lineNo,
    required this.code,
    this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_id'] = Variable<String>(batchId);
    map['line_no'] = Variable<int>(lineNo);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    return map;
  }

  ImportErrorTableCompanion toCompanion(bool nullToAbsent) {
    return ImportErrorTableCompanion(
      id: Value(id),
      batchId: Value(batchId),
      lineNo: Value(lineNo),
      code: Value(code),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
    );
  }

  factory ImportError.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportError(
      id: serializer.fromJson<String>(json['id']),
      batchId: serializer.fromJson<String>(json['batchId']),
      lineNo: serializer.fromJson<int>(json['lineNo']),
      code: serializer.fromJson<String>(json['code']),
      detail: serializer.fromJson<String?>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchId': serializer.toJson<String>(batchId),
      'lineNo': serializer.toJson<int>(lineNo),
      'code': serializer.toJson<String>(code),
      'detail': serializer.toJson<String?>(detail),
    };
  }

  ImportError copyWith({
    String? id,
    String? batchId,
    int? lineNo,
    String? code,
    Value<String?> detail = const Value.absent(),
  }) => ImportError(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    lineNo: lineNo ?? this.lineNo,
    code: code ?? this.code,
    detail: detail.present ? detail.value : this.detail,
  );
  ImportError copyWithCompanion(ImportErrorTableCompanion data) {
    return ImportError(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      code: data.code.present ? data.code.value : this.code,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportError(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('lineNo: $lineNo, ')
          ..write('code: $code, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, batchId, lineNo, code, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportError &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.lineNo == this.lineNo &&
          other.code == this.code &&
          other.detail == this.detail);
}

class ImportErrorTableCompanion extends UpdateCompanion<ImportError> {
  final Value<String> id;
  final Value<String> batchId;
  final Value<int> lineNo;
  final Value<String> code;
  final Value<String?> detail;
  final Value<int> rowid;
  const ImportErrorTableCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.code = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportErrorTableCompanion.insert({
    required String id,
    required String batchId,
    required int lineNo,
    required String code,
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchId = Value(batchId),
       lineNo = Value(lineNo),
       code = Value(code);
  static Insertable<ImportError> custom({
    Expression<String>? id,
    Expression<String>? batchId,
    Expression<int>? lineNo,
    Expression<String>? code,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (lineNo != null) 'line_no': lineNo,
      if (code != null) 'code': code,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportErrorTableCompanion copyWith({
    Value<String>? id,
    Value<String>? batchId,
    Value<int>? lineNo,
    Value<String>? code,
    Value<String?>? detail,
    Value<int>? rowid,
  }) {
    return ImportErrorTableCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      lineNo: lineNo ?? this.lineNo,
      code: code ?? this.code,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportErrorTableCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('lineNo: $lineNo, ')
          ..write('code: $code, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryRuleTableTable extends CategoryRuleTable
    with TableInfo<$CategoryRuleTableTable, CategoryRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryRuleTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchFieldMeta = const VerificationMeta(
    'matchField',
  );
  @override
  late final GeneratedColumn<String> matchField = GeneratedColumn<String>(
    'match_field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id)',
    ),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _hitCountMeta = const VerificationMeta(
    'hitCount',
  );
  @override
  late final GeneratedColumn<int> hitCount = GeneratedColumn<int>(
    'hit_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchField,
    pattern,
    categoryId,
    priority,
    source,
    hitCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_rule';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_field')) {
      context.handle(
        _matchFieldMeta,
        matchField.isAcceptableOrUnknown(data['match_field']!, _matchFieldMeta),
      );
    } else if (isInserting) {
      context.missing(_matchFieldMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('hit_count')) {
      context.handle(
        _hitCountMeta,
        hitCount.isAcceptableOrUnknown(data['hit_count']!, _hitCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchField: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_field'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      hitCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hit_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CategoryRuleTableTable createAlias(String alias) {
    return $CategoryRuleTableTable(attachedDatabase, alias);
  }
}

class CategoryRule extends DataClass implements Insertable<CategoryRule> {
  final String id;

  /// counterparty | note
  final String matchField;
  final String pattern;
  final String categoryId;
  final int priority;

  /// builtin | user
  final String source;
  final int hitCount;
  final int createdAt;
  const CategoryRule({
    required this.id,
    required this.matchField,
    required this.pattern,
    required this.categoryId,
    required this.priority,
    required this.source,
    required this.hitCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_field'] = Variable<String>(matchField);
    map['pattern'] = Variable<String>(pattern);
    map['category_id'] = Variable<String>(categoryId);
    map['priority'] = Variable<int>(priority);
    map['source'] = Variable<String>(source);
    map['hit_count'] = Variable<int>(hitCount);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CategoryRuleTableCompanion toCompanion(bool nullToAbsent) {
    return CategoryRuleTableCompanion(
      id: Value(id),
      matchField: Value(matchField),
      pattern: Value(pattern),
      categoryId: Value(categoryId),
      priority: Value(priority),
      source: Value(source),
      hitCount: Value(hitCount),
      createdAt: Value(createdAt),
    );
  }

  factory CategoryRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRule(
      id: serializer.fromJson<String>(json['id']),
      matchField: serializer.fromJson<String>(json['matchField']),
      pattern: serializer.fromJson<String>(json['pattern']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      priority: serializer.fromJson<int>(json['priority']),
      source: serializer.fromJson<String>(json['source']),
      hitCount: serializer.fromJson<int>(json['hitCount']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchField': serializer.toJson<String>(matchField),
      'pattern': serializer.toJson<String>(pattern),
      'categoryId': serializer.toJson<String>(categoryId),
      'priority': serializer.toJson<int>(priority),
      'source': serializer.toJson<String>(source),
      'hitCount': serializer.toJson<int>(hitCount),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CategoryRule copyWith({
    String? id,
    String? matchField,
    String? pattern,
    String? categoryId,
    int? priority,
    String? source,
    int? hitCount,
    int? createdAt,
  }) => CategoryRule(
    id: id ?? this.id,
    matchField: matchField ?? this.matchField,
    pattern: pattern ?? this.pattern,
    categoryId: categoryId ?? this.categoryId,
    priority: priority ?? this.priority,
    source: source ?? this.source,
    hitCount: hitCount ?? this.hitCount,
    createdAt: createdAt ?? this.createdAt,
  );
  CategoryRule copyWithCompanion(CategoryRuleTableCompanion data) {
    return CategoryRule(
      id: data.id.present ? data.id.value : this.id,
      matchField: data.matchField.present
          ? data.matchField.value
          : this.matchField,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      priority: data.priority.present ? data.priority.value : this.priority,
      source: data.source.present ? data.source.value : this.source,
      hitCount: data.hitCount.present ? data.hitCount.value : this.hitCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRule(')
          ..write('id: $id, ')
          ..write('matchField: $matchField, ')
          ..write('pattern: $pattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('priority: $priority, ')
          ..write('source: $source, ')
          ..write('hitCount: $hitCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchField,
    pattern,
    categoryId,
    priority,
    source,
    hitCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRule &&
          other.id == this.id &&
          other.matchField == this.matchField &&
          other.pattern == this.pattern &&
          other.categoryId == this.categoryId &&
          other.priority == this.priority &&
          other.source == this.source &&
          other.hitCount == this.hitCount &&
          other.createdAt == this.createdAt);
}

class CategoryRuleTableCompanion extends UpdateCompanion<CategoryRule> {
  final Value<String> id;
  final Value<String> matchField;
  final Value<String> pattern;
  final Value<String> categoryId;
  final Value<int> priority;
  final Value<String> source;
  final Value<int> hitCount;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CategoryRuleTableCompanion({
    this.id = const Value.absent(),
    this.matchField = const Value.absent(),
    this.pattern = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.priority = const Value.absent(),
    this.source = const Value.absent(),
    this.hitCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryRuleTableCompanion.insert({
    required String id,
    required String matchField,
    required String pattern,
    required String categoryId,
    this.priority = const Value.absent(),
    required String source,
    this.hitCount = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchField = Value(matchField),
       pattern = Value(pattern),
       categoryId = Value(categoryId),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<CategoryRule> custom({
    Expression<String>? id,
    Expression<String>? matchField,
    Expression<String>? pattern,
    Expression<String>? categoryId,
    Expression<int>? priority,
    Expression<String>? source,
    Expression<int>? hitCount,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchField != null) 'match_field': matchField,
      if (pattern != null) 'pattern': pattern,
      if (categoryId != null) 'category_id': categoryId,
      if (priority != null) 'priority': priority,
      if (source != null) 'source': source,
      if (hitCount != null) 'hit_count': hitCount,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryRuleTableCompanion copyWith({
    Value<String>? id,
    Value<String>? matchField,
    Value<String>? pattern,
    Value<String>? categoryId,
    Value<int>? priority,
    Value<String>? source,
    Value<int>? hitCount,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CategoryRuleTableCompanion(
      id: id ?? this.id,
      matchField: matchField ?? this.matchField,
      pattern: pattern ?? this.pattern,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      hitCount: hitCount ?? this.hitCount,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (matchField.present) {
      map['match_field'] = Variable<String>(matchField.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (hitCount.present) {
      map['hit_count'] = Variable<int>(hitCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRuleTableCompanion(')
          ..write('id: $id, ')
          ..write('matchField: $matchField, ')
          ..write('pattern: $pattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('priority: $priority, ')
          ..write('source: $source, ')
          ..write('hitCount: $hitCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final int updatedAt;
  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSetting copyWith({String? key, String? value, int? updatedAt}) =>
      AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSetting copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String value,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountTableTable accountTable = $AccountTableTable(this);
  late final $CategoryTableTable categoryTable = $CategoryTableTable(this);
  late final $ImportBatchTableTable importBatchTable = $ImportBatchTableTable(
    this,
  );
  late final $TxnTableTable txnTable = $TxnTableTable(this);
  late final $ImportErrorTableTable importErrorTable = $ImportErrorTableTable(
    this,
  );
  late final $CategoryRuleTableTable categoryRuleTable =
      $CategoryRuleTableTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final Index idxAccountType = Index(
    'idx_account_type',
    'CREATE INDEX idx_account_type ON account (type)',
  );
  late final Index uqCategoryName = Index(
    'uq_category_name',
    'CREATE UNIQUE INDEX uq_category_name ON category (name)',
  );
  late final Index uqTxnFingerprint = Index(
    'uq_txn_fingerprint',
    'CREATE UNIQUE INDEX uq_txn_fingerprint ON txn (fingerprint)',
  );
  late final Index idxTxnTime = Index(
    'idx_txn_time',
    'CREATE INDEX idx_txn_time ON txn (occurred_at)',
  );
  late final Index idxTxnAccountTime = Index(
    'idx_txn_account_time',
    'CREATE INDEX idx_txn_account_time ON txn (account_id, occurred_at)',
  );
  late final Index idxTxnCategoryTime = Index(
    'idx_txn_category_time',
    'CREATE INDEX idx_txn_category_time ON txn (category_id, occurred_at)',
  );
  late final Index idxImportErrorBatch = Index(
    'idx_import_error_batch',
    'CREATE INDEX idx_import_error_batch ON import_error (batch_id)',
  );
  late final Index idxRulePriority = Index(
    'idx_rule_priority',
    'CREATE INDEX idx_rule_priority ON category_rule (priority)',
  );
  late final AccountDao accountDao = AccountDao(this as AppDatabase);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final TxnDao txnDao = TxnDao(this as AppDatabase);
  late final ImportDao importDao = ImportDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accountTable,
    categoryTable,
    importBatchTable,
    txnTable,
    importErrorTable,
    categoryRuleTable,
    appSettingsTable,
    idxAccountType,
    uqCategoryName,
    uqTxnFingerprint,
    idxTxnTime,
    idxTxnAccountTime,
    idxTxnCategoryTime,
    idxImportErrorBatch,
    idxRulePriority,
  ];
}

typedef $$AccountTableTableCreateCompanionBuilder =
    AccountTableCompanion Function({
      required String id,
      required String name,
      Value<String?> numberMasked,
      Value<String?> numberHash,
      Value<String?> institution,
      required String type,
      Value<String> currency,
      Value<int> balanceMinor,
      Value<int?> creditLimitMinor,
      Value<int?> availableMinor,
      Value<int?> billDay,
      Value<int?> repayDay,
      Value<int> colorIndex,
      Value<int> sortOrder,
      Value<int> isArchived,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AccountTableTableUpdateCompanionBuilder =
    AccountTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> numberMasked,
      Value<String?> numberHash,
      Value<String?> institution,
      Value<String> type,
      Value<String> currency,
      Value<int> balanceMinor,
      Value<int?> creditLimitMinor,
      Value<int?> availableMinor,
      Value<int?> billDay,
      Value<int?> repayDay,
      Value<int> colorIndex,
      Value<int> sortOrder,
      Value<int> isArchived,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$AccountTableTableReferences
    extends BaseReferences<_$AppDatabase, $AccountTableTable, Account> {
  $$AccountTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TxnTableTable, List<Txn>> _txnTableRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.txnTable,
    aliasName: 'account__id__txn__account_id',
  );

  $$TxnTableTableProcessedTableManager get txnTableRefs {
    final manager = $$TxnTableTableTableManager(
      $_db,
      $_db.txnTable,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_txnTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountTableTableFilterComposer
    extends Composer<_$AppDatabase, $AccountTableTable> {
  $$AccountTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numberMasked => $composableBuilder(
    column: $table.numberMasked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numberHash => $composableBuilder(
    column: $table.numberHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billDay => $composableBuilder(
    column: $table.billDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repayDay => $composableBuilder(
    column: $table.repayDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> txnTableRefs(
    Expression<bool> Function($$TxnTableTableFilterComposer f) f,
  ) {
    final $$TxnTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableFilterComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountTableTable> {
  $$AccountTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numberMasked => $composableBuilder(
    column: $table.numberMasked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numberHash => $composableBuilder(
    column: $table.numberHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billDay => $composableBuilder(
    column: $table.billDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repayDay => $composableBuilder(
    column: $table.repayDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountTableTable> {
  $$AccountTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get numberMasked => $composableBuilder(
    column: $table.numberMasked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numberHash => $composableBuilder(
    column: $table.numberHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billDay =>
      $composableBuilder(column: $table.billDay, builder: (column) => column);

  GeneratedColumn<int> get repayDay =>
      $composableBuilder(column: $table.repayDay, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> txnTableRefs<T extends Object>(
    Expression<T> Function($$TxnTableTableAnnotationComposer a) f,
  ) {
    final $$TxnTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableAnnotationComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountTableTable,
          Account,
          $$AccountTableTableFilterComposer,
          $$AccountTableTableOrderingComposer,
          $$AccountTableTableAnnotationComposer,
          $$AccountTableTableCreateCompanionBuilder,
          $$AccountTableTableUpdateCompanionBuilder,
          (Account, $$AccountTableTableReferences),
          Account,
          PrefetchHooks Function({bool txnTableRefs})
        > {
  $$AccountTableTableTableManager(_$AppDatabase db, $AccountTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> numberMasked = const Value.absent(),
                Value<String?> numberHash = const Value.absent(),
                Value<String?> institution = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> billDay = const Value.absent(),
                Value<int?> repayDay = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountTableCompanion(
                id: id,
                name: name,
                numberMasked: numberMasked,
                numberHash: numberHash,
                institution: institution,
                type: type,
                currency: currency,
                balanceMinor: balanceMinor,
                creditLimitMinor: creditLimitMinor,
                availableMinor: availableMinor,
                billDay: billDay,
                repayDay: repayDay,
                colorIndex: colorIndex,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> numberMasked = const Value.absent(),
                Value<String?> numberHash = const Value.absent(),
                Value<String?> institution = const Value.absent(),
                required String type,
                Value<String> currency = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> billDay = const Value.absent(),
                Value<int?> repayDay = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountTableCompanion.insert(
                id: id,
                name: name,
                numberMasked: numberMasked,
                numberHash: numberHash,
                institution: institution,
                type: type,
                currency: currency,
                balanceMinor: balanceMinor,
                creditLimitMinor: creditLimitMinor,
                availableMinor: availableMinor,
                billDay: billDay,
                repayDay: repayDay,
                colorIndex: colorIndex,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountTableTable, Account>(table),
                  $$AccountTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({txnTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (txnTableRefs) db.txnTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (txnTableRefs)
                    await $_getPrefetchedDataByColumns<
                      Account,
                      $AccountTableTable,
                      Txn,
                      $TxnTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$AccountTableTableReferences
                          ._txnTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AccountTableTableReferences(
                            db,
                            table,
                            p0,
                          ).txnTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'account_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccountTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountTableTable,
      Account,
      $$AccountTableTableFilterComposer,
      $$AccountTableTableOrderingComposer,
      $$AccountTableTableAnnotationComposer,
      $$AccountTableTableCreateCompanionBuilder,
      $$AccountTableTableUpdateCompanionBuilder,
      (Account, $$AccountTableTableReferences),
      Account,
      PrefetchHooks Function({bool txnTableRefs})
    >;
typedef $$CategoryTableTableCreateCompanionBuilder =
    CategoryTableCompanion Function({
      required String id,
      required String name,
      required String kind,
      required String icon,
      required int colorIndex,
      Value<int> sortOrder,
      Value<int> isSystem,
      Value<int> rowid,
    });
typedef $$CategoryTableTableUpdateCompanionBuilder =
    CategoryTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> kind,
      Value<String> icon,
      Value<int> colorIndex,
      Value<int> sortOrder,
      Value<int> isSystem,
      Value<int> rowid,
    });

final class $$CategoryTableTableReferences
    extends BaseReferences<_$AppDatabase, $CategoryTableTable, Category> {
  $$CategoryTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TxnTableTable, List<Txn>> _txnTableRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.txnTable,
    aliasName: 'category__id__txn__category_id',
  );

  $$TxnTableTableProcessedTableManager get txnTableRefs {
    final manager = $$TxnTableTableTableManager(
      $_db,
      $_db.txnTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_txnTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CategoryRuleTableTable, List<CategoryRule>>
  _categoryRuleTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryRuleTable,
        aliasName: 'category__id__category_rule__category_id',
      );

  $$CategoryRuleTableTableProcessedTableManager get categoryRuleTableRefs {
    final manager = $$CategoryRuleTableTableTableManager(
      $_db,
      $_db.categoryRuleTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoryRuleTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> txnTableRefs(
    Expression<bool> Function($$TxnTableTableFilterComposer f) f,
  ) {
    final $$TxnTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableFilterComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoryRuleTableRefs(
    Expression<bool> Function($$CategoryRuleTableTableFilterComposer f) f,
  ) {
    final $$CategoryRuleTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryRuleTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryRuleTableTableFilterComposer(
            $db: $db,
            $table: $db.categoryRuleTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryTableTable> {
  $$CategoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  Expression<T> txnTableRefs<T extends Object>(
    Expression<T> Function($$TxnTableTableAnnotationComposer a) f,
  ) {
    final $$TxnTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableAnnotationComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoryRuleTableRefs<T extends Object>(
    Expression<T> Function($$CategoryRuleTableTableAnnotationComposer a) f,
  ) {
    final $$CategoryRuleTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.categoryRuleTable,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryRuleTableTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryRuleTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryTableTable,
          Category,
          $$CategoryTableTableFilterComposer,
          $$CategoryTableTableOrderingComposer,
          $$CategoryTableTableAnnotationComposer,
          $$CategoryTableTableCreateCompanionBuilder,
          $$CategoryTableTableUpdateCompanionBuilder,
          (Category, $$CategoryTableTableReferences),
          Category,
          PrefetchHooks Function({
            bool txnTableRefs,
            bool categoryRuleTableRefs,
          })
        > {
  $$CategoryTableTableTableManager(_$AppDatabase db, $CategoryTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryTableCompanion(
                id: id,
                name: name,
                kind: kind,
                icon: icon,
                colorIndex: colorIndex,
                sortOrder: sortOrder,
                isSystem: isSystem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String kind,
                required String icon,
                required int colorIndex,
                Value<int> sortOrder = const Value.absent(),
                Value<int> isSystem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryTableCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                icon: icon,
                colorIndex: colorIndex,
                sortOrder: sortOrder,
                isSystem: isSystem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryTableTable, Category>(table),
                  $$CategoryTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({txnTableRefs = false, categoryRuleTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (txnTableRefs) db.txnTable,
                    if (categoryRuleTableRefs) db.categoryRuleTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (txnTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoryTableTable,
                          Txn,
                          $TxnTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoryTableTableReferences
                              ._txnTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoryTableTableReferences(
                                db,
                                table,
                                p0,
                              ).txnTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (categoryRuleTableRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoryTableTable,
                          CategoryRule,
                          $CategoryRuleTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoryTableTableReferences
                              ._categoryRuleTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoryTableTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryRuleTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryTableTable,
      Category,
      $$CategoryTableTableFilterComposer,
      $$CategoryTableTableOrderingComposer,
      $$CategoryTableTableAnnotationComposer,
      $$CategoryTableTableCreateCompanionBuilder,
      $$CategoryTableTableUpdateCompanionBuilder,
      (Category, $$CategoryTableTableReferences),
      Category,
      PrefetchHooks Function({bool txnTableRefs, bool categoryRuleTableRefs})
    >;
typedef $$ImportBatchTableTableCreateCompanionBuilder =
    ImportBatchTableCompanion Function({
      required String id,
      required String fileName,
      required String fileHash,
      required int fileSize,
      Value<String?> encoding,
      required String format,
      required int rowTotal,
      required int rowOk,
      required int rowSkip,
      required int rowFail,
      Value<String?> strategy,
      required int startedAt,
      Value<int?> finishedAt,
      required String status,
      Value<int> rowid,
    });
typedef $$ImportBatchTableTableUpdateCompanionBuilder =
    ImportBatchTableCompanion Function({
      Value<String> id,
      Value<String> fileName,
      Value<String> fileHash,
      Value<int> fileSize,
      Value<String?> encoding,
      Value<String> format,
      Value<int> rowTotal,
      Value<int> rowOk,
      Value<int> rowSkip,
      Value<int> rowFail,
      Value<String?> strategy,
      Value<int> startedAt,
      Value<int?> finishedAt,
      Value<String> status,
      Value<int> rowid,
    });

final class $$ImportBatchTableTableReferences
    extends BaseReferences<_$AppDatabase, $ImportBatchTableTable, ImportBatch> {
  $$ImportBatchTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TxnTableTable, List<Txn>> _txnTableRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.txnTable,
    aliasName: 'import_batch__id__txn__import_batch_id',
  );

  $$TxnTableTableProcessedTableManager get txnTableRefs {
    final manager = $$TxnTableTableTableManager(
      $_db,
      $_db.txnTable,
    ).filter((f) => f.importBatchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_txnTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ImportErrorTableTable, List<ImportError>>
  _importErrorTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.importErrorTable,
    aliasName: 'import_batch__id__import_error__batch_id',
  );

  $$ImportErrorTableTableProcessedTableManager get importErrorTableRefs {
    final manager = $$ImportErrorTableTableTableManager(
      $_db,
      $_db.importErrorTable,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _importErrorTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ImportBatchTableTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBatchTableTable> {
  $$ImportBatchTableTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encoding => $composableBuilder(
    column: $table.encoding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowTotal => $composableBuilder(
    column: $table.rowTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowOk => $composableBuilder(
    column: $table.rowOk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowSkip => $composableBuilder(
    column: $table.rowSkip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowFail => $composableBuilder(
    column: $table.rowFail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> txnTableRefs(
    Expression<bool> Function($$TxnTableTableFilterComposer f) f,
  ) {
    final $$TxnTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.importBatchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableFilterComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> importErrorTableRefs(
    Expression<bool> Function($$ImportErrorTableTableFilterComposer f) f,
  ) {
    final $$ImportErrorTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importErrorTable,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportErrorTableTableFilterComposer(
            $db: $db,
            $table: $db.importErrorTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ImportBatchTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBatchTableTable> {
  $$ImportBatchTableTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encoding => $composableBuilder(
    column: $table.encoding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowTotal => $composableBuilder(
    column: $table.rowTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowOk => $composableBuilder(
    column: $table.rowOk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowSkip => $composableBuilder(
    column: $table.rowSkip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowFail => $composableBuilder(
    column: $table.rowFail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportBatchTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBatchTableTable> {
  $$ImportBatchTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get fileHash =>
      $composableBuilder(column: $table.fileHash, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get encoding =>
      $composableBuilder(column: $table.encoding, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get rowTotal =>
      $composableBuilder(column: $table.rowTotal, builder: (column) => column);

  GeneratedColumn<int> get rowOk =>
      $composableBuilder(column: $table.rowOk, builder: (column) => column);

  GeneratedColumn<int> get rowSkip =>
      $composableBuilder(column: $table.rowSkip, builder: (column) => column);

  GeneratedColumn<int> get rowFail =>
      $composableBuilder(column: $table.rowFail, builder: (column) => column);

  GeneratedColumn<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> txnTableRefs<T extends Object>(
    Expression<T> Function($$TxnTableTableAnnotationComposer a) f,
  ) {
    final $$TxnTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.txnTable,
      getReferencedColumn: (t) => t.importBatchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TxnTableTableAnnotationComposer(
            $db: $db,
            $table: $db.txnTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> importErrorTableRefs<T extends Object>(
    Expression<T> Function($$ImportErrorTableTableAnnotationComposer a) f,
  ) {
    final $$ImportErrorTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importErrorTable,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportErrorTableTableAnnotationComposer(
            $db: $db,
            $table: $db.importErrorTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ImportBatchTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBatchTableTable,
          ImportBatch,
          $$ImportBatchTableTableFilterComposer,
          $$ImportBatchTableTableOrderingComposer,
          $$ImportBatchTableTableAnnotationComposer,
          $$ImportBatchTableTableCreateCompanionBuilder,
          $$ImportBatchTableTableUpdateCompanionBuilder,
          (ImportBatch, $$ImportBatchTableTableReferences),
          ImportBatch,
          PrefetchHooks Function({bool txnTableRefs, bool importErrorTableRefs})
        > {
  $$ImportBatchTableTableTableManager(
    _$AppDatabase db,
    $ImportBatchTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> fileHash = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String?> encoding = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int> rowTotal = const Value.absent(),
                Value<int> rowOk = const Value.absent(),
                Value<int> rowSkip = const Value.absent(),
                Value<int> rowFail = const Value.absent(),
                Value<String?> strategy = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> finishedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchTableCompanion(
                id: id,
                fileName: fileName,
                fileHash: fileHash,
                fileSize: fileSize,
                encoding: encoding,
                format: format,
                rowTotal: rowTotal,
                rowOk: rowOk,
                rowSkip: rowSkip,
                rowFail: rowFail,
                strategy: strategy,
                startedAt: startedAt,
                finishedAt: finishedAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fileName,
                required String fileHash,
                required int fileSize,
                Value<String?> encoding = const Value.absent(),
                required String format,
                required int rowTotal,
                required int rowOk,
                required int rowSkip,
                required int rowFail,
                Value<String?> strategy = const Value.absent(),
                required int startedAt,
                Value<int?> finishedAt = const Value.absent(),
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchTableCompanion.insert(
                id: id,
                fileName: fileName,
                fileHash: fileHash,
                fileSize: fileSize,
                encoding: encoding,
                format: format,
                rowTotal: rowTotal,
                rowOk: rowOk,
                rowSkip: rowSkip,
                rowFail: rowFail,
                strategy: strategy,
                startedAt: startedAt,
                finishedAt: finishedAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportBatchTableTable, ImportBatch>(table),
                  $$ImportBatchTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({txnTableRefs = false, importErrorTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (txnTableRefs) db.txnTable,
                    if (importErrorTableRefs) db.importErrorTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (txnTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ImportBatch,
                          $ImportBatchTableTable,
                          Txn,
                          $TxnTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ImportBatchTableTableReferences
                              ._txnTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ImportBatchTableTableReferences(
                                db,
                                table,
                                p0,
                              ).txnTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'import_batch_id',
                          typedResults: items,
                        ),
                      if (importErrorTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ImportBatch,
                          $ImportBatchTableTable,
                          ImportError,
                          $ImportErrorTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ImportBatchTableTableReferences
                              ._importErrorTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ImportBatchTableTableReferences(
                                db,
                                table,
                                p0,
                              ).importErrorTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'batch_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ImportBatchTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBatchTableTable,
      ImportBatch,
      $$ImportBatchTableTableFilterComposer,
      $$ImportBatchTableTableOrderingComposer,
      $$ImportBatchTableTableAnnotationComposer,
      $$ImportBatchTableTableCreateCompanionBuilder,
      $$ImportBatchTableTableUpdateCompanionBuilder,
      (ImportBatch, $$ImportBatchTableTableReferences),
      ImportBatch,
      PrefetchHooks Function({bool txnTableRefs, bool importErrorTableRefs})
    >;
typedef $$TxnTableTableCreateCompanionBuilder = TxnTableCompanion Function({
  required String id,
  required String accountId,
  required int occurredAt,
  required int amountMinor,
  Value<String> currency,
  required String direction,
  Value<String?> type,
  Value<String?> counterparty,
  Value<String?> counterpartyAcct,
  Value<String?> counterpartyBank,
  Value<String?> serialNo,
  Value<String?> unionpayNo,
  Value<String?> note,
  Value<String?> categoryId,
  Value<int?> balanceAfterMinor,
  required String source,
  Value<String?> importBatchId,
  required String fingerprint,
  Value<String?> rawTime,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$TxnTableTableUpdateCompanionBuilder = TxnTableCompanion Function({
  Value<String> id,
  Value<String> accountId,
  Value<int> occurredAt,
  Value<int> amountMinor,
  Value<String> currency,
  Value<String> direction,
  Value<String?> type,
  Value<String?> counterparty,
  Value<String?> counterpartyAcct,
  Value<String?> counterpartyBank,
  Value<String?> serialNo,
  Value<String?> unionpayNo,
  Value<String?> note,
  Value<String?> categoryId,
  Value<int?> balanceAfterMinor,
  Value<String> source,
  Value<String?> importBatchId,
  Value<String> fingerprint,
  Value<String?> rawTime,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

final class $$TxnTableTableReferences
    extends BaseReferences<_$AppDatabase, $TxnTableTable, Txn> {
  $$TxnTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountTableTable _accountIdTable(_$AppDatabase db) =>
      db.accountTable.createAlias('txn__account_id__account__id');

  $$AccountTableTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountTableTableTableManager(
      $_db,
      $_db.accountTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoryTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoryTable.createAlias('txn__category_id__category__id');

  $$CategoryTableTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoryTableTableTableManager(
      $_db,
      $_db.categoryTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ImportBatchTableTable _importBatchIdTable(_$AppDatabase db) =>
      db.importBatchTable.createAlias('txn__import_batch_id__import_batch__id');

  $$ImportBatchTableTableProcessedTableManager? get importBatchId {
    final $_column = $_itemColumn<String>('import_batch_id');
    if ($_column == null) return null;
    final manager = $$ImportBatchTableTableTableManager(
      $_db,
      $_db.importBatchTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_importBatchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TxnTableTableFilterComposer
    extends Composer<_$AppDatabase, $TxnTableTable> {
  $$TxnTableTableFilterComposer({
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

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartyAcct => $composableBuilder(
    column: $table.counterpartyAcct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartyBank => $composableBuilder(
    column: $table.counterpartyBank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unionpayNo => $composableBuilder(
    column: $table.unionpayNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceAfterMinor => $composableBuilder(
    column: $table.balanceAfterMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawTime => $composableBuilder(
    column: $table.rawTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountTableTableFilterComposer get accountId {
    final $$AccountTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountTableTableFilterComposer(
            $db: $db,
            $table: $db.accountTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableFilterComposer get categoryId {
    final $$CategoryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableFilterComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ImportBatchTableTableFilterComposer get importBatchId {
    final $$ImportBatchTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.importBatchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableFilterComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TxnTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TxnTableTable> {
  $$TxnTableTableOrderingComposer({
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

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartyAcct => $composableBuilder(
    column: $table.counterpartyAcct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartyBank => $composableBuilder(
    column: $table.counterpartyBank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNo => $composableBuilder(
    column: $table.serialNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unionpayNo => $composableBuilder(
    column: $table.unionpayNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceAfterMinor => $composableBuilder(
    column: $table.balanceAfterMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawTime => $composableBuilder(
    column: $table.rawTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountTableTableOrderingComposer get accountId {
    final $$AccountTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableOrderingComposer get categoryId {
    final $$CategoryTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ImportBatchTableTableOrderingComposer get importBatchId {
    final $$ImportBatchTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.importBatchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableOrderingComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TxnTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TxnTableTable> {
  $$TxnTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get counterparty => $composableBuilder(
    column: $table.counterparty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get counterpartyAcct => $composableBuilder(
    column: $table.counterpartyAcct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get counterpartyBank => $composableBuilder(
    column: $table.counterpartyBank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serialNo =>
      $composableBuilder(column: $table.serialNo, builder: (column) => column);

  GeneratedColumn<String> get unionpayNo => $composableBuilder(
    column: $table.unionpayNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get balanceAfterMinor => $composableBuilder(
    column: $table.balanceAfterMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawTime =>
      $composableBuilder(column: $table.rawTime, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$AccountTableTableAnnotationComposer get accountId {
    final $$AccountTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoryTableTableAnnotationComposer get categoryId {
    final $$CategoryTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ImportBatchTableTableAnnotationComposer get importBatchId {
    final $$ImportBatchTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.importBatchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableAnnotationComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TxnTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TxnTableTable,
          Txn,
          $$TxnTableTableFilterComposer,
          $$TxnTableTableOrderingComposer,
          $$TxnTableTableAnnotationComposer,
          $$TxnTableTableCreateCompanionBuilder,
          $$TxnTableTableUpdateCompanionBuilder,
          (Txn, $$TxnTableTableReferences),
          Txn,
          PrefetchHooks Function({
            bool accountId,
            bool categoryId,
            bool importBatchId,
          })
        > {
  $$TxnTableTableTableManager(_$AppDatabase db, $TxnTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TxnTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TxnTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TxnTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String?> counterpartyAcct = const Value.absent(),
                Value<String?> counterpartyBank = const Value.absent(),
                Value<String?> serialNo = const Value.absent(),
                Value<String?> unionpayNo = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int?> balanceAfterMinor = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> importBatchId = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String?> rawTime = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TxnTableCompanion(
                id: id,
                accountId: accountId,
                occurredAt: occurredAt,
                amountMinor: amountMinor,
                currency: currency,
                direction: direction,
                type: type,
                counterparty: counterparty,
                counterpartyAcct: counterpartyAcct,
                counterpartyBank: counterpartyBank,
                serialNo: serialNo,
                unionpayNo: unionpayNo,
                note: note,
                categoryId: categoryId,
                balanceAfterMinor: balanceAfterMinor,
                source: source,
                importBatchId: importBatchId,
                fingerprint: fingerprint,
                rawTime: rawTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required int occurredAt,
                required int amountMinor,
                Value<String> currency = const Value.absent(),
                required String direction,
                Value<String?> type = const Value.absent(),
                Value<String?> counterparty = const Value.absent(),
                Value<String?> counterpartyAcct = const Value.absent(),
                Value<String?> counterpartyBank = const Value.absent(),
                Value<String?> serialNo = const Value.absent(),
                Value<String?> unionpayNo = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int?> balanceAfterMinor = const Value.absent(),
                required String source,
                Value<String?> importBatchId = const Value.absent(),
                required String fingerprint,
                Value<String?> rawTime = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TxnTableCompanion.insert(
                id: id,
                accountId: accountId,
                occurredAt: occurredAt,
                amountMinor: amountMinor,
                currency: currency,
                direction: direction,
                type: type,
                counterparty: counterparty,
                counterpartyAcct: counterpartyAcct,
                counterpartyBank: counterpartyBank,
                serialNo: serialNo,
                unionpayNo: unionpayNo,
                note: note,
                categoryId: categoryId,
                balanceAfterMinor: balanceAfterMinor,
                source: source,
                importBatchId: importBatchId,
                fingerprint: fingerprint,
                rawTime: rawTime,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TxnTableTable, Txn>(table),
                  $$TxnTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({accountId = false, categoryId = false, importBatchId = false}) {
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
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$TxnTableTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$TxnTableTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$TxnTableTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$TxnTableTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (importBatchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.importBatchId,
                            referencedTable: $$TxnTableTableReferences
                                ._importBatchIdTable(db),
                            referencedColumn: $$TxnTableTableReferences
                                ._importBatchIdTable(db)
                                .id,
                          ) as T;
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

typedef $$TxnTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TxnTableTable,
      Txn,
      $$TxnTableTableFilterComposer,
      $$TxnTableTableOrderingComposer,
      $$TxnTableTableAnnotationComposer,
      $$TxnTableTableCreateCompanionBuilder,
      $$TxnTableTableUpdateCompanionBuilder,
      (Txn, $$TxnTableTableReferences),
      Txn,
      PrefetchHooks Function({
        bool accountId,
        bool categoryId,
        bool importBatchId,
      })
    >;
typedef $$ImportErrorTableTableCreateCompanionBuilder =
    ImportErrorTableCompanion Function({
      required String id,
      required String batchId,
      required int lineNo,
      required String code,
      Value<String?> detail,
      Value<int> rowid,
    });
typedef $$ImportErrorTableTableUpdateCompanionBuilder =
    ImportErrorTableCompanion Function({
      Value<String> id,
      Value<String> batchId,
      Value<int> lineNo,
      Value<String> code,
      Value<String?> detail,
      Value<int> rowid,
    });

final class $$ImportErrorTableTableReferences
    extends BaseReferences<_$AppDatabase, $ImportErrorTableTable, ImportError> {
  $$ImportErrorTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ImportBatchTableTable _batchIdTable(_$AppDatabase db) => db
      .importBatchTable
      .createAlias('import_error__batch_id__import_batch__id');

  $$ImportBatchTableTableProcessedTableManager get batchId {
    final $_column = $_itemColumn<String>('batch_id')!;

    final manager = $$ImportBatchTableTableTableManager(
      $_db,
      $_db.importBatchTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ImportErrorTableTableFilterComposer
    extends Composer<_$AppDatabase, $ImportErrorTableTable> {
  $$ImportErrorTableTableFilterComposer({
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

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  $$ImportBatchTableTableFilterComposer get batchId {
    final $$ImportBatchTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableFilterComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportErrorTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportErrorTableTable> {
  $$ImportErrorTableTableOrderingComposer({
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

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  $$ImportBatchTableTableOrderingComposer get batchId {
    final $$ImportBatchTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableOrderingComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportErrorTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportErrorTableTable> {
  $$ImportErrorTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  $$ImportBatchTableTableAnnotationComposer get batchId {
    final $$ImportBatchTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatchTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchTableTableAnnotationComposer(
            $db: $db,
            $table: $db.importBatchTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportErrorTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportErrorTableTable,
          ImportError,
          $$ImportErrorTableTableFilterComposer,
          $$ImportErrorTableTableOrderingComposer,
          $$ImportErrorTableTableAnnotationComposer,
          $$ImportErrorTableTableCreateCompanionBuilder,
          $$ImportErrorTableTableUpdateCompanionBuilder,
          (ImportError, $$ImportErrorTableTableReferences),
          ImportError,
          PrefetchHooks Function({bool batchId})
        > {
  $$ImportErrorTableTableTableManager(
    _$AppDatabase db,
    $ImportErrorTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportErrorTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportErrorTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportErrorTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportErrorTableCompanion(
                id: id,
                batchId: batchId,
                lineNo: lineNo,
                code: code,
                detail: detail,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchId,
                required int lineNo,
                required String code,
                Value<String?> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportErrorTableCompanion.insert(
                id: id,
                batchId: batchId,
                lineNo: lineNo,
                code: code,
                detail: detail,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportErrorTableTable, ImportError>(table),
                  $$ImportErrorTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({batchId = false}) {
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
                    if (batchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.batchId,
                        referencedTable: $$ImportErrorTableTableReferences
                            ._batchIdTable(db),
                        referencedColumn: $$ImportErrorTableTableReferences
                            ._batchIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ImportErrorTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportErrorTableTable,
      ImportError,
      $$ImportErrorTableTableFilterComposer,
      $$ImportErrorTableTableOrderingComposer,
      $$ImportErrorTableTableAnnotationComposer,
      $$ImportErrorTableTableCreateCompanionBuilder,
      $$ImportErrorTableTableUpdateCompanionBuilder,
      (ImportError, $$ImportErrorTableTableReferences),
      ImportError,
      PrefetchHooks Function({bool batchId})
    >;
typedef $$CategoryRuleTableTableCreateCompanionBuilder =
    CategoryRuleTableCompanion Function({
      required String id,
      required String matchField,
      required String pattern,
      required String categoryId,
      Value<int> priority,
      required String source,
      Value<int> hitCount,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$CategoryRuleTableTableUpdateCompanionBuilder =
    CategoryRuleTableCompanion Function({
      Value<String> id,
      Value<String> matchField,
      Value<String> pattern,
      Value<String> categoryId,
      Value<int> priority,
      Value<String> source,
      Value<int> hitCount,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$CategoryRuleTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $CategoryRuleTableTable, CategoryRule> {
  $$CategoryRuleTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoryTableTable _categoryIdTable(_$AppDatabase db) =>
      db.categoryTable.createAlias('category_rule__category_id__category__id');

  $$CategoryTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoryTableTableTableManager(
      $_db,
      $_db.categoryTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoryRuleTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryRuleTableTable> {
  $$CategoryRuleTableTableFilterComposer({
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

  ColumnFilters<String> get matchField => $composableBuilder(
    column: $table.matchField,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hitCount => $composableBuilder(
    column: $table.hitCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoryTableTableFilterComposer get categoryId {
    final $$CategoryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableFilterComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRuleTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryRuleTableTable> {
  $$CategoryRuleTableTableOrderingComposer({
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

  ColumnOrderings<String> get matchField => $composableBuilder(
    column: $table.matchField,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hitCount => $composableBuilder(
    column: $table.hitCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoryTableTableOrderingComposer get categoryId {
    final $$CategoryTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRuleTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryRuleTableTable> {
  $$CategoryRuleTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchField => $composableBuilder(
    column: $table.matchField,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get hitCount =>
      $composableBuilder(column: $table.hitCount, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CategoryTableTableAnnotationComposer get categoryId {
    final $$CategoryTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRuleTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryRuleTableTable,
          CategoryRule,
          $$CategoryRuleTableTableFilterComposer,
          $$CategoryRuleTableTableOrderingComposer,
          $$CategoryRuleTableTableAnnotationComposer,
          $$CategoryRuleTableTableCreateCompanionBuilder,
          $$CategoryRuleTableTableUpdateCompanionBuilder,
          (CategoryRule, $$CategoryRuleTableTableReferences),
          CategoryRule,
          PrefetchHooks Function({bool categoryId})
        > {
  $$CategoryRuleTableTableTableManager(
    _$AppDatabase db,
    $CategoryRuleTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryRuleTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryRuleTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryRuleTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchField = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> hitCount = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryRuleTableCompanion(
                id: id,
                matchField: matchField,
                pattern: pattern,
                categoryId: categoryId,
                priority: priority,
                source: source,
                hitCount: hitCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchField,
                required String pattern,
                required String categoryId,
                Value<int> priority = const Value.absent(),
                required String source,
                Value<int> hitCount = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoryRuleTableCompanion.insert(
                id: id,
                matchField: matchField,
                pattern: pattern,
                categoryId: categoryId,
                priority: priority,
                source: source,
                hitCount: hitCount,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryRuleTableTable, CategoryRule>(table),
                  $$CategoryRuleTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$CategoryRuleTableTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$CategoryRuleTableTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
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

typedef $$CategoryRuleTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryRuleTableTable,
      CategoryRule,
      $$CategoryRuleTableTableFilterComposer,
      $$CategoryRuleTableTableOrderingComposer,
      $$CategoryRuleTableTableAnnotationComposer,
      $$CategoryRuleTableTableCreateCompanionBuilder,
      $$CategoryRuleTableTableUpdateCompanionBuilder,
      (CategoryRule, $$CategoryRuleTableTableReferences),
      CategoryRule,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String value,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSetting,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSetting,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountTableTableTableManager get accountTable =>
      $$AccountTableTableTableManager(_db, _db.accountTable);
  $$CategoryTableTableTableManager get categoryTable =>
      $$CategoryTableTableTableManager(_db, _db.categoryTable);
  $$ImportBatchTableTableTableManager get importBatchTable =>
      $$ImportBatchTableTableTableManager(_db, _db.importBatchTable);
  $$TxnTableTableTableManager get txnTable =>
      $$TxnTableTableTableManager(_db, _db.txnTable);
  $$ImportErrorTableTableTableManager get importErrorTable =>
      $$ImportErrorTableTableTableManager(_db, _db.importErrorTable);
  $$CategoryRuleTableTableTableManager get categoryRuleTable =>
      $$CategoryRuleTableTableTableManager(_db, _db.categoryRuleTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}

mixin _$AccountDaoMixin on DatabaseAccessor<AppDatabase> {
  $AccountTableTable get accountTable => attachedDatabase.accountTable;
  AccountDaoManager get managers => AccountDaoManager(this);
}

class AccountDaoManager {
  final _$AccountDaoMixin _db;
  AccountDaoManager(this._db);
  $$AccountTableTableTableManager get accountTable =>
      $$AccountTableTableTableManager(_db.attachedDatabase, _db.accountTable);
}

mixin _$CategoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoryTableTable get categoryTable => attachedDatabase.categoryTable;
  CategoryDaoManager get managers => CategoryDaoManager(this);
}

class CategoryDaoManager {
  final _$CategoryDaoMixin _db;
  CategoryDaoManager(this._db);
  $$CategoryTableTableTableManager get categoryTable =>
      $$CategoryTableTableTableManager(_db.attachedDatabase, _db.categoryTable);
}

mixin _$TxnDaoMixin on DatabaseAccessor<AppDatabase> {
  $AccountTableTable get accountTable => attachedDatabase.accountTable;
  $CategoryTableTable get categoryTable => attachedDatabase.categoryTable;
  $ImportBatchTableTable get importBatchTable =>
      attachedDatabase.importBatchTable;
  $TxnTableTable get txnTable => attachedDatabase.txnTable;
  TxnDaoManager get managers => TxnDaoManager(this);
}

class TxnDaoManager {
  final _$TxnDaoMixin _db;
  TxnDaoManager(this._db);
  $$AccountTableTableTableManager get accountTable =>
      $$AccountTableTableTableManager(_db.attachedDatabase, _db.accountTable);
  $$CategoryTableTableTableManager get categoryTable =>
      $$CategoryTableTableTableManager(_db.attachedDatabase, _db.categoryTable);
  $$ImportBatchTableTableTableManager get importBatchTable =>
      $$ImportBatchTableTableTableManager(
        _db.attachedDatabase,
        _db.importBatchTable,
      );
  $$TxnTableTableTableManager get txnTable =>
      $$TxnTableTableTableManager(_db.attachedDatabase, _db.txnTable);
}

mixin _$ImportDaoMixin on DatabaseAccessor<AppDatabase> {
  $ImportBatchTableTable get importBatchTable =>
      attachedDatabase.importBatchTable;
  $ImportErrorTableTable get importErrorTable =>
      attachedDatabase.importErrorTable;
  $AccountTableTable get accountTable => attachedDatabase.accountTable;
  $CategoryTableTable get categoryTable => attachedDatabase.categoryTable;
  $TxnTableTable get txnTable => attachedDatabase.txnTable;
  ImportDaoManager get managers => ImportDaoManager(this);
}

class ImportDaoManager {
  final _$ImportDaoMixin _db;
  ImportDaoManager(this._db);
  $$ImportBatchTableTableTableManager get importBatchTable =>
      $$ImportBatchTableTableTableManager(
        _db.attachedDatabase,
        _db.importBatchTable,
      );
  $$ImportErrorTableTableTableManager get importErrorTable =>
      $$ImportErrorTableTableTableManager(
        _db.attachedDatabase,
        _db.importErrorTable,
      );
  $$AccountTableTableTableManager get accountTable =>
      $$AccountTableTableTableManager(_db.attachedDatabase, _db.accountTable);
  $$CategoryTableTableTableManager get categoryTable =>
      $$CategoryTableTableTableManager(_db.attachedDatabase, _db.categoryTable);
  $$TxnTableTableTableManager get txnTable =>
      $$TxnTableTableTableManager(_db.attachedDatabase, _db.txnTable);
}

mixin _$SettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppSettingsTableTable get appSettingsTable =>
      attachedDatabase.appSettingsTable;
  SettingsDaoManager get managers => SettingsDaoManager(this);
}

class SettingsDaoManager {
  final _$SettingsDaoMixin _db;
  SettingsDaoManager(this._db);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(
        _db.attachedDatabase,
        _db.appSettingsTable,
      );
}

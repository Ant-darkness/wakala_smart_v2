import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/debtor.dart';

class DebtModel extends Debtor {
  const DebtModel({
    required super.id,
    required super.customerName,
    required super.totalAmount,
    required super.paidAmount,
    required super.balanceAmount,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.customerPhone,
    super.dueDate,
    super.notes,
    super.createdBy,
    super.settledAt,
    super.deletedAt,
  });

  factory DebtModel.fromDatabase(db.Debtor record) {
    return DebtModel(
      id: record.id,
      customerName: record.customerName,
      customerPhone: record.customerPhone,
      totalAmount: record.totalAmount,
      paidAmount: record.paidAmount,
      balanceAmount: record.balanceAmount,
      dueDate: record.dueDate == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(record.dueDate! * 1000),
      status: record.status,
      notes: record.notes,
      createdBy: record.createdBy,
      createdAt: DateTime.fromMillisecondsSinceEpoch(record.createdAt * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(record.updatedAt * 1000),
      settledAt: record.settledAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(record.settledAt! * 1000),
      deletedAt: record.deletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(record.deletedAt! * 1000),
    );
  }

  factory DebtModel.fromEntity(Debtor debtor) {
    return DebtModel(
      id: debtor.id,
      customerName: debtor.customerName,
      customerPhone: debtor.customerPhone,
      totalAmount: debtor.totalAmount,
      paidAmount: debtor.paidAmount,
      balanceAmount: debtor.balanceAmount,
      dueDate: debtor.dueDate,
      status: debtor.status,
      notes: debtor.notes,
      createdBy: debtor.createdBy,
      createdAt: debtor.createdAt,
      updatedAt: debtor.updatedAt,
      settledAt: debtor.settledAt,
      deletedAt: debtor.deletedAt,
    );
  }

  factory DebtModel.fromJson(Map<String, dynamic> json) {
    DateTime? readDate(dynamic value) {
      if (value == null) return null;

      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value * 1000);
      }

      if (value is String) {
        final parsedNumber = int.tryParse(value);

        if (parsedNumber != null) {
          return DateTime.fromMillisecondsSinceEpoch(parsedNumber * 1000);
        }

        return DateTime.tryParse(value);
      }

      return null;
    }

    DateTime readRequiredDate(dynamic value, String field) {
      final date = readDate(value);

      if (date == null) {
        throw FormatException('Invalid or missing date: $field');
      }

      return date;
    }

    return DebtModel(
      id: json['id'] as String,
      customerName:
          json['customer_name'] as String? ?? json['customerName'] as String,
      customerPhone:
          json['customer_phone'] as String? ?? json['customerPhone'] as String?,
      totalAmount:
          json['total_amount']?.toString() ??
          json['totalAmount']?.toString() ??
          '0',
      paidAmount:
          json['paid_amount']?.toString() ??
          json['paidAmount']?.toString() ??
          '0',
      balanceAmount:
          json['balance_amount']?.toString() ??
          json['balanceAmount']?.toString() ??
          '0',
      dueDate: readDate(json['due_date'] ?? json['dueDate']),
      status: json['status'] as String? ?? 'UNSETTLED',
      notes: json['notes'] as String?,
      createdBy: json['created_by'] as String? ?? json['createdBy'] as String?,
      createdAt: readRequiredDate(
        json['created_at'] ?? json['createdAt'],
        'created_at',
      ),
      updatedAt: readRequiredDate(
        json['updated_at'] ?? json['updatedAt'],
        'updated_at',
      ),
      settledAt: readDate(json['settled_at'] ?? json['settledAt']),
      deletedAt: readDate(json['deleted_at'] ?? json['deletedAt']),
    );
  }

  db.DebtorsCompanion toCompanion() {
    return db.DebtorsCompanion.insert(
      id: id,
      customerName: customerName,
      customerPhone: drift.Value(customerPhone),
      totalAmount: totalAmount,
      paidAmount: drift.Value(paidAmount),
      balanceAmount: balanceAmount,
      dueDate: drift.Value(_toUnixSeconds(dueDate)),
      status: drift.Value(status),
      notes: drift.Value(notes),
      createdBy: drift.Value(createdBy),
      createdAt: _toUnixSeconds(createdAt)!,
      updatedAt: _toUnixSeconds(updatedAt)!,
      settledAt: drift.Value(_toUnixSeconds(settledAt)),
      deletedAt: drift.Value(_toUnixSeconds(deletedAt)),
    );
  }

  db.DebtorsCompanion toUpdateCompanion() {
    return db.DebtorsCompanion(
      id: drift.Value(id),
      customerName: drift.Value(customerName),
      customerPhone: drift.Value(customerPhone),
      totalAmount: drift.Value(totalAmount),
      paidAmount: drift.Value(paidAmount),
      balanceAmount: drift.Value(balanceAmount),
      dueDate: drift.Value(_toUnixSeconds(dueDate)),
      status: drift.Value(status),
      notes: drift.Value(notes),
      createdBy: drift.Value(createdBy),
      createdAt: drift.Value(_toUnixSeconds(createdAt)!),
      updatedAt: drift.Value(_toUnixSeconds(updatedAt)!),
      settledAt: drift.Value(_toUnixSeconds(settledAt)),
      deletedAt: drift.Value(_toUnixSeconds(deletedAt)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'balance_amount': balanceAmount,
      'due_date': _toUnixSeconds(dueDate),
      'status': status,
      'notes': notes,
      'created_by': createdBy,
      'created_at': _toUnixSeconds(createdAt),
      'updated_at': _toUnixSeconds(updatedAt),
      'settled_at': _toUnixSeconds(settledAt),
      'deleted_at': _toUnixSeconds(deletedAt),
    };
  }

  static int? _toUnixSeconds(DateTime? value) {
    return value?.millisecondsSinceEpoch == null
        ? null
        : value!.millisecondsSinceEpoch ~/ 1000;
  }
}

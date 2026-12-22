
import 'package:drift/drift.dart';

class Tasks extends Table {
  TextColumn get id => text()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get description =>
      text().withDefault(const Constant(''))();

  TextColumn get priority =>
      text().withDefault(const Constant('medium'))();

  DateTimeColumn get dueDate => dateTime().nullable()();

  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

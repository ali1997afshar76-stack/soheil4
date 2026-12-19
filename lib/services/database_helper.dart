import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:overtime_manager/models/employee.dart';
import 'package:overtime_manager/models/overtime_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'overtime.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        personnel_code TEXT UNIQUE NOT NULL,
        department TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE overtime_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        employee_id INTEGER NOT NULL,
        employee_name TEXT NOT NULL,
        date_shamsi TEXT NOT NULL,
        date_gregorian TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        calculated_overtime_hours REAL NOT NULL,
        is_weekend_or_holiday INTEGER NOT NULL,
        notes TEXT,
        FOREIGN KEY (employee_id) REFERENCES employees(id)
      )
    ''');
  }

  // --- Employee CRUD ---
  Future<int> insertEmployee(Employee emp) async {
    final db = await database;
    return db.insert('employees', emp.toMap());
  }

  Future<List<Employee>> getEmployees() async {
    final db = await database;
    final maps = await db.query('employees', orderBy: 'name ASC');
    return maps.map((m) => Employee.fromMap(m)).toList();
  }

  Future<int> deleteEmployee(int id) async {
    final db = await database;
    return db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  // --- Overtime Record CRUD ---
  Future<int> insertRecord(OvertimeRecord record) async {
    final db = await database;
    return db.insert('overtime_records', record.toMap());
  }

  Future<List<OvertimeRecord>> getRecords({int? employeeId, int? month, int? year}) async {
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (employeeId != null) {
      where += 'employee_id = ? ';
      args.add(employeeId);
    }
    if (month != null && year != null) {
      // We filter by gregorian date prefix YYYY/MM
      final prefix = '$year/${month.toString().padLeft(2, '0')}';
      if (where.isNotEmpty) where += 'AND ';
      where += "date_gregorian LIKE ?";
      args.add('$prefix%');
    }
    final maps = await db.query('overtime_records', where: where.isNotEmpty ? where : null, whereArgs: args.isNotEmpty ? args : null, orderBy: 'date_shamsi DESC');
    return maps.map((m) => OvertimeRecord.fromMap(m)).toList();
  }

  Future<int> deleteRecord(int id) async {
    final db = await database;
    return db.delete('overtime_records', where: 'id = ?', whereArgs: [id]);
  }
}

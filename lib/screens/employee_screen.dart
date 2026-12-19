import 'package:flutter/material.dart';
import 'package:overtime_manager/models/employee.dart';
import 'package:overtime_manager/services/database_helper.dart';

class EmployeeScreen extends StatefulWidget {
  @override
  _EmployeeScreenState createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  List<Employee> _employees = [];
  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final employees = await _db.getEmployees();
    setState(() => _employees = employees);
  }

  Future<void> _addEmployee() async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final deptCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('افزودن کارکن'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'نام')),
            TextField(controller: codeCtrl, decoration: InputDecoration(labelText: 'کد پرسنلی')),
            TextField(controller: deptCtrl, decoration: InputDecoration(labelText: 'خط تولید / بخش')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('لغو')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty && codeCtrl.text.isNotEmpty) {
                final emp = Employee(name: nameCtrl.text, personnelCode: codeCtrl.text, department: deptCtrl.text);
                await _db.insertEmployee(emp);
                _loadEmployees();
                Navigator.pop(ctx);
              }
            },
            child: Text('ذخیره'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('مدیریت پرسنل')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEmployee,
        child: Icon(Icons.person_add),
      ),
      body: _employees.isEmpty
          ? Center(child: Text('هنوز کارکنی ثبت نشده است'))
          : ListView.builder(
              itemCount: _employees.length,
              itemBuilder: (ctx, i) {
                final emp = _employees[i];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(emp.name, style: TextStyle(fontSize: 16)),
                    subtitle: Text('کد: ${emp.personnelCode} | بخش: ${emp.department}'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await _db.deleteEmployee(emp.id!);
                        _loadEmployees();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:overtime_manager/screens/employee_screen.dart';
import 'package:overtime_manager/screens/add_overtime_screen.dart';
import 'package:overtime_manager/screens/reports_screen.dart';
import 'package:overtime_manager/services/database_helper.dart';
import 'package:overtime_manager/models/overtime_record.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalEmployees = 0;
  double _monthlyTotalHours = 0.0;
  List<OvertimeRecord> _recentRecords = [];
  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final records = await _db.getRecords();
    final now = DateTime.now();
    final currentMonthRecords = records.where((r) {
      final parts = r.dateGregorian.split('/');
      if (parts.length < 2) return false;
      final y = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      return y == now.year && m == now.month;
    }).toList();

    final employees = await _db.getEmployees();
    setState(() {
      _recentRecords = records.take(10).toList();
      _monthlyTotalHours = currentMonthRecords.fold(0.0, (sum, r) => sum + r.calculatedOvertimeHours);
      _totalEmployees = employees.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('داشبورد اضافه‌کاری'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text('سامانه مدیریت'),
              accountEmail: Text('اضافه‌کاری تولید'),
              currentAccountPicture: CircleAvatar(child: Icon(Icons.factory, size: 40)),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('داشبورد'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.people),
              title: Text('مدیریت پرسنل'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => EmployeeScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.add_box),
              title: Text('ثبت اضافه‌کاری'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => AddOvertimeScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.bar_chart),
              title: Text('گزارش‌ها'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ReportsScreen()));
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSummaryCards(),
            SizedBox(height: 24),
            Text('آخرین سوابق', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            _recentRecords.isEmpty
                ? Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('سابقه‌ای ثبت نشده'))))
                : Column(
                    children: _recentRecords.map((r) => Card(
                      child: ListTile(
                        title: Text(r.employeeName),
                        subtitle: Text('تاریخ: ${r.dateShamsi} | ساعات: ${r.calculatedOvertimeHours}'),
                        trailing: Icon(Icons.watch_later, color: Colors.teal),
                      ),
                    )).toList(),
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => AddOvertimeScreen()));
          _loadDashboard();
        },
        icon: Icon(Icons.add),
        label: Text('ثبت اضافه‌کاری'),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(child: _buildCard('پرسنل', '$_totalEmployees', Icons.people, Colors.blue)),
        SizedBox(width: 12),
        Expanded(child: _buildCard('ساعات این ماه', _monthlyTotalHours.toStringAsFixed(1), Icons.timer, Colors.orange)),
      ],
    );
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}

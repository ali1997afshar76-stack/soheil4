import 'package:flutter/material.dart';
import 'package:overtime_manager/models/employee.dart';
import 'package:overtime_manager/models/overtime_record.dart';
import 'package:overtime_manager/services/database_helper.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _db = DatabaseHelper.instance;
  
  List<Employee> _employees = [];
  List<OvertimeRecord> _records = [];
  
  Employee? _selectedEmployee;
  int? _filterMonth;
  int? _filterYear;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final employees = await _db.getEmployees();
    final records = await _db.getRecords(
      employeeId: _selectedEmployee?.id,
      month: _filterMonth,
      year: _filterYear,
    );
    
    if (mounted) {
      setState(() {
        _employees = employees;
        _records = records;
        _filterYear ??= DateTime.now().year;
        _filterMonth ??= DateTime.now().month;
      });
    }
  }

  Future<void> _deleteRecord(int id) async {
    final confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('حذف رکورد'),
        content: Text('آیا از حذف این رکورد مطمئن هستید؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('خیر')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text('بله')),
        ],
      ),
    );
    
    if (confirm == true) {
      await _db.deleteRecord(id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('رکورد حذف شد')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = _records.fold<double>(0, (sum, r) => sum + r.calculatedOvertimeHours);
    
    return Scaffold(
      appBar: AppBar(title: Text('گزارش‌ها و آمار')),
      body: Column(
        children: [
          _buildFilters(),
          Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                title: Text('مجموع ساعات انتخاب شده'),
                trailing: Text('${totalHours.toStringAsFixed(1)}', 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
              ),
            ),
          ),
          Expanded(
            child: _records.isEmpty 
              ? Center(child: Text('رکوردی برای نمایش وجود ندارد'))
              : ListView.builder(
                  itemCount: _records.length,
                  itemBuilder: (ctx, i) {
                    final r = _records[i];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text(r.employeeName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('تاریخ: ${r.dateShamsi}'),
                            Text('ساعت: ${r.startTime} - ${r.endTime}'),
                            Text('ساعات: ${r.calculatedOvertimeHours}', style: TextStyle(color: Colors.blue)),
                            if(r.notes.isNotEmpty) Text('یادداشت: ${r.notes}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteRecord(r.id!),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: EdgeInsets.all(10),
      color: Colors.grey[100],
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<Employee>(
              value: _selectedEmployee,
              hint: Text('همه کارکنان'),
              isDense: true,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: 'کارکن'),
              items: [
                DropdownMenuItem<Employee>(value: null, child: Text('همه')),
                ..._employees.map((e) => DropdownMenuItem<Employee>(value: e, child: Text(e.name))),
              ],
              onChanged: (val) {
                setState(() => _selectedEmployee = val);
                _loadData();
              },
            ),
          ),
          SizedBox(width: 10),
          IconButton(
            onPressed: () => _showMonthFilter(context),
            icon: Icon(Icons.filter_alt),
          ),
        ],
      ),
    );
  }

  void _showMonthFilter(BuildContext context) {
    int tempMonth = _filterMonth ?? DateTime.now().month;
    int tempYear = _filterYear ?? DateTime.now().year;
    
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('فیلتر بر اساس ماه و سال', style: TextStyle(fontSize: 18)),
              SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: tempYear,
                decoration: InputDecoration(labelText: 'سال'),
                items: [1402, 1403, 1404].map((y) => DropdownMenuItem(value: y, child: Text(y.toString()))).toList(),
                onChanged: (v) => setModalState(() => tempYear = v!),
              ),
              SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: tempMonth,
                decoration: InputDecoration(labelText: 'ماه'),
                items: List.generate(12, (i) => i+1).map((m) => DropdownMenuItem(value: m, child: Text(m.toString()))).toList(),
                onChanged: (v) => setModalState(() => tempMonth = v!),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _filterMonth = tempMonth;
                    _filterYear = tempYear;
                  });
                  _loadData();
                  Navigator.pop(ctx);
                }, 
                child: Text('اعمال فیلتر')
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:intl/intl.dart';
import 'package:overtime_manager/models/employee.dart';
import 'package:overtime_manager/models/overtime_record.dart';
import 'package:overtime_manager/services/database_helper.dart';
import 'package:overtime_manager/services/overtime_calculator.dart';
import 'package:overtime_manager/utils/shamsi_date_helper.dart';

class AddOvertimeScreen extends StatefulWidget {
  @override
  _AddOvertimeScreenState createState() => _AddOvertimeScreenState();
}

class _AddOvertimeScreenState extends State<AddOvertimeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper.instance;

  List<Employee> _employees = [];
  Employee? _selectedEmployee;
  
  Jalali? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  
  final _batchNumberCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  
  double _calculatedHours = 0.0;
  bool _isWeekend = false;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _selectedDate = Jalali.now();
    _calculatePreview();
  }

  Future<void> _loadEmployees() async {
    final employees = await _db.getEmployees();
    if (mounted) {
      setState(() {
        _employees = employees;
        if (_employees.isNotEmpty && _selectedEmployee == null) {
          _selectedEmployee = _employees.first;
        }
        _calculatePreview();
      });
    }
  }

  void _calculatePreview() {
    if (_startTime == null || _endTime == null || _selectedDate == null) return;
    
    final startStr = '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}';
    final endStr = '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}';
    
    final isWeekend = ShamsiDateHelper.isWeekendOrHoliday(_selectedDate!);
    
    setState(() {
      _isWeekend = isWeekend;
      _calculatedHours = OvertimeCalculator.calculate(
        startTime: startStr,
        endTime: endStr,
        isWeekendOrHoliday: isWeekend,
      );
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    // Simplified date picker using a dialog to input Y/M/D
    // For production, a Jalali DatePicker package is recommended.
    final yearCtrl = TextEditingController(text: _selectedDate?.year.toString());
    final monthCtrl = TextEditingController(text: _selectedDate?.month.toString());
    final dayCtrl = TextEditingController(text: _selectedDate?.day.toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('انتخاب تاریخ شمسی'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: yearCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'سال')),
            TextField(controller: monthCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'ماه')),
            TextField(controller: dayCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'روز')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('لغو')),
          ElevatedButton(
            onPressed: () {
              final y = int.tryParse(yearCtrl.text) ?? _selectedDate!.year;
              final m = int.tryParse(monthCtrl.text) ?? _selectedDate!.month;
              final d = int.tryParse(dayCtrl.text) ?? _selectedDate!.day;
              try {
                setState(() {
                  _selectedDate = Jalali(y, m, d);
                  _calculatePreview();
                });
              } catch (e) {
                 ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تاریخ نامعتبر')));
              }
              Navigator.pop(ctx);
            },
            child: Text('تایید'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? TimeOfDay(hour: 16, minute: 30) : TimeOfDay(hour: 18, minute: 30),
    );
    if (picked != null) {
      setState(() {
        if (isStart) _startTime = picked;
        else _endTime = picked;
        _calculatePreview();
      });
    }
  }

  Future<void> _saveRecord() async {
    if (_selectedEmployee == null || _selectedDate == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('لطفا همه فیلدها را پر کنید')));
      return;
    }

    final startStr = '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}';
    final endStr = '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}';
    
    final shamsiStr = ShamsiDateHelper.formatJalaliDate(_selectedDate!);
    final gregorianStr = ShamsiDateHelper.formatGregorian(_selectedDate!);
    final isWeekend = ShamsiDateHelper.isWeekendOrHoliday(_selectedDate!);
    final hours = OvertimeCalculator.calculate(startTime: startStr, endTime: endStr, isWeekendOrHoliday: isWeekend);

    final record = OvertimeRecord(
      employeeId: _selectedEmployee!.id!,
      employeeName: _selectedEmployee!.name,
      dateShamsi: shamsiStr,
      dateGregorian: gregorianStr,
      startTime: startStr,
      endTime: endStr,
      calculatedOvertimeHours: hours,
      isWeekendOrHoliday: isWeekend,
      notes: '${_batchNumberCtrl.text} ${_notesCtrl.text}'.trim(),
    );

    await _db.insertRecord(record);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('رکورد با موفقیت ذخیره شد')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ثبت اضافه‌کاری')),
      body: _employees.isEmpty 
        ? Center(child: Text('لطفا ابتدا کارکنان را ثبت کنید'))
        : Padding(
            padding: EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  DropdownButtonFormField<Employee>(
                    value: _selectedEmployee,
                    decoration: InputDecoration(labelText: 'انتخاب کارکن'),
                    items: _employees.map((Employee emp) {
                      return DropdownMenuItem<Employee>(
                        value: emp,
                        child: Text('${emp.name} (${emp.department})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedEmployee = val);
                    },
                  ),
                  SizedBox(height: 16),
                  
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.calendar_today),
                    title: Text('تاریخ: ${ShamsiDateHelper.formatJalaliDate(_selectedDate!)}'),
                    trailing: TextButton(onPressed: () => _selectDate(context), child: Text('تغییر')),
                  ),
                  Divider(),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.access_time),
                    title: Text('ساعت شروع و پایان'),
                    subtitle: Text('${_startTime?.format(context) ?? "--:--"} تا ${_endTime?.format(context) ?? "--:--"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(onPressed: () => _selectTime(context, true), child: Text('شروع')),
                        TextButton(onPressed: () => _selectTime(context, false), child: Text('پایان')),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  
                  Card(
                    color: _calculatedHours > 0 ? Colors.green[50] : Colors.grey[100],
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('ساعات محاسبه شده:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('${_calculatedHours.toStringAsFixed(2)} ساعت', style: TextStyle(fontSize: 18, color: Colors.green[800])),
                        ],
                      ),
                    ),
                  ),
                  if (_isWeekend)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('* پنجشنبه/جمعه یا تعطیل - کل ساعات محاسبه شده است', style: TextStyle(color: Colors.orange, fontSize: 12)),
                    ),

                  SizedBox(height: 16),
                  TextFormField(
                    controller: _batchNumberCtrl,
                    decoration: InputDecoration(labelText: 'شماره بچ / سفارش'),
                    keyboardType: TextInputType.text,
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: InputDecoration(labelText: 'توضیحات'),
                    maxLines: 3,
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveRecord,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('ذخیره رکورد', style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

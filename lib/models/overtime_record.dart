class OvertimeRecord {
  final int? id;
  final int employeeId;
  final String employeeName;
  final String dateShamsi;
  final String dateGregorian;
  final String startTime;
  final String endTime;
  final double calculatedOvertimeHours;
  final bool isWeekendOrHoliday;
  final String notes;

  const OvertimeRecord({
    this.id,
    required this.employeeId,
    required this.employeeName,
    required this.dateShamsi,
    required this.dateGregorian,
    required this.startTime,
    required this.endTime,
    required this.calculatedOvertimeHours,
    this.isWeekendOrHoliday = false,
    this.notes = '',
  });

  factory OvertimeRecord.fromMap(Map<String, dynamic> map) => OvertimeRecord(
        id: map['id'] as int?,
        employeeId: map['employee_id'] as int,
        employeeName: map['employee_name'] as String,
        dateShamsi: map['date_shamsi'] as String,
        dateGregorian: map['date_gregorian'] as String,
        startTime: map['start_time'] as String,
        endTime: map['end_time'] as String,
        calculatedOvertimeHours: (map['calculated_overtime_hours'] as num).toDouble(),
        isWeekendOrHoliday: (map['is_weekend_or_holiday'] as int) == 1,
        notes: map['notes'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'employee_id': employeeId,
        'employee_name': employeeName,
        'date_shamsi': dateShamsi,
        'date_gregorian': dateGregorian,
        'start_time': startTime,
        'end_time': endTime,
        'calculated_overtime_hours': calculatedOvertimeHours,
        'is_weekend_or_holiday': isWeekendOrHoliday ? 1 : 0,
        'notes': notes,
      };
}

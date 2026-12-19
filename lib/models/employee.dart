class Employee {
  final int? id;
  final String name;
  final String personnelCode;
  final String department;

  const Employee({
    this.id,
    required this.name,
    required this.personnelCode,
    required this.department,
  });

  factory Employee.fromMap(Map<String, dynamic> map) => Employee(
        id: map['id'] as int?,
        name: map['name'] as String,
        personnelCode: map['personnel_code'] as String,
        department: map['department'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'personnel_code': personnelCode,
        'department': department,
      };

  Employee copyWith({int? id, String? name, String? personnelCode, String? department}) =>
      Employee(
        id: id ?? this.id,
        name: name ?? this.name,
        personnelCode: personnelCode ?? this.personnelCode,
        department: department ?? this.department,
      );
}

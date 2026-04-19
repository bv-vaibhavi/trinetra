class Contact {
  final int? id;
  final String name;
  final String phone;
  final int priority; // 1, 2, 3

  Contact({this.id, required this.name, required this.phone, required this.priority});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'priority': priority,
      };

  factory Contact.fromMap(Map<String, dynamic> map) => Contact(
        id: map['id'],
        name: map['name'],
        phone: map['phone'],
        priority: map['priority'],
      );

  Contact copyWith({int? id, String? name, String? phone, int? priority}) => Contact(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        priority: priority ?? this.priority,
      );
}

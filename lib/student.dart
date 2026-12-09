class Student {
  const Student({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.city,
    required this.company,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phoneNumber;
  final String city;
  final String company;

  factory Student.fromJson(Map<String, dynamic> json) {
    final address = _requiredObject(json, 'address');
    final company = _requiredObject(json, 'company');
    return Student(
      id: _requiredInt(json, 'id'),
      name: _requiredString(json, 'name'),
      username: _requiredString(json, 'username'),
      email: _requiredString(json, 'email'),
      phoneNumber: _requiredString(json, 'phone'),
      city: _requiredString(address, 'city'),
      company: _requiredString(company, 'name'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'phone': phoneNumber,
    'address': {'city': city},
    'company': {'name': company},
  };

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    throw FormatException('Expected "$key" to be an integer.');
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value;
    throw FormatException('Expected "$key" to be a non-empty string.');
  }

  static Map<String, dynamic> _requiredObject(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value is Map<String, dynamic>) return value;
    throw FormatException('Expected "$key" to be an object.');
  }
}

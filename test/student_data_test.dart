import 'dart:convert';

import 'package:app1/student.dart';
import 'package:app1/student_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _studentJson = <String, dynamic>{
  'id': 42,
  'name': 'Hassan Example',
  'username': 'hassan',
  'email': 'hassan@example.edu',
  'phone': '+92 300 000 0001',
  'address': {'city': 'Karachi'},
  'company': {'name': 'Learning Labs'},
};

void main() {
  test('Student JSON serialization round-trips nested API fields', () {
    final student = Student.fromJson(_studentJson);
    final encoded = jsonEncode(student.toJson());
    final decoded = jsonDecode(encoded) as Map<String, dynamic>;
    final restored = Student.fromJson(decoded);

    expect(restored.id, student.id);
    expect(restored.name, student.name);
    expect(restored.username, student.username);
    expect(restored.email, student.email);
    expect(restored.phoneNumber, student.phoneNumber);
    expect(restored.city, student.city);
    expect(restored.company, student.company);
  });

  test('student service decodes a REST user list', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'jsonplaceholder.typicode.com');
      expect(request.url.path, '/users');
      return http.Response(jsonEncode([_studentJson]), 200);
    });

    final students = await StudentService(client: client).fetchStudents();

    expect(students, hasLength(1));
    expect(students.single.name, 'Hassan Example');
    expect(students.single.city, 'Karachi');
  });

  test('student service reports unsuccessful HTTP responses', () async {
    final client = MockClient(
      (_) async => http.Response('Service unavailable', 503),
    );

    await expectLater(
      StudentService(client: client).fetchStudents(),
      throwsA(
        isA<StudentApiException>().having(
          (error) => error.message,
          'message',
          'Could not load students (HTTP 503).',
        ),
      ),
    );
  });

  test('student service rejects a response that is not a user list', () async {
    final client = MockClient((_) async => http.Response('{}', 200));

    await expectLater(
      StudentService(client: client).fetchStudents(),
      throwsFormatException,
    );
  });
}

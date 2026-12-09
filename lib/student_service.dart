import 'dart:convert';

import 'package:http/http.dart' as http;

import 'student.dart';

class StudentService {
  const StudentService({this.client});

  static final _endpoint = Uri.https('jsonplaceholder.typicode.com', '/users');

  final http.Client? client;

  Future<List<Student>> fetchStudents() async {
    final client = this.client;
    final response = client == null
        ? await http.get(_endpoint)
        : await client.get(_endpoint);

    if (response.statusCode != 200) {
      throw StudentApiException(
        'Could not load students (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException(
        'Expected the student response to be a list.',
      );
    }

    return decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException(
              'Expected each student response item to be an object.',
            );
          }
          return Student.fromJson(item);
        })
        .toList(growable: false);
  }
}

class StudentApiException implements Exception {
  const StudentApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

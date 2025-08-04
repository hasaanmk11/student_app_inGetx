import 'package:app/model/student_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

class StudentController extends GetxController {
  static final RxList<StudentModel> students = <StudentModel>[].obs;
  static final RxList<StudentModel> filteredStudents = <StudentModel>[].obs;
  static final TextEditingController searchController = TextEditingController();

  static late Database _dataBase;

  static Future<void> initializeStudent() async {
    _dataBase = await openDatabase(
      "Students.db",
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute(
          'CREATE TABLE student (id INTEGER PRIMARY KEY, name TEXT, age TEXT, image TEXT)',
        );
      },
    );
    await getAllStudents();
  }

  static Future<void> getAllStudents() async {
    final value = await _dataBase.rawQuery("SELECT * FROM student");
    final allStudents = value.map((e) => StudentModel.fromMap(e)).toList();
    students.assignAll(allStudents);
    filteredStudents.assignAll(allStudents);
  }

  Future<void> addStudent({
    required String name,
    required String age,
    required String image,
  }) async {
    await _dataBase.rawInsert(
      'INSERT INTO student(name, age, image) VALUES(?, ?, ?)',
      [name, age, image],
    );
    await getAllStudents();
  }

  Future<void> deleteStudent(int id) async {
    await _dataBase.rawDelete('DELETE FROM student WHERE id = ?', [id]);
    await getAllStudents();
  }

  Future<void> editStudent(
    int id,
    String newName,
    String newAge,
    String image,
  ) async {
    await _dataBase.rawUpdate(
      'UPDATE student SET name = ?, age = ?, image = ? WHERE id = ?',
      [newName, newAge, image, id],
    );
    await getAllStudents();
  }

  void searchStudents(String query) {
    if (query.isEmpty) {
      filteredStudents.assignAll(students);
    } else {
      filteredStudents.assignAll(
        students.where(
          (student) => student.name.toLowerCase().contains(query.toLowerCase()),
        ),
      );
    }
  }
}

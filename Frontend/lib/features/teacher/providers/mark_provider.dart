import 'package:flutter/foundation.dart';

class StudentMark {
	const StudentMark({
		required this.className,
		required this.subject,
		required this.examName,
		required this.studentName,
		required this.rollNumber,
		required this.mark,
		required this.maxMarks,
	});

	final String className;
	final String subject;
	final String examName;
	final String studentName;
	final String rollNumber;
	final int mark;
	final int maxMarks;
}

class MarkProvider extends ChangeNotifier {
	final List<StudentMark> _marks = [];

	List<StudentMark> get marks => List.unmodifiable(_marks);

	StudentMark? markFor({
		required String className,
		required String subject,
		required String examName,
		required String rollNumber,
	}) {
		for (final mark in _marks) {
			if (mark.className == className &&
					mark.subject == subject &&
					mark.examName == examName &&
					mark.rollNumber == rollNumber) {
				return mark;
			}
		}
		return null;
	}

	void saveExamMarks({
		required String className,
		required String subject,
		required String examName,
		required List<StudentMark> marks,
	}) {
		_marks.removeWhere((mark) =>
				mark.className == className &&
				mark.subject == subject &&
				mark.examName == examName);
		_marks.addAll(marks);
		notifyListeners();
	}

	void upsertStudentMark(StudentMark updatedMark) {
		_marks.removeWhere((mark) =>
				mark.className == updatedMark.className &&
				mark.subject == updatedMark.subject &&
				mark.examName == updatedMark.examName &&
				mark.rollNumber == updatedMark.rollNumber);
		_marks.add(updatedMark);
		notifyListeners();
	}

	void removeStudentMark({
		required String className,
		required String subject,
		required String examName,
		required String rollNumber,
	}) {
		_marks.removeWhere((mark) =>
				mark.className == className &&
				mark.subject == subject &&
				mark.examName == examName &&
				mark.rollNumber == rollNumber);
		notifyListeners();
	}

	List<StudentMark> marksForStudent(String studentName) {
		final normalizedName = studentName.trim().toLowerCase();
		if (normalizedName.isEmpty) return [];

		return _marks
				.where((mark) => mark.studentName.trim().toLowerCase() == normalizedName)
				.toList();
	}
}
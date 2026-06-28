class Course {
  const Course({
    required this.id,
    required this.code,
    required this.name,
    required this.instructor,
    required this.credits,
    required this.attendancePercentage,
    required this.currentGrade,
  });

  final String id;
  final String code;
  final String name;
  final String instructor;
  final int credits;
  final double attendancePercentage;
  final String currentGrade;

  factory Course.fromJson(Map<String, dynamic> json) {
    final attendanceSummary = json['attendance_summary'];
    double attendancePct = 0;
    if (attendanceSummary is Map) {
      attendancePct =
          (attendanceSummary['percentage'] as num?)?.toDouble() ?? 0;
    } else {
      attendancePct =
          (json['attendance_percentage'] as num?)?.toDouble() ?? 0;
    }

    return Course(
      id: (json['course_assignment_id'] ?? json['id'])?.toString() ?? '',
      code: json['course_code']?.toString() ?? json['code']?.toString() ?? '',
      name: json['course_title']?.toString() ??
          json['name']?.toString() ??
          json['title']?.toString() ??
          '',
      instructor: json['instructor']?.toString() ??
          json['instructor_name']?.toString() ??
          '',
      credits: (json['credit_hours'] as num?)?.toInt() ??
          (json['credits'] as num?)?.toInt() ??
          0,
      attendancePercentage: attendancePct,
      currentGrade: json['current_grade']?.toString() ?? '—',
    );
  }
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.date,
    required this.status,
    required this.remarks,
  });

  final DateTime date;
  final String status;
  final String remarks;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      status: json['status']?.toString() ?? 'unknown',
      remarks: json['remarks']?.toString() ?? '',
    );
  }

  bool get isPresent => status.toLowerCase() == 'present';
  bool get isAbsent => status.toLowerCase() == 'absent';
  bool get isLate => status.toLowerCase() == 'late';
}

class GradeRecord {
  const GradeRecord({
    required this.title,
    required this.type,
    required this.score,
    required this.maxScore,
    required this.date,
  });

  final String title;
  final String type;
  final double score;
  final double maxScore;
  final DateTime date;

  factory GradeRecord.fromJson(Map<String, dynamic> json) {
    return GradeRecord(
      title: json['title']?.toString() ?? json['assessment_title']?.toString() ?? '',
      type: json['type']?.toString() ?? json['assessment_type']?.toString() ?? '',
      score: (json['score'] as num?)?.toDouble() ??
          (json['obtained_marks'] as num?)?.toDouble() ??
          0,
      maxScore: (json['max_score'] as num?)?.toDouble() ??
          (json['max_marks'] as num?)?.toDouble() ??
          100,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  double get percentage => maxScore > 0 ? (score / maxScore) * 100 : 0;
}

class CourseDetail {
  const CourseDetail({
    required this.course,
    required this.attendance,
    required this.grades,
  });

  final Course course;
  final List<AttendanceRecord> attendance;
  final List<GradeRecord> grades;
}

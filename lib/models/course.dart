enum DocType { pdf, word }

class CourseDocument {
  const CourseDocument({required this.name, required this.type, this.localPath});

  final String name;
  final DocType type;
  final String? localPath;
}

class Course {
  Course({
    required this.id,
    required this.name,
    required this.sks,
    required this.lecturer,
    required this.classRoom,
    required this.schedule,
    required this.summary,
    List<CourseDocument>? documents,
  }) : documents = documents ?? <CourseDocument>[];

  final String id;
  final String name;
  final int sks;
  final String lecturer;
  final String classRoom;
  final String schedule;
  final String summary;
  final List<CourseDocument> documents;

  Course copyWith({String? name, int? sks, String? lecturer, String? classRoom, String? schedule, String? summary, List<CourseDocument>? documents}) {
    return Course(
      id: id,
      name: name ?? this.name,
      sks: sks ?? this.sks,
      lecturer: lecturer ?? this.lecturer,
      classRoom: classRoom ?? this.classRoom,
      schedule: schedule ?? this.schedule,
      summary: summary ?? this.summary,
      documents: documents ?? this.documents,
    );
  }
}



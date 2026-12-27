class RecordModel {
  final int fieldId;
  final String fieldName;
  final String fieldType;
  final bool isRequired;
  final bool isEnforced;
  final int sequence;
  final List<StudentRecord> data;

  RecordModel({
    required this.fieldId,
    required this.fieldName,
    required this.fieldType,
    required this.isRequired,
    required this.isEnforced,
    required this.sequence,
    required this.data,
  });
}

class StudentRecord {
  final int stdId;
  final String photo;
  final String fieldValue;
  final String fieldName;

  StudentRecord({
    required this.stdId,
    required this.photo,
    required this.fieldValue,
    required this.fieldName,
  });
}

/// Argument passed to the Add/Edit ID card screen when editing an existing card.
class EditableStudentModel {
  final int stdId;
  final String photo;

  /// The student's stored values keyed by field name.
  final Map<String, String> data;

  EditableStudentModel({
    required this.stdId,
    required this.photo,
    required this.data,
  });
}

class SubmissionItem {
  final String id;
  final String eventId;
  final String title;
  final String fileName;
  final String status;
  final DateTime submittedAt;

  SubmissionItem({
    required this.id,
    required this.eventId,
    required this.title,
    required this.fileName,
    required this.status,
    required this.submittedAt,
  });
}
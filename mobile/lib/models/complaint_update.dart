class ComplaintUpdate {
  final int id;
  final String? oldStatus, remarks;
  final String newStatus, updatedBy;
  final DateTime createdAt;

  const ComplaintUpdate({
    required this.id,
    required this.newStatus,
    required this.updatedBy,
    required this.createdAt,
    this.oldStatus,
    this.remarks,
  });

  factory ComplaintUpdate.fromJson(Map<String, dynamic> j) => ComplaintUpdate(
    id: j['id'],
    oldStatus: j['old_status'],
    newStatus: j['new_status'],
    remarks: j['remarks'],
    updatedBy: j['updated_by'],
    createdAt: DateTime.parse(j['created_at']).toLocal(),
  );
}

import 'package:image_picker/image_picker.dart';

enum IssueUrgencyChoice { low, mid, high }

typedef RepairIssueDraft = ({
  String? propertyId,
  String? unitId,
  String? category,
  IssueUrgencyChoice? urgency,
  String description,
  List<XFile> photos,
});

class RepairIssue {
  RepairIssue({
    required this.propertyId,
    required this.unitId,
    required this.category,
    required this.urgency,
    required this.description,
    required List<XFile> photos,
    required this.postedAt,
  }) : photos = List.unmodifiable(photos);

  final String propertyId;
  final String unitId;
  final String category;
  final IssueUrgencyChoice urgency;
  final String description;
  final List<XFile> photos;
  final DateTime postedAt;
}

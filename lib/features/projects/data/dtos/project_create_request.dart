/// Body for `POST /project` per postman collection.
/// NOTE: backend uses `Budget` (capital B) and `deposite` (typo), so we mirror.
class MilestoneCreateInput {
  MilestoneCreateInput({
    required this.title,
    required this.description,
    required this.amount,
    required this.deadline,
  });

  final String title;
  final String description;
  final num amount;
  final String deadline;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'amount': amount,
        'deadline': deadline,
      };
}

class ProjectCreateRequest {
  ProjectCreateRequest({
    required this.title,
    required this.description,
    required this.budget,
    required this.deposite,
    required this.deadline,
    required this.projectType,
    required this.milestones,
  });

  final String title;
  final String description;
  final num budget;
  final num deposite;
  final String deadline;
  final String projectType; // fixed | hourly
  final List<MilestoneCreateInput> milestones;

  num get totalMilestones =>
      milestones.fold<num>(0, (s, m) => s + m.amount);

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'Budget': budget,
        'deposite': deposite,
        'deadline': deadline,
        'projectType': projectType,
        'milestones': milestones.map((e) => e.toJson()).toList(),
      };
}

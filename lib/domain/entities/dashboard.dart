class Dashboard {
  final String id;
  final String name;
  final String? description;
  final Map<String, dynamic> data;
  final DateTime? lastSync;
  final bool isStale;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Dashboard({
    required this.id,
    required this.name,
    this.description,
    required this.data,
    this.lastSync,
    required this.isStale,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  String toString() => 'Dashboard(id: $id, name: $name)';
}
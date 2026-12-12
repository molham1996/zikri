class Dhikr {
  Dhikr({
    required this.id,
    required this.name,
    this.count = 0,
    this.target = 0,
  });

  final String id;
  String name;
  int count;
  int target;

  // تحويل الذكر إلى صيغة قابلة للحفظ محلياً.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'count': count,
        'target': target,
      };

  // استعادة الذكر من البيانات المحفوظة.
  factory Dhikr.fromJson(Map<String, dynamic> json) => Dhikr(
        id: json['id'] as String,
        name: json['name'] as String,
        count: (json['count'] as num?)?.toInt() ?? 0,
        target: (json['target'] as num?)?.toInt() ?? 0,
      );
}

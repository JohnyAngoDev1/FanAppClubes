class Sponsor {
  final String id;
  final Map<String, dynamic>? empresa;
  final String logo;
  final String title;
  final String subTitle;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Sponsor({
    required this.id,
    this.empresa,
    required this.logo,
    required this.title,
    required this.subTitle,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Sponsor.fromJson(Map<String, dynamic> json) {
    final empresa =
        json['empresa'] != null && json['empresa'] is! String
            ? Map<String, dynamic>.from(json['empresa'])
            : null;
    return Sponsor(
      id: json['_id'],
      empresa: empresa,
      logo: json['logo'],
      title: json['title'],
      subTitle: json['sub_title'],
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

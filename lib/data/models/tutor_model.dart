class TutorModel {
  final String id;
  final String userId;
  final String name;
  final String subject;
  final String timezone;
  final double? rating;

  TutorModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.subject,
    required this.timezone,
    this.rating,
  });

  factory TutorModel.fromMap(String id, Map<String, dynamic> map) {
    return TutorModel(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      subject: map['subject'] ?? '',
      timezone: map['timezone'] ?? 'UTC',
      rating: (map['rating'] is int)
          ? (map['rating'] as int).toDouble()
          : map['rating'] as double?,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'subject': subject,
        'timezone': timezone,
        if (rating != null) 'rating': rating,
      };
}

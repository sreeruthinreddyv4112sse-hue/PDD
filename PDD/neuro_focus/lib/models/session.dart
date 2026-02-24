class StudySession {
  final int? id;
  final DateTime startTime;
  final int duration; // In minutes
  final double avgFatigue;
  final int blinkCount;
  final double productivityScore;

  StudySession({
    this.id,
    required this.startTime,
    required this.duration,
    required this.avgFatigue,
    required this.blinkCount,
    required this.productivityScore,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'duration': duration,
      'avgFatigue': avgFatigue,
      'blinkCount': blinkCount,
      'productivityScore': productivityScore,
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      duration: map['duration'],
      avgFatigue: map['avgFatigue'],
      blinkCount: map['blinkCount'],
      productivityScore: map['productivityScore'],
    );
  }
}

class Letter {
  final String? id;
  final String? subject;
  final String? body;
  final String? date;
  final String? status; // 'signed', 'pending', 'not_signed'

  Letter({
    this.id,
    this.subject,
    this.body,
    this.date,
    this.status,
  });

  factory Letter.fromJson(Map<String, dynamic> json) {
    return Letter(
      id: json['id']?.toString(),
      subject: json['subject'],
      body: json['body'],
      date: json['date'] ?? json['created_at'],
      status: json['status'],
    );
  }
}

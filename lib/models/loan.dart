// models/loan.dart
class Loan {
  final String id;
  final String bookId;
  final String userId;
  final DateTime borrowedAt;
  final DateTime? returnedAt;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.borrowedAt,
    this.returnedAt,
  });

  factory Loan.fromMap(String id, Map<String, dynamic> data) {
    return Loan(
      id: id,
      bookId: data['bookId'],
      userId: data['userId'],
      borrowedAt: (data['borrowedAt'] as Timestamp).toDate(),
      returnedAt: data['returnedAt'] != null
          ? (data['returnedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'userId': userId,
      'borrowedAt': borrowedAt,
      'returnedAt': returnedAt,
    };
  }
}

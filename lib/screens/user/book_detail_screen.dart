// screens/user/book_detail_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';

class BookDetailScreen extends StatelessWidget {
  final String bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết sách')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('books').doc(bookId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }
          final book = Book.fromMap(snapshot.data!.id, snapshot.data!.data()!);
          final loanProvider = context.read<LoanProvider>();
          final auth = context.read<AuthProvider>();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Tác giả: ${book.author}'),
                const SizedBox(height: 8),
                Text(book.description),
                const SizedBox(height: 16),
                Text('Trạng thái: ${book.available ? 'Còn' : 'Đã mượn'}'),
                const Spacer(),
                ElevatedButton(
                  onPressed: book.available && auth.currentUser != null
                      ? () => loanProvider.borrowBook(
                            bookId: book.id,
                            userId: auth.currentUser!.id,
                          )
                      : null,
                  child: const Text('Mượn sách'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// providers/book_provider.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';

class BookProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;
  String _searchQuery = '';

  Stream<List<Book>> get booksStream {
    return _db.collection('books').snapshots().map((snapshot) {
      var list = snapshot.docs
          .map((doc) => Book.fromMap(doc.id, doc.data()))
          .toList();
      if (_searchQuery.isNotEmpty) {
        list = list
            .where((b) => b.title.toLowerCase().contains(_searchQuery) ||
                b.author.toLowerCase().contains(_searchQuery))
            .toList();
      }
      return list;
    });
  }

  void updateSearchQuery(String q) {
    _searchQuery = q.toLowerCase();
    notifyListeners();
  }
}

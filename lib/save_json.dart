import 'package:cloud_firestore/cloud_firestore.dart';
import 'book_model.dart';

class SaveJson {
  final CollectionReference<Map<String, dynamic>> _booksCollection =
      FirebaseFirestore.instance.collection('books');

  Future<void> saveBooks(List<Book> books) async {
    final WriteBatch batch = FirebaseFirestore.instance.batch();

    for (final book in books) {
      final docRef = _booksCollection.doc(book.id);
      batch.set(docRef, book.toJson());
    }

    await batch.commit();
  }

  Future<List<Book>> loadBooks() async {
    final querySnapshot =
        await _booksCollection.orderBy('dateRead', descending: true).get();

    return querySnapshot.docs
        .map((doc) {
          final data = doc.data();
          data['id'] ??= doc.id;
          return Book.fromJson(data);
        })
        .toList();
  }

  Future<void> addBook(Book book) async {
    await _booksCollection.doc(book.id).set(book.toJson());
  }

  Future<void> removeBook(String id) async {
    await _booksCollection.doc(id).delete();
  }

  Future<void> updateBook(Book updatedBook) async {
    await _booksCollection.doc(updatedBook.id).set(updatedBook.toJson());
  }
}

import 'package:flutter/material.dart';
import 'save_json.dart';
import 'book_model.dart';
import 'add_edit_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Book> _books = [];
  final SaveJson saveJson = SaveJson();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  Future<void> loadBooks() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final List<Book> loadedBooks = await saveJson.loadBooks();
      if (!mounted) return;

      setState(() {
        _books = loadedBooks;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Chyba při načítání knih: $e')),
      );
    }
  }

  Future<void> removeBook(String id) async {
    await saveJson.removeBook(id);
    await loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        backgroundColor: Color.fromARGB(255, 140, 228, 89),
        foregroundColor: Color.fromARGB(255, 255, 255, 255),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _books.isEmpty
            ? _buildEmptyState()
            : _buildBookList(),
            floatingActionButton: FloatingActionButton(
              onPressed: () async{
                final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditBookScreen()),
                );
                if (result == true) {
                  await loadBooks();
                }
              },
              tooltip: 'Přidat knihu',
              child: const Icon(Icons.add),
            ), 
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('Žádné knihy nenalezeny', style: TextStyle(fontSize: 18, color: Colors.grey)),
          SizedBox(height: 8),
          Text('Klikněte na + pro přidání knihy', style: TextStyle(fontSize: 16, color: Colors.grey)),      
        ],
      ),
    );
  }

  Widget _buildBookList() {
    return ListView.builder(
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(book.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Autor: ${book.author}'),
                Text('Datum přečtení: ${_formatDate(book.dateRead)}'),
                Text('Poznámky: ${book.notes}'),
                Row(
                  children: [
                    Text('Hodnocení: '),
                    Icon(Icons.star, color: _getRatingColor(book.rating)),
                    Text('${book.rating}/5'),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditBookScreen(book: book)));
                    if (result == true) {
                      await loadBooks();
                    }
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(book),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    return date != null ? '${date.day}/${date.month}/${date.year}' : 'N/A';
    }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 0:
        return const Color.fromARGB(255, 82, 2, 2);
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }  

  void _showDeleteDialog(Book book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Smazat knihu'),
        content: Text('Jste si jisti, že chcete smazat knihu "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              removeBook(book.id);
              Navigator.of(context).pop();
            },
            child: const Text('Smazat'),
          ),
        ],
      ),
    );
  }
}
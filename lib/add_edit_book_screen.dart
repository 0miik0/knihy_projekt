import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'book_model.dart';
import 'save_json.dart';

class AddEditBookScreen extends StatefulWidget {
  final Book? book; // Pokud je null, přidáváme novou knihu

  const AddEditBookScreen({super.key, this.book});

  @override
  _AddEditBookScreenState createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  int _selectedRating = 3;
  bool _isSaving = false;
  late final String _bookId;
  
  final SaveJson _saveJson = SaveJson();
  final _uuid = Uuid();

  @override
  void initState() {
    super.initState();
    _bookId = widget.book?.id ?? _uuid.v4();
    // Pokud editujeme existující knihu, naplníme formulář
    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _notesController.text = widget.book!.notes;
      _selectedDate = widget.book!.dateRead;
      _selectedRating = widget.book!.rating;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Přidat knihu' : 'Upravit knihu'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Název knihy
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Název knihy',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Zadej název knihy';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Autor
              TextFormField(
                controller: _authorController,
                decoration: InputDecoration(
                  labelText: 'Autor',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Zadej autora';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Datum přečtení
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Datum přečtení',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('d. M. yyyy').format(_selectedDate)),
                      Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              
              // Hodnocení (slider)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hodnocení: $_selectedRating/5'),
                  Slider(
                    value: _selectedRating.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    activeColor: _getRatingColor(_selectedRating),
                    onChanged: (value) {
                      setState(() {
                        _selectedRating = value.round();
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 16),
              
              // Poznámky
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Poznámky',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
              SizedBox(height: 24),
              
              // Uložit tlačítko
              ElevatedButton(
                onPressed: _isSaving ? null : _saveBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.book == null ? 'PŘIDAT KNIHU' : 'ULOŽIT ZMĚNY',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Výběr data [citation:9]
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Uložení knihy
  Future<void> _saveBook() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final book = Book(
        id: _bookId, // stabilní ID pro celou session formuláře
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        rating: _selectedRating,
        dateRead: _selectedDate,
        notes: _notesController.text.trim(),
      );

      if (widget.book == null) {
        // Přidání nové knihy
        await _saveJson.addBook(book);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kniha byla přidána')),
        );
      } else {
        // Aktualizace existující knihy
        await _saveJson.updateBook(book);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kniha byla aktualizována')),
        );
      }

      if (!mounted) return;
      // Vrátíme se na hlavní obrazovku a signalizujeme úspěch
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Uložení selhalo: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 0:
        return const Color.fromARGB(255, 110, 32, 32);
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

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
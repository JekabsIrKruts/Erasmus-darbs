import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:memory_cards/data/sample_entries.dart';
import '../models/entry.dart';
import 'package:memory_cards/widgets/entry_card.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CreateEntryScreen extends StatefulWidget {
  const CreateEntryScreen({super.key});

  @override
  State<CreateEntryScreen> createState() => _CreateEntryScreenState();
}

class _CreateEntryScreenState extends State<CreateEntryScreen> {
  String? _imagePath;

  final Set<String> _selectedTags = {};

  int _charCount = 0;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _bodyController.addListener(() {
      setState(() {
        _charCount = _bodyController.text.length;
      });
    });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // Compress slightly to save storage
    );
    if (picked != null) {
      setState(() => _imagePath = picked.path);
    }
  }

  Future<bool?> _showBackDialog() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Center(child: Text('🚨🚨Are you sure?🚨🚨')),
          content: const Text('Are you sure you want to leave this page?'),
          backgroundColor: Colors.green,
          actions: <Widget>[
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  child: const Text(
                    'Nevermind',
                    style: TextStyle(color: Colors.black),
                  ),
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  child: const Text(
                    'Leave',
                    style: TextStyle(color: Colors.black),
                  ),
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();

    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate, // The date shown when the picker opens
      firstDate: DateTime(2020), // Earliest selectable date
      lastDate: DateTime.now(), // Latest selectable date (today)
    );
    // picked is null if the user dismissed the dialog without selecting
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title.'),
          backgroundColor: Color.fromARGB(175, 225, 9, 9),
        ),
      );
      return;
    }

    final newEntry = Entry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      text: _bodyController.text,
      date: _selectedDate,
      tags: _selectedTags.toList(),
      imagePath: _imagePath,
    );

    Navigator.pop(context, newEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 169, 232, 171),
      appBar: AppBar(
        title: const Text(
          'New Memory 😻',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 87, 144, 88),
          ),
        ),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
        backgroundColor: const Color.fromARGB(255, 143, 216, 146),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PopScope<Object?>(
                canPop: false,
                onPopInvokedWithResult: (bool didPop, Object? result) async {
                  if (didPop) {
                    return;
                  }
                  final bool shouldPop = await _showBackDialog() ?? false;
                  if (context.mounted && shouldPop) {
                    Navigator.pop(context);
                  }
                },
                child: TextButton(
                  onPressed: () async {
                    final bool shouldPop = await _showBackDialog() ?? false;
                    if (context.mounted && shouldPop) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Go back'),
                ),
              ),

              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter the memories title.',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _bodyController,
                decoration: InputDecoration(
                  labelText: 'What happened? 🤔',
                  hintText: 'Enter the memories body text.',
                  border: OutlineInputBorder(),
                  suffixText: '$_charCount',
                ),
                maxLines: 5,
              ),
              SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: Icon(Icons.calendar_today),
                label: Text(
                  'Date: ${DateFormat.yMMMMEEEEd().format(_selectedDate)}',
                ),
              ),

              SizedBox(height: 16),

              Text('TAGS', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: availableTags.map((tag) {
                  return FilterChip(
                    color: WidgetStatePropertyAll(
                      Color.fromARGB(255, 142, 205, 145),
                    ),
                    labelStyle: TextStyle(fontSize: 20),
                    label: Text('#${tag}'),
                    selected: _selectedTags.contains(tag),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              SizedBox(height: 16),
              if (_imagePath == null)
                OutlinedButton(onPressed: _pickPhoto, child: Text('Add Photo')),
              SizedBox(height: 4),
              if (_imagePath != null)
                ClipRRect(
                  child: Image.file(
                    File(_imagePath!),
                    height: 600,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              SizedBox(height: 4),
              if (_imagePath != null)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _imagePath = null;
                    });
                  },
                  child: Text('Remove Photo'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

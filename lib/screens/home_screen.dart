import 'package:flutter/material.dart';
import 'package:memory_cards/screens/create_entry_screen.dart';
import 'package:memory_cards/screens/settings_screen.dart';
import '../models/entry.dart';
import '../widgets/entry_card.dart';
import 'package:memory_cards/utils/storage.dart';
import 'package:intl/intl.dart';

// {}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  List<Entry> _entries = [];

  List<Entry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    final query = _searchQuery.toLowerCase();
    return _entries.where((entry) {
      return entry.title.toLowerCase().contains(query) ||
          entry.text.toLowerCase().contains(query) ||
          DateFormat(
            'EEEE, d MMMM yyyy',
          ).format(entry.date).toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildFeed() {
    if (_searchQuery.isEmpty && _entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bakery_dining_rounded,
              size: 64,
              color: Color.fromARGB(255, 80, 182, 133),
            ),
            SizedBox(height: 16),
            Text(
              'Make some memories then add them here :P',
              style: TextStyle(
                fontSize: 18,
                color: Color.fromARGB(255, 80, 182, 133),
              ),
            ),
          ],
        ),
      );
    }
    if (_searchQuery.isNotEmpty && _filteredEntries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Color.fromARGB(255, 80, 182, 133),
            ),
            SizedBox(height: 16),
            Text(
              'No results for your search D:',
              style: TextStyle(
                fontSize: 18,
                color: Color.fromARGB(255, 80, 182, 133),
              ),
            ),
          ],
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: _filteredEntries.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: ValueKey(_filteredEntries[index].id),
            direction: DismissDirection.startToEnd,
            background: Container(
              color: const Color.fromARGB(255, 150, 48, 40),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 16),
              child: const Icon(
                Icons.delete,
                size: 45,
                color: Color.fromARGB(255, 255, 150, 150),
              ),
            ),
            confirmDismiss: (direction) async {
              return await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: Colors.green,
                      title: const Center(
                        child: Text(
                          '🚨🚨Delete memory?🚨🚨',
                          style: TextStyle(fontSize: 23),
                        ),
                      ),
                      content: const Text('It will be forgotten FOREVER.'),
                      actions: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text(
                                'Nevermind',
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'DELETE',
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ) ??
                  false;
            },
            onDismissed: (direction) {
              setState(() => _filteredEntries.removeAt(index));
              saveEntries(_filteredEntries);
            },
            child: EntryCard(
              entry: _filteredEntries[index],
              searchQuery: _searchQuery,
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCreateScreen() async {
    final newEntry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEntryScreen()),
    );

    if (newEntry != null) {
      setState(() => _entries.insert(0, newEntry));
      saveEntries(_entries);
    }
  }

  Future<void> _openSettingsScreen() async {
    await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _clearEntries() async {
    setState(_entries.clear);
    await saveEntries(_entries);
  }

  Future<void> _confirmClearEntries() async {
    final shouldClear = await _showClearDialog();
    if (shouldClear == true && mounted) {
      await _clearEntries();
    }
  }

  Future<bool?> _showClearDialog() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.green,
          title: const Center(child: Text('🚨🚨Are you sure?🚨🚨')),
          content: const Center(
            heightFactor: 1,
            child: Text(
              'Are you sure you want to delete ALL MEMORIES?',
              style: TextStyle(fontSize: 26),
            ),
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  child: const Text(
                    'Nevermind',
                    style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                  ),
                  onPressed: () => Navigator.pop(dialogContext, false),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text(
                    'DELETE',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    setState(() => _entries = saved);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 169, 232, 171),
      appBar: AppBar(
        title: const Text(
          'Jekaba app 😎',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 87, 144, 88),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _confirmClearEntries,
            child: const Text('Clear All'),
          ),
          TextButton(onPressed: _openSettingsScreen, child: const Text('⚙️')),
        ],
        backgroundColor: const Color.fromARGB(255, 143, 216, 146),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search memories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          _buildFeed(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateScreen,
        tooltip: 'Add memory',
        child: const Icon(Icons.add),
      ),
    );
  }
}

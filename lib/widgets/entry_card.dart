import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../screens/memory_screen.dart';
import 'dart:io';

// A single card shown in the feed for one Entry.
// Stage 1: style this card — change fonts, colors, spacing.
// Stage 4: add tag chips below the text.
// Stage 5 Track A: add a photo thumbnail at the top.
class EntryCard extends StatelessWidget {
  final Entry entry;

  const EntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MemoryScreen(entry: entry)),
      ),
      child: Card(
        elevation: 16,
        color: const Color.fromARGB(255, 212, 243, 215),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.imagePath != null)
                ClipRRect(
                  child: Image.file(
                    File(entry.imagePath!),
                    height: 600,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 160,
                    child: Text(
                      entry.title,
                      maxLines: 2,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 73, 112, 68),
                        fontSize: 24,
                        letterSpacing: 1.3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Icon(
                      Icons.auto_awesome_outlined,
                      color: const Color.fromARGB(255, 40, 81, 35),
                      size: 40,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMMM yyyy').format(entry.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color.fromARGB(255, 149, 198, 167),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Text(
                entry.text,
                style: TextStyle(
                  fontSize: 18,
                  color: Color.fromARGB(255, 87, 144, 88),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.tags
                      .map(
                        (tag) => Chip(
                          color: WidgetStatePropertyAll(
                            Color.fromARGB(255, 142, 205, 145),
                          ),
                          labelStyle: TextStyle(fontSize: 14),
                          label: Text(
                            '#${tag}',
                            style: TextStyle(
                              color: const Color.fromARGB(255, 73, 112, 68),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

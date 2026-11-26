import 'package:flutter/material.dart';
import '../models/entry.dart';
import 'package:intl/intl.dart';
import '../screens/memory_screen.dart';
import 'dart:io';

class MemoryScreen extends StatelessWidget {
  final Entry entry;
  const MemoryScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 166, 209, 170),
      appBar: AppBar(
        title: Text(
          entry.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 87, 144, 88),
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 165, 201, 168),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.all(Radius.circular(30)),
                child: Container(
                  color: const Color.fromARGB(255, 121, 208, 126),
                  padding: EdgeInsets.all(16),
                  child: Text(
                    entry.text,
                    style: TextStyle(
                      fontSize: 20,
                      color: Color.fromARGB(255, 87, 144, 88),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.all(Radius.circular(30)),
                    child: Container(
                      color: const Color.fromARGB(255, 121, 208, 126),
                      padding: EdgeInsets.all(16),
                      child: Text(
                        DateFormat('EEEE, d. MMMM yyyy.').format(entry.date),
                        style: TextStyle(
                          fontSize: 22,
                          color: const Color.fromARGB(255, 73, 112, 68),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            if (entry.imagePath != null)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16),
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.all(Radius.circular(24)),
                  child: Image.file(
                    File(entry.imagePath!),
                    height: 600,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 64),
              child: Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.start,

                children: entry.tags
                    .map(
                      (tag) => Chip(
                        color: WidgetStatePropertyAll(
                          Color.fromARGB(255, 142, 205, 145),
                        ),
                        labelStyle: TextStyle(fontSize: 20),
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
            ),
          ],
        ),
      ),
    );
  }
}

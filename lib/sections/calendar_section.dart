import 'dart:convert';

import 'package:appmgr_dashboard/sections/template.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;

class CalendarSection extends StatefulWidget {
  final void Function(String) onShowSnackBar;

  const CalendarSection({required this.onShowSnackBar, Key? key})
    : super(key: key);

  @override
  _CalendarSectionState createState() => _CalendarSectionState();
}

class _CalendarSectionState extends State<CalendarSection> {
  final TextEditingController _semesterController = TextEditingController();
  String? _filePath;
  String? _jsonData;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Helper function to parse dates
  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == 'null') return null;

    // Trim any whitespace or quotes
    dateStr = dateStr.trim().replaceAll('"', '');

    // First, try parsing as ISO 8601 (e.g., 2025-09-01T00:00:00.000Z)
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      print('Failed to parse as ISO 8601: $dateStr');
    }

    // Fallback to other formats if needed
    final formats = [
      'd-MMM-yyyy', // 1-Sep-2025
      'yyyy/MM/dd', // 2025/09/01
      'yyyy-MM-dd', // 2025-09-01
      'MM/dd/yyyy', // 09/01/2025
      'dd-MM-yyyy', // 01-09-2025
    ];

    for (var format in formats) {
      try {
        final dateFormat = DateFormat(format);
        return dateFormat.parseStrict(dateStr);
      } catch (e) {
        continue;
      }
    }

    // If all formats fail, check if it's an Excel serial number
    try {
      final serial = double.tryParse(dateStr);
      if (serial != null) {
        final daysSince1900 = serial - 2; // Adjust for Excel's leap year bug
        return DateTime(1900, 1, 1).add(Duration(days: daysSince1900.toInt()));
      }
    } catch (e) {
      // Not a serial number
    }

    print('Failed to parse date: $dateStr');
    return null;
  }

  Future<void> _pickAndConvertExcel() async {
    final input = html.InputElement()..type = 'file';
    input.accept = '.xlsx,.xls';
    input.click();

    input.onChange.listen((event) {
      final files = input.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];
        final reader = html.FileReader();
        reader.onLoadEnd.listen((loadEndEvent) {
          setState(() {
            _filePath = file.name;
          });

          var bytes = reader.result as Uint8List;
          try {
            var excel = Excel.decodeBytes(bytes);
            var table = excel.tables[excel.sheets.keys.first]!;

            List<Map<String, dynamic>> officialEvents = [];
            List<Map<String, dynamic>> holidays = [];
            List<Map<String, dynamic>> examPeriods = [];

            for (var row in table.rows.skip(1)) {
              if (row.isNotEmpty && row[0]?.value != null) {
                String name = row[0]?.value.toString() ?? '';
                String dateStr = row[1]?.value.toString() ?? '';
                String? endDateStr =
                    row[2]?.value?.toString(); // Explicitly handle null
                String type = row[3]?.value.toString() ?? '';

                // Log the raw data for debugging
                print(
                  'Row Data: name=$name, dateStr=$dateStr, endDateStr=$endDateStr, type=$type',
                );

                try {
                  DateTime? date = _parseDate(dateStr);
                  if (date == null) {
                    widget.onShowSnackBar(
                      'Invalid date format in row: $name, Date: $dateStr',
                    );
                    continue;
                  }

                  Map<String, dynamic> event = {
                    'name': name,
                    'date': date.toIso8601String(),
                  };

                  // Only parse endDate if it's not null or empty
                  if (endDateStr != null && endDateStr.isNotEmpty) {
                    DateTime? endDate = _parseDate(endDateStr);
                    if (endDate == null) {
                      widget.onShowSnackBar(
                        'Invalid endDate format in row: $name, endDate: $endDateStr',
                      );
                      continue;
                    }
                    event['endDate'] = endDate.toIso8601String();
                  } else if (type.toLowerCase() == 'holiday' ||
                      type.toLowerCase() == 'exam') {
                    // Apply default endDate logic if not provided
                    event['endDate'] =
                        type.toLowerCase() == 'holiday'
                            ? date.add(Duration(days: 1)).toIso8601String()
                            : date.add(Duration(days: 5)).toIso8601String();
                  }

                  if (type.toLowerCase() == 'event') {
                    event['startTime'] = row[4]?.value.toString() ?? '09:00';
                    event['endTime'] = row[5]?.value.toString() ?? '17:00';
                    event['location'] = row[6]?.value.toString() ?? '';
                    officialEvents.add(event);
                  } else if (type.toLowerCase() == 'holiday') {
                    holidays.add(event);
                  } else if (type.toLowerCase() == 'exam') {
                    examPeriods.add(event);
                  }
                } catch (e) {
                  widget.onShowSnackBar('Error parsing row: $name - $e');
                  continue;
                }
              }
            }

            String jsonData = jsonEncode({
              'semester': _semesterController.text,
              'officialEvents': officialEvents,
              'holidays': holidays,
              'examPeriods': examPeriods,
            });

            setState(() {
              _jsonData = jsonData;
            });
          } catch (e) {
            widget.onShowSnackBar('Error decoding Excel: $e');
          }
        });
        reader.readAsArrayBuffer(file);
      } else {
        widget.onShowSnackBar('No file selected.');
      }
    });
  }

  Future<void> _uploadCalendar(String mode) async {
    if (_semesterController.text.isEmpty || _jsonData == null) {
      widget.onShowSnackBar('Please enter a semester and upload a file.');
      return;
    }

    try {
      final semesterId = _semesterController.text.trim().replaceAll(' ', '');
      final calendarData = jsonDecode(_jsonData!);
      calendarData['updatedBy'] = FirebaseAuth.instance.currentUser?.email;
      calendarData['timestamp'] = FieldValue.serverTimestamp();

      if (mode == 'replace') {
        await _firestore
            .collection('semester_calendar')
            .doc(semesterId)
            .set(calendarData);
      } else {
        // merge
        final docRef = _firestore
            .collection('semester_calendar')
            .doc(semesterId);
        final docSnap = await docRef.get();
        if (docSnap.exists) {
          final existingData = docSnap.data() ?? {};
          calendarData['officialEvents'] = [
            ...(existingData['officialEvents'] ?? []),
            ...calendarData['officialEvents'],
          ];
          calendarData['holidays'] = [
            ...(existingData['holidays'] ?? []),
            ...calendarData['holidays'],
          ];
          calendarData['examPeriods'] = [
            ...(existingData['examPeriods'] ?? []),
            ...calendarData['examPeriods'],
          ];
        }
        await docRef.set(calendarData);
      }

      widget.onShowSnackBar('Calendar $mode successfully!');
      setState(() {
        _filePath = null;
        _jsonData = null;
      });
    } catch (e) {
      widget.onShowSnackBar('Error uploading calendar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Calendar Management',
      actions: [
        ElevatedButton.icon(
          icon: const Icon(Icons.upload_file),
          label: const Text('Pick Excel File'),
          onPressed: _pickAndConvertExcel,
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.change_circle_outlined),
          label: const Text('Replace Calendar'),
          onPressed: () => _uploadCalendar('replace'),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.merge_type),
          label: const Text('Merge Calendar'),
          onPressed: () => _uploadCalendar('merge'),
        ),
      ],
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add note here
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Upload Format Requirements:\n'
              '- File: Excel (.xlsx, .xls)\n'
              '- Columns (in order): \n'
              '  1. name (string)\n'
              '  2. date (e.g., 2025-09-01 or 1-Sep-2025)\n'
              '  3. endDate (optional, same format as Date)\n'
              '  4. type (event, holiday, or exam)\n'
              '  5. startTime (optional, e.g., 09:00)\n'
              '  6. endTime (optional, e.g., 17:00)\n'
              '  7. location (optional, string)\n'
              '- Empty rows or invalid dates will be skipped.\n'
              'Please ensure that the uploaded file satisfies these requirements to ensure accurate integration into the app',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ),
          TextField(
            controller: _semesterController,
            decoration: InputDecoration(
              labelText: 'Semester (e.g., Fall 2025)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_filePath != null) Text('Selected file: $_filePath'),
          if (_jsonData != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Parsed JSON:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(_jsonData!, style: TextStyle(fontSize: 12)),
              ],
            ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('semester_calendar').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const CircularProgressIndicator();
              if (snapshot.hasError) return Text('Error: ${snapshot.error}');
              final entries = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final data = entries[index].data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data['semester'] ?? 'No semester'),
                    subtitle: Text(
                      'Updated by: ${data['updatedBy'] ?? 'Unknown'}',
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

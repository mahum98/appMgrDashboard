import 'dart:convert';
import 'dart:typed_data';

import 'package:appmgr_dashboard/sections/template.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/painting/box_border.dart' as border;
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:universal_html/html.dart' as html;

class CalendarSection extends StatefulWidget {
  final void Function(String) onShowSnackBar;
  const CalendarSection({required this.onShowSnackBar, Key? key})
    : super(key: key);
  @override
  _CalendarSectionState createState() => _CalendarSectionState();
}

class _CalendarSectionState extends State<CalendarSection> {
  String? _filePath;
  String? _jsonData;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};
  bool _isEditingEvent = false;
  Map<String, dynamic>? _originalEvent;
  final Map<String, DateTime?> _dateCache = {};
  late String _selectedSemester;

  DateTime _getSemesterStartDate(String semester) {
    final parts = semester.split(' ');
    final season = parts[0].toLowerCase();
    final year = int.tryParse(parts[1]) ?? DateTime.now().year;
    switch (season) {
      case 'fall':
        return DateTime(year, 8, 1);
      case 'spring':
        return DateTime(year, 2, 1);
      default:
        return DateTime(year, 1, 1);
    }
  }

  DateTime _getSemesterEndDate(String semester) {
    final parts = semester.split(' ');
    final season = parts[0].toLowerCase();
    final year = int.tryParse(parts[1]) ?? DateTime.now().year;
    switch (season) {
      case 'fall':
        return DateTime(year, 12, 31);
      case 'spring':
        return DateTime(year, 6, 30);
      default:
        return DateTime(year, 12, 31);
    }
  }

  String _determineNextSemester() {
    final now = DateTime.now();
    final month = now.month;
    final year = now.year;
    if (month >= 7) return 'Fall $year';
    if (month >= 2) return 'Fall ${year - 1}';
    return 'Spring $year';
  }

  List<String> _getPredefinedSemesters() {
    final y = DateTime.now().year;
    return [
      'Spring ${y - 1}',
      'Fall ${y - 1}',
      'Spring $y',
      'Fall $y',
      'Spring ${y + 1}',
      'Fall ${y + 1}',
      'Spring ${y + 2}',
    ];
  }

  @override
  void initState() {
    super.initState();
    _selectedSemester = _determineNextSemester();
    _loadEvents(_selectedSemester.toLowerCase().replaceAll(' ', ''));
  }

  Widget _buildSemesterDropdown() {
    final semesters = _getPredefinedSemesters();
    return DropdownButtonFormField<String>(
      value: _selectedSemester,
      decoration: InputDecoration(
        labelText: 'Semester *',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      items:
          semesters.map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
      onChanged: (String? newValue) {
        final sem = newValue ?? _determineNextSemester();
        setState(() {
          _selectedSemester = sem;
          final start = _getSemesterStartDate(sem);
          _focusedDay = start;
          _selectedDay = start;
          _dateController.text = DateFormat('yyyy-MM-dd').format(start);
        });
        _loadEvents(sem.toLowerCase().replaceAll(' ', ''));
      },
      validator: (value) => value == null ? 'Semester is required' : null,
    );
  }

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == 'null') return null;
    dateStr = dateStr.trim().replaceAll('"', '');
    if (_dateCache.containsKey(dateStr)) return _dateCache[dateStr];
    try {
      final isoDate = DateTime.parse(dateStr);
      _dateCache[dateStr] = DateTime(isoDate.year, isoDate.month, isoDate.day);
      return _dateCache[dateStr];
    } catch (e) {
      print('Failed to parse as ISO 8601: $dateStr');
    }
    final formats = [
      'yyyy-MM-dd',
      'd-MMM-yyyy',
      'yyyy/MM/dd',
      'MM/dd/yyyy',
      'dd-MM-yyyy',
    ];
    for (var format in formats) {
      try {
        final dateFormat = DateFormat(format);
        _dateCache[dateStr] = dateFormat.parseStrict(dateStr);
        return _dateCache[dateStr];
      } catch (e) {
        continue;
      }
    }
    print('Failed to parse date: $dateStr');
    _dateCache[dateStr] = null;
    return null;
  }

  bool isValidTimeFormat(String time) {
    final regex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    return regex.hasMatch(time);
  }

  Future<void> _loadEvents(String semesterId) async {
    final docSnap =
        await _firestore.collection('semester_calendar').doc(semesterId).get();
    if (docSnap.exists) {
      final data = docSnap.data() as Map<String, dynamic>? ?? {};
      final eventsMap = <DateTime, List<Map<String, dynamic>>>{};
      for (var eventType in ['officialEvents', 'holidays', 'examPeriods']) {
        final eventList = data[eventType] as List<dynamic>? ?? [];
        for (var event in eventList) {
          if (event is Map<String, dynamic> && event['date'] != null) {
            final startDate = _parseDate(event['date']?.toString());
            if (startDate == null) continue;
            final endDate =
                event['endDate'] != null
                    ? _parseDate(event['endDate']?.toString())
                    : startDate;
            if (endDate == null) continue;
            final start = DateTime(
              startDate.year,
              startDate.month,
              startDate.day,
            );
            final end = DateTime(endDate.year, endDate.month, endDate.day);
            final eventCopy = Map<String, dynamic>.from(
              event,
            ); // Preserve original
            eventCopy['type'] = eventType; // Add type for UI
            for (
              var date = start;
              !date.isAfter(end);
              date = date.add(const Duration(days: 1))
            ) {
              eventsMap.putIfAbsent(date, () => []).add(eventCopy);
            }
          }
        }
      }
      setState(() {
        _events = eventsMap;
        _selectedDay ??= _focusedDay;
        _dateController.text =
            _selectedDay != null
                ? DateFormat('yyyy-MM-dd').format(_selectedDay!)
                : '';
      });
    } else {
      setState(() => _events = {});
    }
  }

  Future<void> _pickAndConvertExcel() async {
    final input = html.InputElement()..type = 'file';
    input.accept = '.xlsx,.xls';
    input.click();
    input.onChange.listen((event) {
      final files = input.files;
      if (files?.isNotEmpty ?? false) {
        final file = files![0];
        final reader = html.FileReader();
        reader.onLoadEnd.listen((_) {
          setState(() => _filePath = file.name);
          final bytes = reader.result as Uint8List;
          try {
            final excel = Excel.decodeBytes(bytes);
            final table = excel.tables[excel.sheets.keys.first]!;
            final (officialEvents, holidays, examPeriods) = _parseExcelRows(
              table,
            );
            final jsonData = jsonEncode({
              'semester': _selectedSemester.trim().toLowerCase(),
              'officialEvents': officialEvents,
              'holidays': holidays,
              'examPeriods': examPeriods,
            });
            setState(() => _jsonData = jsonData);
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

  (
    List<Map<String, dynamic>>,
    List<Map<String, dynamic>>,
    List<Map<String, dynamic>>,
  )
  _parseExcelRows(Sheet table) {
    final officialEvents = <Map<String, dynamic>>[];
    final holidays = <Map<String, dynamic>>[];
    final examPeriods = <Map<String, dynamic>>[];
    final semesterStart = _getSemesterStartDate(_selectedSemester);
    final semesterEnd = _getSemesterEndDate(_selectedSemester);
    for (var row in table.rows.skip(1)) {
      if (row.isNotEmpty && row[0]?.value != null) {
        final name = row[0]?.value.toString() ?? '';
        final dateStr = row[1]?.value.toString() ?? '';
        final endDateStr = row[2]?.value?.toString();
        final type = (row[3]?.value.toString() ?? '').toLowerCase();
        final date = _parseDate(dateStr);
        if (date == null) {
          widget.onShowSnackBar(
            'Invalid date format in row: $name, Date: $dateStr',
          );
          continue;
        }
        if (date.isBefore(semesterStart) || date.isAfter(semesterEnd)) {
          widget.onShowSnackBar(
            'Date $dateStr is outside semester range for $name',
          );
          continue;
        }
        final event = {
          'name': name,
          'date': date.toIso8601String(),
          'type': type,
        };
        if (endDateStr != null && endDateStr.isNotEmpty) {
          final endDate = _parseDate(endDateStr);
          if (endDate == null) {
            widget.onShowSnackBar(
              'Invalid endDate format in row: $name, endDate: $endDateStr',
            );
            continue;
          }
          if (endDate.isBefore(date)) {
            widget.onShowSnackBar(
              'End date $endDateStr is before start date for $name',
            );
            continue;
          }
          if (endDate.isAfter(semesterEnd)) {
            widget.onShowSnackBar(
              'End date $endDateStr is outside semester range for $name',
            );
            continue;
          }
          event['endDate'] = endDate.toIso8601String();
        } else if (type == 'holiday' || type == 'exam') {
          event['endDate'] =
              (date.add(
                Duration(days: type == 'holiday' ? 1 : 5),
              )).toIso8601String();
        }
        if (type == 'event') {
          final startTime = row[4]?.value.toString() ?? '';
          final endTime = row[5]?.value.toString() ?? '';
          if (startTime.isNotEmpty && !isValidTimeFormat(startTime)) {
            widget.onShowSnackBar('Invalid start time $startTime for $name');
            continue;
          }
          if (endTime.isNotEmpty && !isValidTimeFormat(endTime)) {
            widget.onShowSnackBar('Invalid end time $endTime for $name');
            continue;
          }
          event.addAll({
            'startTime': startTime,
            'endTime': endTime,
            'location': row[6]?.value.toString() ?? '',
          });
          officialEvents.add(event);
        } else if (type == 'holiday') {
          holidays.add(event);
        } else if (type == 'exam') {
          examPeriods.add(event);
        }
      }
    }
    return (officialEvents, holidays, examPeriods);
  }

  Future<void> _uploadCalendar(String mode) async {
    if (_selectedSemester.isEmpty || _jsonData == null) {
      widget.onShowSnackBar('Please select a semester and upload a file.');
      return;
    }
    try {
      final semesterId = _selectedSemester.trim().toLowerCase().replaceAll(
        ' ',
        '',
      );
      final calendarData = jsonDecode(_jsonData!) as Map<String, dynamic>;
      calendarData.addAll({
        'updatedBy': FirebaseAuth.instance.currentUser?.email ?? 'unknown',
        'timestamp': FieldValue.serverTimestamp(),
      });
      final docRef = _firestore.collection('semester_calendar').doc(semesterId);
      if (mode == 'replace') {
        await docRef.set(calendarData);
      } else {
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
      _loadEvents(semesterId);
      setState(() {
        _filePath = null;
        _jsonData = null;
      });
    } catch (e) {
      widget.onShowSnackBar('Error uploading calendar: $e');
    }
  }

  final _eventFormKey = GlobalKey<FormState>();
  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String _selectedEventType = 'officialEvents';

  Future<void> _addEvent() async {
    if (!_eventFormKey.currentState!.validate() ||
        _selectedSemester.isEmpty ||
        _selectedDay == null) {
      widget.onShowSnackBar(
        'Please fill all required fields, select a semester, and pick a date.',
      );
      return;
    }
    try {
      final semesterId = _selectedSemester.trim().toLowerCase().replaceAll(
        ' ',
        '',
      );
      final date = _parseDate(_dateController.text);
      if (date == null) {
        widget.onShowSnackBar('Invalid date format.');
        return;
      }
      final semesterStart = _getSemesterStartDate(_selectedSemester);
      final semesterEnd = _getSemesterEndDate(_selectedSemester);
      if (date.isBefore(semesterStart) || date.isAfter(semesterEnd)) {
        widget.onShowSnackBar(
          'Event date must be within the semester ($semesterStart to $semesterEnd).',
        );
        return;
      }
      final endDate =
          _endDateController.text.isNotEmpty
              ? _parseDate(_endDateController.text)
              : null;
      if (_endDateController.text.isNotEmpty && endDate == null) {
        widget.onShowSnackBar('Invalid end date format. Use yyyy-MM-dd.');
        return;
      }
      if (endDate != null) {
        if (endDate.isBefore(date)) {
          widget.onShowSnackBar('End date cannot be before start date.');
          return;
        }
        if (endDate.isAfter(semesterEnd)) {
          widget.onShowSnackBar('End date must be within the semester.');
          return;
        }
      }
      final startTime = _startTimeController.text;
      final endTime = _endTimeController.text;
      if (startTime.isNotEmpty && !isValidTimeFormat(startTime)) {
        widget.onShowSnackBar(
          'Invalid start time format. Use HH:mm (e.g., 09:00).',
        );
        return;
      }
      if (endTime.isNotEmpty && !isValidTimeFormat(endTime)) {
        widget.onShowSnackBar(
          'Invalid end time format. Use HH:mm (e.g., 17:00).',
        );
        return;
      }
      if (startTime.isNotEmpty && endTime.isNotEmpty) {
        final startParts = startTime.split(':').map(int.parse).toList();
        final endParts = endTime.split(':').map(int.parse).toList();
        final startMinutes = startParts[0] * 60 + startParts[1];
        final endMinutes = endParts[0] * 60 + endParts[1];
        if (endMinutes <= startMinutes) {
          widget.onShowSnackBar('End time must be after start time.');
          return;
        }
      }
      final event = {
        'name': _eventNameController.text.trim(),
        'date': date.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'startTime': startTime.isEmpty ? null : startTime,
        'endTime': endTime.isEmpty ? null : endTime,
        'location':
            _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
        'type': _selectedEventType,
      };
      await _firestore.collection('semester_calendar').doc(semesterId).update({
        _selectedEventType: FieldValue.arrayUnion([event]),
        'updatedBy': FirebaseAuth.instance.currentUser?.email ?? 'unknown',
        'timestamp': FieldValue.serverTimestamp(),
      });
      widget.onShowSnackBar('Event added successfully!');
      _clearEventForm();
      _loadEvents(semesterId);
    } catch (e) {
      widget.onShowSnackBar('Error adding event: $e');
    }
  }

  Future<void> _updateEvent() async {
    if (!_eventFormKey.currentState!.validate() || _originalEvent == null) {
      widget.onShowSnackBar('Please fill all required fields.');
      return;
    }
    try {
      final semesterId = _selectedSemester.trim().toLowerCase().replaceAll(
        ' ',
        '',
      );
      final date = _parseDate(_dateController.text)!;
      final semesterStart = _getSemesterStartDate(_selectedSemester);
      final semesterEnd = _getSemesterEndDate(_selectedSemester);
      if (date.isBefore(semesterStart) || date.isAfter(semesterEnd)) {
        widget.onShowSnackBar(
          'Event date must be within the semester ($semesterStart to $semesterEnd).',
        );
        return;
      }
      final endDate =
          _endDateController.text.isNotEmpty
              ? _parseDate(_endDateController.text)
              : null;
      if (_endDateController.text.isNotEmpty && endDate == null) {
        widget.onShowSnackBar('Invalid end date format. Use yyyy-MM-dd.');
        return;
      }
      if (endDate != null) {
        if (endDate.isBefore(date)) {
          widget.onShowSnackBar('End date cannot be before start date.');
          return;
        }
        if (endDate.isAfter(semesterEnd)) {
          widget.onShowSnackBar('End date must be within the semester.');
          return;
        }
      }
      final startTime = _startTimeController.text;
      final endTime = _endTimeController.text;
      if (startTime.isNotEmpty && !isValidTimeFormat(startTime)) {
        widget.onShowSnackBar(
          'Invalid start time format. Use HH:mm (e.g., 09:00).',
        );
        return;
      }
      if (endTime.isNotEmpty && !isValidTimeFormat(endTime)) {
        widget.onShowSnackBar(
          'Invalid end time format. Use HH:mm (e.g., 17:00).',
        );
        return;
      }
      if (startTime.isNotEmpty && endTime.isNotEmpty) {
        final startParts = startTime.split(':').map(int.parse).toList();
        final endParts = endTime.split(':').map(int.parse).toList();
        final startMinutes = startParts[0] * 60 + startParts[1];
        final endMinutes = endParts[0] * 60 + endParts[1];
        if (endMinutes <= startMinutes) {
          widget.onShowSnackBar('End time must be after start time.');
          return;
        }
      }
      // Fetch the original event from Firestore to ensure exact match
      final docRef = _firestore.collection('semester_calendar').doc(semesterId);
      final docSnap = await docRef.get();
      if (!docSnap.exists) {
        widget.onShowSnackBar('Semester document not found.');
        return;
      }
      final data = docSnap.data() as Map<String, dynamic>? ?? {};
      final arrayField = _originalEvent!['type'] as String;
      final events = List<Map<String, dynamic>>.from(data[arrayField] ?? []);
      final targetEvent = events.firstWhere(
        (e) =>
            e['date'] == _originalEvent!['date'] &&
            e['name'] == _originalEvent!['name'] &&
            (e['endDate'] ?? '') == (_originalEvent!['endDate'] ?? ''),
        orElse: () => _originalEvent!,
      );
      final newEvent = {
        'name': _eventNameController.text.trim(),
        'date': date.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'startTime': startTime.isEmpty ? null : startTime,
        'endTime': endTime.isEmpty ? null : endTime,
        'location':
            _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
        'type': _selectedEventType,
      };
      await docRef.update({
        arrayField: FieldValue.arrayRemove([targetEvent]),
        _selectedEventType: FieldValue.arrayUnion([newEvent]),
        'updatedBy': FirebaseAuth.instance.currentUser?.email ?? 'unknown',
        'timestamp': FieldValue.serverTimestamp(),
      });
      widget.onShowSnackBar('Event updated successfully!');
      setState(() {
        _isEditingEvent = false;
        _originalEvent = null;
      });
      _clearEventForm();
      _loadEvents(semesterId);
    } catch (e) {
      widget.onShowSnackBar('Error updating event: $e');
    }
  }

  void _clearEventForm() {
    _eventNameController.clear();
    _endDateController.clear();
    _startTimeController.clear();
    _endTimeController.clear();
    _locationController.clear();
    setState(() => _selectedEventType = 'officialEvents');
  }

  @override
  void dispose() {
    _eventNameController.dispose();
    _dateController.dispose();
    _endDateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  int _getSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 100;
    if (width > 800) return 70;
    return 50;
  }

  Future<void> _onEventAction(String action, Map<String, dynamic> event) async {
    final semesterId = _selectedSemester.trim().toLowerCase().replaceAll(
      ' ',
      '',
    );
    final docRef = _firestore.collection('semester_calendar').doc(semesterId);

    if (action == 'delete') {
      try {
        // Use the original event map stored in Firestore
        final docSnap = await docRef.get();
        if (!docSnap.exists) {
          widget.onShowSnackBar('Semester document not found.');
          return;
        }
        final data = docSnap.data() as Map<String, dynamic>? ?? {};
        final arrayField = event['type'] as String; // e.g., 'officialEvents'
        final events = List<Map<String, dynamic>>.from(data[arrayField] ?? []);
        // Find the event with matching date and name to ensure exact match
        final targetEvent = events.firstWhere(
          (e) =>
              e['date'] == event['date'] &&
              e['name'] == event['name'] &&
              (e['endDate'] ?? '') == (event['endDate'] ?? ''),
          orElse: () => event, // Fallback to provided event
        );
        await docRef.update({
          arrayField: FieldValue.arrayRemove([targetEvent]),
        });
        widget.onShowSnackBar('Event deleted successfully.');
        _loadEvents(semesterId);
      } catch (e) {
        widget.onShowSnackBar('Error deleting event: $e');
      }
    } else if (action == 'edit') {
      setState(() {
        _isEditingEvent = true;
        _originalEvent = Map<String, dynamic>.from(
          event,
        ); // Deep copy to preserve original
        _eventNameController.text = event['name'] ?? '';
        _dateController.text =
            event['date'] != null
                ? DateFormat('yyyy-MM-dd').format(_parseDate(event['date'])!)
                : '';
        _endDateController.text =
            event['endDate'] != null
                ? DateFormat('yyyy-MM-dd').format(_parseDate(event['endDate'])!)
                : '';
        _startTimeController.text = event['startTime'] ?? '';
        _endTimeController.text = event['endTime'] ?? '';
        _locationController.text = event['location'] ?? '';
        _selectedEventType = event['type'] ?? 'officialEvents';
      });
      widget.onShowSnackBar('Edit mode enabled; update and submit');
    }
  }

  Future<void> _onSemesterAction(String action, String docId) async {
    final ref = _firestore.collection('semester_calendar').doc(docId);
    if (action == 'delete') {
      await ref.delete();
      widget.onShowSnackBar('Semester deleted');
      setState(() => _events = {});
    } else if (action == 'edit') {
      _selectedSemester = docId;
      widget.onShowSnackBar('Loaded semester "$docId" for editing');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Calendar Management',
      actions: [],
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const Text(
                      'Upload Format Requirements:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '- File: Excel (.xlsx, .xls)\n'
                      '- Columns (in order):\n'
                      '  1. name (string)\n'
                      '  2. date (e.g., 2025-09-01 or 1-Sep-2025)\n'
                      '  3. endDate (optional, same format as Date)\n'
                      '  4. type (event, holiday, or exam)\n'
                      '  5. startTime (optional, e.g., 09:00)\n'
                      '  6. endTime (optional, e.g., 17:00)\n'
                      '  7. location (optional, string)\n'
                      '- Empty rows or invalid dates will be skipped.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                Column(
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Pick Excel File'),
                      onPressed: _pickAndConvertExcel,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: _getSize(context).toDouble(),
                          vertical: _getSize(context) / 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.change_circle_outlined),
                          label: const Text('Replace Calendar'),
                          onPressed: () => _uploadCalendar('replace'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.merge_type),
                          label: const Text('Merge Calendar'),
                          onPressed: () => _uploadCalendar('merge'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSemesterDropdown(),
            const SizedBox(height: 16),
            if (_selectedSemester.trim().isEmpty)
              const Text(
                'Please select a semester (e.g., Fall 2025) to load the calendar.',
                style: TextStyle(
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed:
                  () => setState(() {
                    _focusedDay = DateTime.now();
                    _selectedDay = DateTime.now();
                    _dateController.text = DateFormat(
                      'yyyy-MM-dd',
                    ).format(_selectedDay!);
                  }),
              child: const Text('Go to Today'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TableCalendar(
                  firstDay: DateTime.utc(DateTime.now().year - 3, 1, 1),
                  lastDay: DateTime.utc(DateTime.now().year + 3, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected:
                      (selectedDay, focusedDay) => setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                        _dateController.text = DateFormat(
                          'yyyy-MM-dd',
                        ).format(selectedDay);
                      }),
                  onFormatChanged:
                      (format) => setState(() => _calendarFormat = format),
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                  eventLoader:
                      (day) =>
                          _events[DateTime(day.year, day.month, day.day)] ?? [],
                  calendarStyle: CalendarStyle(
                    todayTextStyle: TextStyle(color: Colors.black),
                    markerSize: 2,
                    canMarkersOverflow: false,
                    todayDecoration: BoxDecoration(
                      border: border.Border.all(color: Colors.blue, width: 2),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                    ),
                    defaultDecoration: BoxDecoration(shape: BoxShape.circle),
                    weekendDecoration: BoxDecoration(shape: BoxShape.circle),
                    outsideDecoration: BoxDecoration(shape: BoxShape.circle),
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      final normalizedDay = DateTime(
                        day.year,
                        day.month,
                        day.day,
                      );
                      final events = _events[normalizedDay] ?? [];
                      if (events.isNotEmpty) {
                        final eventTypes =
                            events
                                .map((e) => e['type']?.toString() ?? 'event')
                                .toSet();
                        Color? shadeColor;
                        if (eventTypes.contains('holidays')) {
                          shadeColor = Colors.green.withOpacity(0.3);
                        } else if (eventTypes.contains('examPeriods')) {
                          shadeColor = Colors.orange.withOpacity(0.3);
                        } else {
                          shadeColor = Colors.lightBlueAccent.withOpacity(0.3);
                        }
                        return Container(
                          margin: const EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            color: shadeColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        );
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedDay != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Events on ${DateFormat('MMM d, yyyy').format(_selectedDay!)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      ...(_events[DateTime(
                                _selectedDay!.year,
                                _selectedDay!.month,
                                _selectedDay!.day,
                              )] ??
                              [])
                          .map(
                            (event) => ListTile(
                              title: Text(
                                event['name'] ?? 'Unnamed Event',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children:
                                    [
                                          if (event['type'] != null)
                                            Text(
                                              'Type: ${event['type'] == 'officialEvents'
                                                  ? 'Official Event'
                                                  : event['type'] == 'holidays'
                                                  ? 'Holiday'
                                                  : 'Exam Period'}',
                                            ),
                                          if (event['location'] != null)
                                            Text(
                                              'Location: ${event['location']}',
                                            ),
                                          if (event['startTime'] != null &&
                                              event['endTime'] != null)
                                            Text(
                                              'Time: ${event['startTime']} - ${event['endTime']}',
                                            ),
                                          if (event['endDate'] != null)
                                            Text(
                                              'End Date: ${DateFormat('MMM d, yyyy').format(_parseDate(event['endDate']!)!)}',
                                            ),
                                        ]
                                        .map(
                                          (widget) => Padding(
                                            padding: const EdgeInsets.only(
                                              top: 4.0,
                                            ),
                                            child: widget,
                                          ),
                                        )
                                        .toList(),
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) => _onEventAction(v, event),
                                itemBuilder:
                                    (_) => [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (_filePath != null)
              Text(
                'Selected file: $_filePath',
                style: TextStyle(color: Colors.grey),
              ),
            if (_jsonData != null)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Parsed JSON:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(_jsonData!, style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (canAddEvent())
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _eventFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditingEvent ? 'Edit Event' : 'Add New Event',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _eventNameController,
                          decoration: InputDecoration(
                            labelText: 'Event Name *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          validator:
                              (value) =>
                                  (value?.isEmpty ?? true)
                                      ? 'Event name is required'
                                      : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _dateController,
                          enabled: false,
                          decoration: InputDecoration(
                            labelText: 'Date (yyyy-MM-dd) *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _endDateController,
                          decoration: InputDecoration(
                            labelText: 'End Date (yyyy-MM-dd, optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          keyboardType: TextInputType.datetime,
                          validator: (value) {
                            if (value == null || value.isEmpty) return null;
                            final endDate = _parseDate(value);
                            if (endDate == null)
                              return 'Invalid end date format. Use yyyy-MM-dd';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _startTimeController,
                          decoration: InputDecoration(
                            labelText: 'Start Time (HH:mm, optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          keyboardType: TextInputType.datetime,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _endTimeController,
                          decoration: InputDecoration(
                            labelText: 'End Time (HH:mm, optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          keyboardType: TextInputType.datetime,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            labelText: 'Location (optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedEventType,
                          decoration: InputDecoration(
                            labelText: 'Event Type *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          items:
                              [
                                {
                                  'value': 'officialEvents',
                                  'label': 'Official Event',
                                },
                                {'value': 'holidays', 'label': 'Holiday'},
                                {
                                  'value': 'examPeriods',
                                  'label': 'Exam Period',
                                },
                              ].map((item) {
                                return DropdownMenuItem<String>(
                                  value: item['value'],
                                  child: Text(item['label']!),
                                );
                              }).toList(),
                          onChanged:
                              (String? newValue) => setState(() {
                                _selectedEventType =
                                    newValue ?? 'officialEvents';
                              }),
                          validator:
                              (value) =>
                                  value == null
                                      ? 'Event type is required'
                                      : null,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isEditingEvent ? _updateEvent : _addEvent,
                          child: Text(
                            _isEditingEvent ? 'Update Event' : 'Add Event',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      _firestore.collection('semester_calendar').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData)
                      return const Center(child: CircularProgressIndicator());
                    if (snapshot.hasError)
                      return Text(
                        'Error: ${snapshot.error}',
                        style: TextStyle(color: Colors.red),
                      );
                    final entries = snapshot.data!.docs;
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final data =
                            entries[index].data() as Map<String, dynamic>;
                        return ListTile(
                          title: Text(
                            data['semester'] ?? 'No semester',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            'Updated by: ${data['updatedBy'] ?? 'Unknown'}',
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool canAddEvent() {
    final today = DateTime.now();
    final selected =
        _selectedDay != null
            ? DateTime(
              _selectedDay!.year,
              _selectedDay!.month,
              _selectedDay!.day,
            )
            : null;
    final semesterStart = _getSemesterStartDate(_selectedSemester);
    final semesterEnd = _getSemesterEndDate(_selectedSemester);
    return (selected != null &&
        !selected.isBefore(DateTime(today.year, today.month, today.day)) &&
        !selected.isBefore(semesterStart) &&
        !selected.isAfter(semesterEnd));
  }
}

import 'dart:convert';
import 'dart:typed_data'; // Added for Uint8List

import 'package:appmgr_dashboard/sections/template.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart'; // Ensure this is the correct import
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
  final TextEditingController _semesterController = TextEditingController();
  String? _filePath;
  String? _jsonData;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};

  final Map<String, DateTime?> _dateCache = {};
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

            for (
              var date = start;
              !date.isAfter(end);
              date = date.add(const Duration(days: 1))
            ) {
              eventsMap.putIfAbsent(date, () => []).add({
                ...event,
                'type': event['type']?.toString() ?? eventType,
              });
            }
          }
        }
      }

      setState(() {
        _events = eventsMap;
        _selectedDay ??= _focusedDay;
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
          final bytes = reader.result as Uint8List; // Explicitly cast
          try {
            final excel = Excel.decodeBytes(bytes);
            final table = excel.tables[excel.sheets.keys.first]!;
            final (officialEvents, holidays, examPeriods) = _parseExcelRows(
              table,
            );

            final jsonData = jsonEncode({
              'semester': _semesterController.text.trim().toLowerCase(),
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
    for (var row in table.rows.skip(1)) {
      if (row.isNotEmpty && row[0]?.value != null) {
        final name = row[0]?.value.toString() ?? '';
        final dateStr = row[1]?.value.toString() ?? '';
        final endDateStr = row[2]?.value?.toString();
        final type = (row[3]?.value.toString() ?? '').toLowerCase();

        print(
          'Row Data: name=$name, dateStr=$dateStr, endDateStr=$endDateStr, type=$type',
        );
        final date = _parseDate(dateStr);
        if (date == null) {
          widget.onShowSnackBar(
            'Invalid date format in row: $name, Date: $dateStr',
          );
          continue;
        }

        final event = {'name': name, 'date': date.toIso8601String()};
        if (endDateStr != null && endDateStr.isNotEmpty) {
          final endDate = _parseDate(endDateStr);
          if (endDate == null) {
            widget.onShowSnackBar(
              'Invalid endDate format in row: $name, endDate: $endDateStr',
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
          event.addAll({
            'startTime': row[4]?.value.toString() ?? '09:00',
            'endTime': row[5]?.value.toString() ?? '17:00',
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
    if (_semesterController.text.isEmpty || _jsonData == null) {
      widget.onShowSnackBar('Please enter a semester and upload a file.');
      return;
    }

    try {
      final semesterId = _semesterController.text
          .trim()
          .toLowerCase()
          .replaceAll(' ', '');
      final calendarData = jsonDecode(_jsonData!) as Map<String, dynamic>;
      calendarData.addAll({
        'updatedBy': FirebaseAuth.instance.currentUser?.email,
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
        _semesterController.text.isEmpty) {
      widget.onShowSnackBar(
        'Please fill all required fields and enter a semester.',
      );
      return;
    }

    try {
      final semesterId = _semesterController.text
          .trim()
          .toLowerCase()
          .replaceAll(' ', '');
      final date = _parseDate(_dateController.text);
      if (date == null) {
        widget.onShowSnackBar('Invalid date format. Use yyyy-mm-dd.');
        return;
      }

      final endDate =
          _endDateController.text.isNotEmpty
              ? _parseDate(_endDateController.text)
              : date;
      if (_endDateController.text.isNotEmpty && endDate == null) {
        widget.onShowSnackBar('Invalid end date format. Use yyyy-mm-dd.');
        return;
      }
      if (endDate != null && endDate.isBefore(date)) {
        widget.onShowSnackBar('End date cannot be before start date.');
        return;
      }

      final event = {
        'name': _eventNameController.text.trim(),
        'date': date.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'startTime':
            _startTimeController.text.isEmpty
                ? '09:00'
                : _startTimeController.text,
        'endTime':
            _endTimeController.text.isEmpty ? '17:00' : _endTimeController.text,
        'location':
            _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
      };

      await _firestore.collection('semester_calendar').doc(semesterId).update({
        _selectedEventType: FieldValue.arrayUnion([event]),
        'updatedBy': FirebaseAuth.instance.currentUser?.email,
        'timestamp': FieldValue.serverTimestamp(),
      });

      widget.onShowSnackBar('Event added successfully!');
      _clearEventForm();
      _loadEvents(semesterId);
    } catch (e) {
      widget.onShowSnackBar('Error adding event: $e');
    }
  }

  void _clearEventForm() {
    _eventNameController.clear();
    _dateController.clear();
    _endDateController.clear();
    _startTimeController.clear();
    _endTimeController.clear();
    _locationController.clear();
    setState(() => _selectedEventType = 'officialEvents');
  }

  @override
  void initState() {
    super.initState();
    _semesterController.addListener(() {
      final semesterId = _semesterController.text
          .trim()
          .toLowerCase()
          .replaceAll(' ', '');
      if (semesterId.isNotEmpty) {
        _loadEvents(semesterId);
      } else {
        setState(() => _events = {});
      }
    });
  }

  @override
  void dispose() {
    _semesterController.removeListener(() {});
    _semesterController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return AdminPageTemplate(
      title: 'Calendar Management', // Changed to String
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

            TextField(
              controller: _semesterController,
              decoration: InputDecoration(
                labelText: 'Semester (e.g., Fall 2025)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 16),
            if (_semesterController.text.trim().isEmpty)
              const Text(
                'Please enter a semester (e.g., Fall 2025) to load the calendar.',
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
                        (eventTypes.contains('holidays'))
                            ? shadeColor = Colors.green.withOpacity(0.3)
                            : (eventTypes.contains('examPeriods'))
                            ? shadeColor = Colors.orange.withOpacity(0.3)
                            :
                            // (eventTypes.contains('officialEvents'))
                            shadeColor = Colors.lightBlueAccent.withOpacity(
                              0.3,
                            );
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
                                              'Type: ${event['type'].toString().split('s')[0]}',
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
                                              'End Date: ${DateFormat('MMM d, yyyy').format(_parseDate(event['endDate']!.toString())!)}',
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
                      const Text(
                        'Add New Event',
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
                          labelStyle: const TextStyle(color: Colors.black),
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
                        decoration: InputDecoration(
                          labelText: 'Date (yyyy-mm-dd) *',
                          labelStyle: const TextStyle(color: Colors.black),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        keyboardType: TextInputType.datetime,
                        validator:
                            (value) =>
                                (value?.isEmpty ?? true)
                                    ? 'Date is required'
                                    : (_parseDate(value) == null
                                        ? 'Invalid date format. Use yyyy-mm-dd'
                                        : null),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _endDateController,
                        decoration: InputDecoration(
                          labelText: 'End Date (yyyy-mm-dd, optional)',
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
                          labelStyle: const TextStyle(color: Colors.black),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        items:
                            ['officialEvents', 'holidays', 'examPeriods'].map((
                              String value,
                            ) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value
                                      .replaceAll('s\$', '')
                                      .replaceFirstMapped(
                                        RegExp(r'^[a-z]'),
                                        (match) =>
                                            match.group(0)!.toUpperCase(),
                                      ),
                                ),
                              );
                            }).toList(),
                        onChanged:
                            (String? newValue) => setState(
                              () =>
                                  _selectedEventType =
                                      newValue ?? 'officialEvents',
                            ),
                        validator:
                            (value) =>
                                (value == null)
                                    ? 'Event type is required'
                                    : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _addEvent,
                        child: const Text('Add Event'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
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
}

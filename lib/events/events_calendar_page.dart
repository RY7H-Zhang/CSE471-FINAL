import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../models/event.dart';
import '../services/firestore_service.dart';
import '../widgets/event_card.dart';

class EventsCalendarPage extends StatefulWidget {
  const EventsCalendarPage({super.key});

  @override
  State<EventsCalendarPage> createState() => _EventsCalendarPageState();
}

class _EventsCalendarPageState extends State<EventsCalendarPage> {
  final _firestoreService = FirestoreService();
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final startOfDay =
    DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime.utc(2023, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) =>
          day.year == _selectedDay.year &&
              day.month == _selectedDay.month &&
              day.day == _selectedDay.day,
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          calendarFormat: CalendarFormat.week,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              const Text('Category:'),
              const SizedBox(width: 8),
              DropdownButton<String?>(
                value: _categoryFilter,
                hint: const Text('All'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('All')),
                  DropdownMenuItem(value: 'Club', child: Text('Club')),
                  DropdownMenuItem(value: 'Volunteer', child: Text('Volunteer')),
                  DropdownMenuItem(value: 'Social', child: Text('Social')),
                  DropdownMenuItem(value: 'Academic', child: Text('Academic')),
                ],
                onChanged: (value) {
                  setState(() => _categoryFilter = value);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Event>>(
            stream: _firestoreService.eventsInRange(startOfDay, endOfDay),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              var events = snapshot.data!;
              if (_categoryFilter != null) {
                events = events
                    .where((e) => e.category == _categoryFilter)
                    .toList();
              }
              if (events.isEmpty) {
                return Center(
                  child: Text(
                    'No events on ${DateFormat.yMMMd().format(_selectedDay)}',
                  ),
                );
              }
              return ListView.builder(
                itemCount: events.length,
                itemBuilder: (context, index) {
                  final event = events[index];
                  return EventCard(event: event);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/admin_service.dart';
import '../services/schedule_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<dynamic>> schedules;
  static const int _itemsPerPage = 5;
  int _currentPage = 0;

  final days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _refreshSchedules();
  }

  void _refreshSchedules() {
    _currentPage = 0;
    schedules = ScheduleService.getSchedules();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddScheduleSheet(),
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(
                        'ADD VACANT ROOM SCHEDULE',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: _buttonStyle(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),

              FutureBuilder<List<dynamic>>(
                future: schedules,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Error loading schedules: ${snapshot.error}',
                      style: GoogleFonts.plusJakartaSans(),
                    );
                  }

                  final data = snapshot.data ?? [];

                  final pageCount = (data.length / _itemsPerPage).ceil();

                  final safePage = _currentPage < pageCount
                      ? _currentPage
                      : pageCount - 1;

                  final startIndex = safePage * _itemsPerPage;

                  final endIndex = (startIndex + _itemsPerPage > data.length)
                      ? data.length
                      : startIndex + _itemsPerPage;

                  final pageData = data.sublist(startIndex, endIndex);

                  if (data.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Text(
                          'No room schedules available.',
                          style: GoogleFonts.plusJakartaSans(),
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data.length} Schedules',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...pageData.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _scheduleCard(s),
                        ),
                      ),

                      if (pageCount > 1) ...[
                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: safePage > 0
                                  ? () {
                                      setState(() {
                                        _currentPage = safePage - 1;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                              label: const Text('Previous'),
                            ),

                            Text(
                              'Page ${safePage + 1} of $pageCount',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            TextButton.icon(
                              onPressed: safePage < pageCount - 1
                                  ? () {
                                      setState(() {
                                        _currentPage = safePage + 1;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                              label: const Text('Next'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SCHEDULE CARD
  Widget _scheduleCard(Map<String, dynamic> s) {
    final room = s['roomInfo'] ?? {};

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _box(18, Colors.white),
      child: Row(
        children: [
          _container(
            72,
            14,
            const Color(0xFFFEF8E6),
            Text(
              '${room['roomNumber'] ?? 'N/A'}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: () => _showAddScheduleSheet(s),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _confirmDeleteSchedule(s),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Colors.red,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _info(
                      'DAY',
                      Icons.calendar_today_outlined,
                      '${s['day'] ?? 'N/A'}'.toUpperCase(),
                      2,
                    ),
                    _info(
                      'START',
                      Icons.access_time,
                      '${s['fromTime'] ?? 'N/A'}',
                      3,
                    ),
                    _info(
                      'END',
                      Icons.access_time,
                      '${s['toTime'] ?? 'N/A'}',
                      3,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteSchedule(Map<String, dynamic> schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Delete Schedule?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to delete the schedule for '
          '${schedule['roomInfo']?['roomNumber'] ?? 'this room'} '
          'on ${schedule['day']}?',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: GoogleFonts.plusJakartaSans()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete', style: GoogleFonts.plusJakartaSans()),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await AdminService.deleteSchedule(
        schedId: schedule['schedId'].toString(),
      );

      if (!mounted) return;

      setState(_refreshSchedules);
      _message('Schedule deleted successfully!');
    } catch (e) {
      if (!mounted) return;
      _message(e.toString());
    }
  }

  // ADD / EDIT SCHEDULE FORM
  Future<void> _showAddScheduleSheet([Map<String, dynamic>? schedule]) async {
    List<dynamic> rooms;

    try {
      rooms = await AdminService.getRooms();
    } catch (e) {
      if (mounted) _message(e.toString());
      return;
    }

    if (!mounted) return;

    String? roomId = schedule?['roomId']?.toString();
    String? day = schedule?['day']?.toString();

    // Safely parse times such as 9:00 AM or 12:30 PM.
    TimeOfDay? parseTime(String? value) {
      if (value == null) return null;

      final match = RegExp(
        r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
        caseSensitive: false,
      ).firstMatch(value.trim());

      if (match == null) {
        debugPrint('Invalid time format: $value');
        return null;
      }

      int hour = int.parse(match.group(1)!);
      int minute = int.parse(match.group(2)!);
      String period = match.group(3)!.toUpperCase();

      if (hour < 1 || hour > 12 || minute < 0 || minute > 59) {
        debugPrint('Time out of range: $value');
        return null;
      }

      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    }

    TimeOfDay? start = parseTime(schedule?['fromTime']?.toString());
    TimeOfDay? end = parseTime(schedule?['toTime']?.toString());

    bool saving = false;

    String formatTime(TimeOfDay t) =>
        '${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:'
        '${t.minute.toString().padLeft(2, '0')} '
        '${t.period == DayPeriod.am ? 'AM' : 'PM'}';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          Future<void> pickTime(bool isStart) async {
            final picked = await showTimePicker(
              context: context,
              initialTime: isStart
                  ? (start ?? const TimeOfDay(hour: 9, minute: 0))
                  : (end ?? const TimeOfDay(hour: 10, minute: 0)),
            );

            if (picked != null) {
              setSheetState(() {
                if (isStart) {
                  start = picked;
                } else {
                  end = picked;
                }
              });
            }
          }

          Widget field(String label, Widget child) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              child,
            ],
          );

          Widget timeField(String label, TimeOfDay? time, bool isStart) =>
              Expanded(
                child: field(
                  label,
                  OutlinedButton(
                    onPressed: () => pickTime(isStart),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          time == null ? 'Select time' : formatTime(time),
                          style: GoogleFonts.plusJakartaSans(),
                        ),
                        const Icon(Icons.access_time, size: 18),
                      ],
                    ),
                  ),
                ),
              );

          return Container(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 70,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  Text(
                    schedule == null
                        ? 'Add Room Schedule'
                        : 'Edit Room Schedule',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 20),

                  field(
                    'Room Number',
                    DropdownButtonFormField<String>(
                      value: roomId,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      hint: Text(
                        'Select room',
                        style: GoogleFonts.plusJakartaSans(),
                      ),
                      items: rooms
                          .map(
                            (r) => DropdownMenuItem<String>(
                              value: r['roomId'].toString(),
                              child: Text(
                                r['roomNumber'].toString(),
                                style: GoogleFonts.plusJakartaSans(),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setSheetState(() => roomId = v),
                    ),
                  ),

                  const SizedBox(height: 16),

                  field(
                    'Day',
                    DropdownButtonFormField<String>(
                      value: day,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      hint: Text(
                        'Select day',
                        style: GoogleFonts.plusJakartaSans(),
                      ),
                      items: days
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(
                                d,
                                style: GoogleFonts.plusJakartaSans(),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setSheetState(() => day = v),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      timeField('Start Time', start, true),
                      const SizedBox(width: 12),
                      timeField('End Time', end, false),
                    ],
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              if (roomId == null ||
                                  day == null ||
                                  start == null ||
                                  end == null) {
                                _message('Please complete all fields.');
                                return;
                              }

                              final startM = start!.hour * 60 + start!.minute;
                              final endM = end!.hour * 60 + end!.minute;

                              if (endM <= startM) {
                                _message(
                                  'End time must be later than start time.',
                                );
                                return;
                              }

                              setSheetState(() => saving = true);

                              try {
                                if (schedule == null) {
                                  await AdminService.addSchedule(
                                    roomId: roomId!,
                                    day: day!,
                                    fromTime: formatTime(start!),
                                    toTime: formatTime(end!),
                                  );
                                } else {
                                  await AdminService.updateSchedule(
                                    schedId: schedule['schedId'].toString(),
                                    roomId: roomId!,
                                    day: day!,
                                    fromTime: formatTime(start!),
                                    toTime: formatTime(end!),
                                  );
                                }

                                if (!mounted) return;

                                Navigator.pop(sheetContext);

                                setState(_refreshSchedules);

                                _message(
                                  schedule == null
                                      ? 'Schedule added successfully!'
                                      : 'Schedule updated successfully!',
                                );
                              } catch (e) {
                                setSheetState(() => saving = false);
                                _message(e.toString());
                              }
                            },
                      style: _buttonStyle(),
                      child: saving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              schedule == null ? '+ ADD ROOM' : 'SAVE CHANGES',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // SNACKBAR
  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: GoogleFonts.plusJakartaSans())),
    );
  }

  // REUSABLE CONTAINER
  Widget _container(double size, double radius, Color color, Widget child) =>
      Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: _box(radius, color),
        child: child,
      );

  // SCHEDULE INFO
  Widget _info(String label, IconData icon, String val, int flex) => Expanded(
    flex: flex,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF9CA3AF),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 13, color: const Color(0xFFF59E0B)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                val,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // BUTTON STYLE
  ButtonStyle _buttonStyle() => ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF222222),
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
  );

  // BOX DECORATION
  BoxDecoration _box(double r, Color c) => BoxDecoration(
    color: c,
    borderRadius: BorderRadius.circular(r),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.06),
        blurRadius: 8,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

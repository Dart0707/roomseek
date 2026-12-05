import 'package:flutter/material.dart';
import '../services/schedule_service.dart';
import '../services/reservation_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ScheduleScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const ScheduleScreen({super.key, required this.user});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  Future<List<dynamic>>? availability;
  final TextEditingController _reasonController = TextEditingController();
  bool _isSubmitting = false;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();

  DateTime? _selectedDate;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  // Select date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final year = picked.year.toString();

      setState(() {
        _selectedDate = picked;
        _dateController.text = '$day/$month/$year';
        availability = null;
      });
    }
  }

  // Select time
  Future<void> _selectTime(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null && context.mounted) {
      setState(() {
        controller.text = _formatTime(picked);
        availability = null;
      });
    }
  }

  // Wide Search: convert "8:00 AM" / "01:00 PM" to minutes since midnight
  int? _toMinutes(String time) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(time.trim());
    if (match == null) return null;

    var hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    final period = match.group(3)!.toUpperCase();

    if (hours < 1 || hours > 12 || minutes > 59) return null;
    if (period == 'PM' && hours != 12) hours += 12;
    if (period == 'AM' && hours == 12) hours = 0;

    return hours * 60 + minutes;
  }

  // Wide Search: always format as "h:mm AM/PM" (the server only accepts this format)
  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  // Check room availability

  void _checkAvailability() {
    if (_selectedDate == null ||
        _startTimeController.text.isEmpty ||
        _endTimeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date, start time, and end time.'),
        ),
      );
      return;
    }

    // Convert time strings to minutes
    int toMinutes(String time) {
      final parsed = DateFormat('hh:mm a').parseStrict(time);
      return parsed.hour * 60 + parsed.minute;
    }

    final start = toMinutes(_startTimeController.text);
    final end = toMinutes(_endTimeController.text);

    // Validate time range
    if (start >= end) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be later than start time.'),
        ),
      );
      return;
    }

    // Prevent searching for past dates
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = DateUtils.dateOnly(_selectedDate!);

    if (selectedDate.isBefore(today)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select today or a future date.')),
      );
      return;
    }

    setState(() {
      availability = ScheduleService.getRoomAvailability(
        fromTime: _startTimeController.text,
        toTime: _endTimeController.text,
        date: _selectedDate!.toIso8601String().split('T').first,
      );
    });
  }

  //Wide Seach Modified

  Future<void> _submitReservation(
    String roomId,
    String fromTime,
    String toTime,
  ) async {
    final reason = _reasonController.text.trim();

    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide a reason for your reservation.'),
        ),
      );
      return;
    }

    final idNum = widget.user['idNum']?.toString();

    if (idNum == null || idNum.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to identify your student account.'),
        ),
      );
      return;
    }

    if (_selectedDate == null) return;

    setState(() => _isSubmitting = true);

    try {
      await ReservationService.createReservation(
        roomId: roomId,
        idNum: idNum,
        date: _selectedDate!.toIso8601String().split('T').first,
        //Wide Search modification
        fromTime: fromTime,
        toTime: toTime,
        reason: reason,
      );

      if (!mounted) return;

      Navigator.pop(context);

      _reasonController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservation request submitted! Pending approval.'),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        availability = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 13, 13, 19),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RoomSeek',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      color: Colors.white,
                    ),
                  ),
                  const Icon(
                    Icons.meeting_room_rounded,
                    size: 30,
                    color: Color.fromRGBO(255, 193, 7, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text(
              'List of Rooms',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: const Color(0xFF111827),
              ),
            ),
          ),

          // COLLAPSIBLE FILTER DROPDOWN
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: true,
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                childrenPadding: const EdgeInsets.only(bottom: 20),
                iconColor: const Color(0xFF111827),
                collapsedIconColor: const Color(0xFF6B7280),
                title: Text(
                  'Filter Availability',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: const Color(0xFF111827),
                  ),
                ),
                children: [
                  // DATE
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          onTap: () => _selectDate(context),
                          decoration: InputDecoration(
                            hintText: 'DD/MM/YYYY',
                            hintStyle: const TextStyle(
                              color: Color(0xFF6B7280),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              color: Color(0xFF6B7280),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFD1D5DB),
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // START AND END TIME
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Start Time',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _startTimeController,
                                readOnly: true,
                                onTap: () =>
                                    _selectTime(context, _startTimeController),
                                decoration: InputDecoration(
                                  hintText: '10:00 AM',
                                  filled: true,
                                  fillColor: Colors.white,
                                  suffixIcon: const Icon(
                                    Icons.access_time,
                                    color: Color(0xFF6B7280),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD1D5DB),
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'End Time',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _endTimeController,
                                readOnly: true,
                                onTap: () =>
                                    _selectTime(context, _endTimeController),
                                decoration: InputDecoration(
                                  hintText: '11:00 AM',
                                  filled: true,
                                  fillColor: Colors.white,
                                  suffixIcon: const Icon(
                                    Icons.access_time,
                                    color: Color(0xFF6B7280),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD1D5DB),
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // CHECK AVAILABILITY BUTTON
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _checkAvailability,
                        icon: const Icon(Icons.search),
                        label: const Text(
                          'Check Availability',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // SEARCH
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search room number...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Available Rooms',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ROOM LIST
          Expanded(
            child: availability == null
                ? const Center(
                    child: Text(
                      'Select a date and time to check room availability.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                    ),
                  )
                : FutureBuilder<List<dynamic>>(
                    future: availability,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final allRooms = snapshot.data ?? [];

                      debugPrint(
                        '========== ROOM AVAILABILITY DEBUG ==========',
                      );
                      debugPrint('ALL ROOMS: $allRooms');

                      debugPrint(
                        'AVAILABLE ROOMS: ${allRooms.where((room) => room['isOccupied'] == false).toList()}',
                      );

                      debugPrint(
                        '=============================================',
                      );

                      // Only display available rooms
                      final availableRooms = allRooms.where((room) {
                        return room['isOccupied'] == false;
                      }).toList();

                      // Apply search filter
                      final filteredRooms = availableRooms.where((room) {
                        final roomNumber = (room['roomNumber'] ?? '')
                            .toString()
                            .toLowerCase();

                        return roomNumber.contains(_searchQuery);
                      }).toList();

                      if (filteredRooms.isEmpty) {
                        return const Center(
                          child: Text(
                            'No available rooms found.',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                        itemCount: filteredRooms.length,
                        itemBuilder: (context, index) {
                          final room = filteredRooms[index];

                          final roomText = (room['roomNumber'] ?? 'N/A')
                              .toString();

                          final dayText = _selectedDate == null
                              ? 'N/A'
                              : [
                                  'MON',
                                  'TUE',
                                  'WED',
                                  'THU',
                                  'FRI',
                                  'SAT',
                                  'SUN',
                                ][_selectedDate!.weekday - 1];

                          return GestureDetector(
                            onTap: () => _showRoomDetails(
                              Map<String, dynamic>.from(room),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // ROOM NUMBER
                                  Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF6E4),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      roomText,
                                      style: const TextStyle(
                                        color: Color(0xFF111827),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // ROOM DETAILS
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 4,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildInfoColumn(
                                                label: 'DAY',
                                                icon: Icons
                                                    .calendar_today_outlined,
                                                value: dayText,
                                              ),
                                            ),
                                            Expanded(
                                              child: _buildInfoColumn(
                                                label: 'START',
                                                icon: Icons.access_time,
                                                // Wide Search Modified
                                                value:
                                                    (room['fromTime'] ??
                                                            _startTimeController
                                                                .text)
                                                        .toString(),
                                              ),
                                            ),
                                            Expanded(
                                              child: _buildInfoColumn(
                                                label: 'END',
                                                icon: Icons.access_time,
                                                // Wide Search Modified
                                                value:
                                                    (room['toTime'] ??
                                                            _endTimeController
                                                                .text)
                                                        .toString(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Room details bottom sheet
  void _showRoomDetails(Map<String, dynamic> room) {
    final roomSchedules = room['schedules'] as List<dynamic>? ?? [];

    // Wide Search: booking time, starts as the full slot and can be edited
    final slotFrom = (room['fromTime'] ?? _startTimeController.text).toString();
    final slotTo = (room['toTime'] ?? _endTimeController.text).toString();
    String bookFrom = slotFrom;
    String bookTo = slotTo;
    String? timeError;

    _reasonController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Room Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF6E4),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${room['roomNumber'] ?? 'N/A'}',
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${room['building'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Floor ${room['floor'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Checked Time',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildDetailRow(
                      Icons.calendar_today_outlined,
                      'Date',
                      _dateController.text,
                    ),

                    const SizedBox(height: 12),

                    // Wide Search: editable booking start time
                    InkWell(
                      onTap: () async {
                        final current = _toMinutes(bookFrom);
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: current == null
                              ? TimeOfDay.now()
                              : TimeOfDay(
                                  hour: current ~/ 60,
                                  minute: current % 60,
                                ),
                        );
                        if (picked != null && context.mounted) {
                          setSheetState(() {
                            bookFrom = _formatTime(picked);
                            timeError = null;
                          });
                        }
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildDetailRow(
                              Icons.access_time,
                              'Start Time',
                              bookFrom,
                            ),
                          ),
                          const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: Color(0xFF6B7280),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Wide Search: editable booking end time
                    InkWell(
                      onTap: () async {
                        final current = _toMinutes(bookTo);
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: current == null
                              ? TimeOfDay.now()
                              : TimeOfDay(
                                  hour: current ~/ 60,
                                  minute: current % 60,
                                ),
                        );
                        if (picked != null && context.mounted) {
                          setSheetState(() {
                            bookTo = _formatTime(picked);
                            timeError = null;
                          });
                        }
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildDetailRow(
                              Icons.access_time,
                              'End Time',
                              bookTo,
                            ),
                          ),
                          const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: Color(0xFF6B7280),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Available slot: $slotFrom - $slotTo',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 13,
                      ),
                    ),

                    if (timeError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        timeError ?? '',
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],

                    const SizedBox(height: 24),

                    const Text(
                      'Reason for Reservation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Why do you need this room?',
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD1D5DB),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSubmitting
                                ? null
                                : () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF374151),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSubmitting
                                ? null
                                : () async {
                                    final roomId = room['roomId']?.toString();

                                    if (roomId == null || roomId.isEmpty) {
                                      ScaffoldMessenger.of(
                                        this.context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Room ID is missing.'),
                                        ),
                                      );
                                      return;
                                    }

                                    // Wide Search: check the edited time before booking
                                    final start = _toMinutes(bookFrom);
                                    final end = _toMinutes(bookTo);
                                    final slotStart = _toMinutes(slotFrom);
                                    final slotEnd = _toMinutes(slotTo);

                                    String? error;
                                    if (start == null || end == null) {
                                      error =
                                          'Please choose a valid start and end time.';
                                    } else if (start >= end) {
                                      error =
                                          'End time must be after the start time.';
                                    } else if (slotStart != null &&
                                        slotEnd != null &&
                                        (start < slotStart || end > slotEnd)) {
                                      error =
                                          'Please stay within $slotFrom - $slotTo.';
                                    }

                                    setSheetState(() => timeError = error);
                                    if (error != null) return;

                                    await _submitReservation(
                                      roomId,
                                      bookFrom,
                                      bookTo,
                                    );

                                    if (mounted) {
                                      setSheetState(() {});
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Reserve',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF59E0B), size: 20),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoColumn({
    required String label,
    required IconData icon,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9CA3AF),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 13, color: const Color(0xFFF59E0B)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

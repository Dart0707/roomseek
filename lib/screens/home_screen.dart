// MAKE SURE TO CONNECT THIS INTO THE DASHBOARD SCREEN AND THE NAVIGATION BAR
// ^  haven't done ts yet, please do once i've completed the details part   ^
import 'dart:js_interop';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../services/reservation_service.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // constants for home screen
  final List<BoxShadow> _shadows = [
    BoxShadow(
      blurRadius: 8,
      color: Color.fromARGB(255, 200, 200, 200),
      spreadRadius: 0,
    ),
  ];
  final Color _yellow = Color(0xFFFFC107);

  dynamic _rooms = [];
  final TextEditingController _searchBarTEC = TextEditingController();
  String _username = "";

  // pass here the UID once the user has logged in
  @override
  void initState() {
    super.initState();
    print("\n\ncall init state\n\n");
    _username = widget.user['name'].toString();
    _fetchRooms();
  }

  // populates the list map with all reserved rooms of the user regardless of the status
  // IMPORTANT! update the entire method since this only generates test data
  // Sort by (optional?):
  // 1. Status (Approved -> Pending -> Denied)
  // 2. Date and time (Prioritize ones closer to current date, then sort by time)
  // 3. Room Number
  Future<void> _fetchRooms() async {
    _rooms.clear();

    _rooms = await ReservationService.getUserReservations(
      idNum: widget.user['idNum'].toString(),
    );

    _rooms.sort((a, b) {
      const priority = {'PENDING': 0, 'APPROVED': 1, 'REJECTED': 2};

      final priorityA = priority[a['status']] ?? 4;
      final priorityB = priority[b['status']] ?? 4;

      return priorityA.compareTo(priorityB);
    });

    if (mounted) {
      setState(() {});
    }
  }

  // complete the method on how to filter the view by room number
  void filter() {
    setState(() {});
  }

  // remove the room reservation from the list and database upon deletion
  // currently, the method removes the room from the list, but not from the database
  Future<void> _removeFromList(int index) async {
    if (_rooms.isA(List)) {
      _rooms.removeAt(index);
    }
    _fetchRooms();
  }

  // generates the status widget. please edit the case values when necessary to match
  // the ones returned by the database when linked to back-end
  Container _status(String status) {
    Color bg, fg;
    switch (status) {
      case "APPROVED":
        bg = Color(0xFFE6F8EB);
        fg = Color(0xFF2A884A);
        break;
      case "PENDING":
        bg = Color(0xFFF8F7E6);
        fg = Color(0xFFFFC107);
        break;
      case "REJECTED":
        bg = Color(0xFFFFE3E3);
        fg = Color(0xFFE20000);
        break;
      default:
        return Container(); // return nothing if invalid status
    }

    return Container(
      width: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: bg,
      ),
      child: Text(
        status,
        style: GoogleFonts.plusJakartaSans(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // creates the individual room widget
  GestureDetector _createRoom(int index) {
    return GestureDetector(
      onTap: () => _showRoom(index),
      child: Container(
        padding: EdgeInsets.all(15),
        margin: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: _shadows,
        ),
        child: Row(
          children: [
            // room number
            Container(
              margin: EdgeInsets.only(right: 10),
              height: 80,
              width: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(0xFFFFF7E1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _rooms[index]['roomInfo']['roomNumber'].toString(),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                ),
              ),
            ),

            // details
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // first row: status
                  _status(_rooms[index]['status'].toString()),

                  SizedBox(height: 15),

                  // second row: texts
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          "DATE",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color.fromARGB(255, 175, 175, 175),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          "START",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color.fromARGB(255, 175, 175, 175),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          "END",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color.fromARGB(255, 175, 175, 175),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // third row: details
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: _yellow,
                            ),
                            Text(
                              DateFormat(
                                "MM/dd",
                              ).format(DateTime.parse(_rooms[index]['date'])),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            Icon(Icons.schedule, size: 12, color: _yellow),
                            Text(
                              _rooms[index]['fromTime'].toString(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            Icon(Icons.schedule, size: 12, color: _yellow),
                            Text(
                              _rooms[index]['toTime'].toString(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
  }

  // details page
  void _showRoom(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        snap: true,
        initialChildSize: 1,
        minChildSize: 0.1,
        maxChildSize: 1,
        snapSizes: [0.5, 1],
        builder: (context, scrollController) => Container(
          padding: EdgeInsets.all(20),
          alignment: Alignment.topCenter,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // drag bar
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),

              // header
              Row(
                spacing: 20,
                children: [
                  Text(
                    "Room ${_rooms[index]['roomInfo']['roomNumber'].toString()}",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                    ),
                  ),
                  _status(_rooms[index]['status'].toString()),
                ],
              ),

              // short details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Date",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: _yellow,
                          ),
                          Text(
                            DateFormat(
                              "MM/dd/yyyy",
                            ).format(DateTime.parse(_rooms[index]['date'])),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // start time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Start Time",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(Icons.schedule, size: 16, color: _yellow),
                          Text(
                            _rooms[index]['fromTime'].toString(),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // end time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "End Time",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(Icons.schedule, size: 16, color: _yellow),
                          Text(
                            _rooms[index]['toTime'].toString(),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // reason
              Text(
                "Reason",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    _rooms[index]['reason'].toString(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Color.fromARGB(255, 150, 150, 150),
                    ),
                  ),
                ),
              ),

              _rooms[index]['status'].toString() == "REJECTED"
                  ? Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF1E1E1E),
                            ),
                            child: Text(
                              "REMOVE FROM YOUR RESERVATIONS",
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            onPressed: () => _removeFromList(index),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PAGE TITLE
            Text(
              'Welcome, $_username!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: const Color(0xFF111827),
              ),
            ),

            const SizedBox(height: 24),

            // search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _shadows,
                ),
                child: TextSelectionTheme(
                  data: const TextSelectionThemeData(
                    selectionColor: Color.fromARGB(255, 200, 200, 200),
                  ),
                  child: TextField(
                    controller: _searchBarTEC,
                    style: GoogleFonts.plusJakartaSans(),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hoverColor: Colors.white,
                      hintText: 'Enter a room number...',
                      hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 175, 175, 175),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                    ),
                    cursorColor: Colors.black,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => filter(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // "Your Reserved Rooms"
            Text(
              'Your Reserved Rooms (${_rooms.length})',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: const Color(0xFF111827),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchRooms,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _rooms.length,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemBuilder: (context, index) => _createRoom(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// MAKE SURE TO CONNECT THIS INTO THE DASHBOARD SCREEN AND THE NAVIGATION BAR
// ^  haven't done ts yet, please do once i've completed the details part   ^
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../services/reservation_service.dart';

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
    _rooms = await ReservationService.getUserReservations(
      idNum: widget.user['idNum'].toString(),
    );

    _rooms.clear(); //initialize

    /*
    for (final reservation in reservations) {
      _rooms.add({
        "RoomNumber": reservation['roomInfo']['roomNumber'],
        "Status": reservation['status'],
        "Date": DateTime.parse(reservation['date']),
        "Start": reservation['fromTime'],
        "End": reservation['toTime'],
      });
    }
    */

    _rooms.sort((a, b) {
      const priority = {
        'PENDING': 0,
        'APPROVED': 1,
        'REJECTED': 2,
      };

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
        style: TextStyle(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }

  // creates the individual room widget
  GestureDetector _createRoom(int index) {
    return GestureDetector(
      onTap: () {},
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
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26),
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
                          style: TextStyle(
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
                          style: TextStyle(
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
                          style: TextStyle(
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
                              DateFormat("MM/dd").format(DateTime.parse(_rooms[index]['date'])),
                              style: TextStyle(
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
                              style: TextStyle(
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
                              style: TextStyle(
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
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
          ),
          child: Column(spacing: 10, crossAxisAlignment: CrossAxisAlignment.start, children: [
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
              Row(spacing: 20, children: [
                Text(
                  "Room 2007",
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 30),
                ),
                _status("REJECTED")
              ],),

              // short details
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                // date
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    "Date",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20
                    ),
                  ),
                  Row(spacing: 5, children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: _yellow,
                    ),
                    Text(
                      "11/26/2026",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color.fromARGB(255, 150, 150, 150)
                      ),
                    ),
                  ],)
                ],),

                // start time
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    "Start Time",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20
                    ),
                  ),
                  Row(spacing: 5, children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: _yellow,
                    ),
                    Text(
                      "9:00 AM",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color.fromARGB(255, 150, 150, 150)
                      ),
                    ),
                  ],)
                ],),

                // end time
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    "End Time",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20
                    ),
                  ),
                  Row(spacing: 5, children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: _yellow,
                    ),
                    Text(
                      "10:00 AM",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color.fromARGB(255, 150, 150, 150)
                      ),
                    ),
                  ],)
                ],),
              ],),

              // reason
              Text(
                "Reason",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20
                ),
              ),
              Expanded(child: SingleChildScrollView(child: Text(
                """Connection terminated. I am sorry to interrupt you [Aston Machan]. If you still even remember that name. But I’m afraid you’ve been misinformed. You are not here to receive a gift, nor have you been called here but the individual you assume. Although, you have indeed been called. You have all been called here. Into a labyrinth of sound and smells, misdirection and misfortune. A labyrinth with no exit; a maze with no prize.
You don’t even realize that you are trapped. Your lust for blood has driven you in endless circles, chasing the cries of children and some unseen chamber always seeming so near… yet somehow out of reach. But you will never find them. None of you will. This is where your story ends.
And to you, my brave volunteer, who somehow found this job listing not intended for you. Although there was a way out planned for you, I have a feeling that’s… not what you want. I have a feeling that you are… right where you want to be.  
I am remaining as well. I am nearby. This place will not be remembered, and the memory of everything that started this will finally fade away, as the agony of every tragedy should. And to you monsters trapped in the corridors- be still, and give up your spirits. They don’t belong to you. 
For most of you, I believe there is peace, and perhaps more waiting for you after the smoke clears. Although for one of you, the darkest pit of hell has opened to swallow you whole… so don’t keep the devil waiting, old friend. 
My daughter, if you can hear me, I knew you would return as well. It’s in your nature to protect the innocent. I’m sorry that on that day, the day you were shut out and left to die, no one was there to lift you up into their arms the way you lifted others into yours. And then, what became of you? I should’ve known you wouldn’t be content to disappear. Not my daughter.
I couldn’t save you then, so let me save you now. It is time to rest. For you, and for those you have carried in your arms. This ends for all of us. 
End communication.""",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Color.fromARGB(255, 150, 150, 150)
                ),
              ),),),

              Row(children: [Expanded(child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E1E1E)),
                child: Text(
                  "REMOVE FROM YOUR RESERVATIONS",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white
                  ),
                ),
                onPressed: () => ()
              ))],)
            ],
          ),
        )
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    // if there is a separate stack (not the one used for named navigation), remove scaffold
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOP HEADER
              Row(
                children: [
                  const SizedBox(width: 20),
                  const Text(
                    'RoomSeek',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18),

              // PAGE TITLE
              Text(
                'Welcome, $_username!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),

              SizedBox(height: 24),

              // search bar
              Container(
                decoration: BoxDecoration(boxShadow: _shadows),
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    selectionColor: Color.fromARGB(255, 200, 200, 200),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hoverColor: Colors.white,
                      hintText: 'Enter a room number...',
                      hintStyle: TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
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

              SizedBox(height: 15),

              // "Your Reserved Rooms"
              Text(
                "Your Reserved Rooms (${_rooms.length})",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),

              SizedBox(height: 15),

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
      ),
    );
  }
}

import 'package:flutter/material.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key, this.teacherName = 'Teacher'});

  final String teacherName;

  @override
  State<TeacherDashboardScreen> createState() =>
      _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState
    extends State<TeacherDashboardScreen> {

  int selectedIndex = 0;

  final Color primaryColor = const Color(0xFF1769E0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(child: _buildDashboard()),

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // ============================================================
  // DASHBOARD
  // ============================================================

  Widget _buildDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),

      padding: const EdgeInsets.fromLTRB(
        18,
        15,
        18,
        20,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ======================================================
          // HEADER
          // NO MENU BUTTON HERE
          // ======================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: const Text(
                  'Classora',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),
              ),

              // =================================================
              // NOTIFICATION + PROFILE
              // =================================================

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Notification
                  Stack(
                    children: [

                      const Padding(
                        padding: EdgeInsets.zero,
                        child: Icon(
                          Icons
                              .notifications_none_rounded,
                          size: 25,
                          color: Color(0xFF263143),
                        ),
                      ),

                      Positioned(
                        right: 0,
                        top: 1,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration:
                              const BoxDecoration(
                            color: Colors.red,
                            shape:
                                BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 12),

                  // Profile image
                  Container(
                    width: 54,
                    height: 54,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset:
                              const Offset(0, 2),
                        ),
                      ],
                    ),

                    child: const CircleAvatar(
                      backgroundColor:
                          Color(0xFFE4ECF8),

                      child: Icon(
                        Icons.person,
                          size: 32,
                        color:
                            Color(0xFF6B7C93),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 27),

          const Text(
            'Good Morning,',
            style: TextStyle(
              fontSize: 21,
              color: Color(0xFF687386),
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            widget.teacherName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 20),

          // ======================================================
          // DATE
          // ======================================================

          _buildDateCard(),

          const SizedBox(height: 11),

          // ======================================================
          // STATISTICS
          // ======================================================

          Row(
            children: [

              Expanded(
                child: _buildStatCard(
                  icon: Icons
                      .check_circle_outline_rounded,
                  value: "4",
                  title: "My Classes",
                  iconColor:
                      const Color(0xFF4BA875),
                  background:
                      const Color(0xFFEFF9F3),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: _buildStatCard(
                  icon: Icons.groups_rounded,
                  value: "12",
                  title: "Total Students",
                  iconColor:
                      const Color(0xFF2878D9),
                  background:
                      const Color(0xFFEAF3FF),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: _buildStatCard(
                  icon: Icons
                      .description_outlined,
                  value: "3",
                  title: "Pending HW",
                  iconColor:
                      const Color(0xFFE15C61),
                  background:
                      const Color(0xFFFFF0F1),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: _buildStatCard(
                  icon: Icons
                      .access_time_rounded,
                  value: "0",
                  title: "Pending\nAttendance",
                  iconColor:
                      const Color(0xFFE3982D),
                  background:
                      const Color(0xFFFFF6E6),
                ),
              ),
            ],
          ),

          const SizedBox(height: 21),

          // ======================================================
          // TODAY'S SCHEDULE
          // ======================================================

          Row(
            children: [

              const Text(
                "Today's Schedule",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w800,
                  color: Color(0xFF172033),
                ),
              ),

              const Spacer(),

              GestureDetector(
                onTap: () {
                  // Navigate to timetable
                },

                child: Text(
                  "View All",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ======================================================
          // SCHEDULE ITEMS
          // ======================================================

          _buildScheduleItem(
            time: "08:00 - 08:45",
            className: "10-A",
            subject: "Mathematics",
            room: "Room 101",
          ),

          _buildScheduleItem(
            time: "08:45 - 09:30",
            className: "9-B",
            subject: "Mathematics",
            room: "Room 102",
          ),

          _buildScheduleItem(
            time: "10:30 - 11:15",
            className: "10-C",
            subject: "Mathematics",
            room: "Room 103",
          ),

          _buildScheduleItem(
            time: "12:00 - 12:45",
            className: "",
            subject: "Staff Meeting",
            room: "Staff Room",
            isMeeting: true,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DATE CARD
  // ============================================================

  Widget _buildDateCard() {

    return Container(
      height: 64,

      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(9),

        border: Border.all(
          color: const Color(0xFFE7ECF3),
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 40,
            height: 40,

            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius:
                  BorderRadius.circular(6),
            ),

            child: Icon(
              Icons.calendar_month_rounded,
              size: 22,
              color: primaryColor,
            ),
          ),

          const SizedBox(width: 9),

          const Text(
            "Mon, 16 Sep 2024",
            style: TextStyle(
              fontSize: 14,
              fontWeight:
                  FontWeight.w600,
              color: Color(0xFF394150),
            ),
          ),

          const Spacer(),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),

            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius:
                  BorderRadius.circular(6),
            ),

            child: Text(
              "Today",
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight:
                    FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STAT CARD
  // ============================================================

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String title,
    required Color iconColor,
    required Color background,
  }) {

    return Container(
      height: 108,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 3,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: background,
        borderRadius:
            BorderRadius.circular(8),
      ),

      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            size: 22,
            color: iconColor,
          ),

          const SizedBox(height: 2),

          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight:
                  FontWeight.w800,
              color: iconColor,
            ),
          ),

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,

            style: const TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight:
                  FontWeight.w600,
              color: Color(0xFF697181),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SCHEDULE ITEM
  // ============================================================

  Widget _buildScheduleItem({
    required String time,
    required String className,
    required String subject,
    required String room,
    bool isMeeting = false,
  }) {

    return Container(
      margin:
          const EdgeInsets.only(bottom: 6),

      height: 70,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(7),

        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),

      child: Row(
        children: [

          // TIME
          SizedBox(
            width: 67,

            child: Text(
              time,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF777F8C),
                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ),

          // CLASS
          if (isMeeting)
            Container(
              width: 38,
              height: 38,

              decoration: BoxDecoration(
                color:
                    const Color(0xFFF1F4F8),
                borderRadius:
                    BorderRadius.circular(5),
              ),

              child: const Icon(
                Icons
                    .calendar_month_outlined,
                size: 14,
                color:
                    Color(0xFF697687),
              ),
            )
          else
            Container(
              width: 40,
              height: 34,

              alignment: Alignment.center,

              decoration: BoxDecoration(
                color:
                    const Color(0xFFF1F4F8),
                borderRadius:
                    BorderRadius.circular(5),
              ),

              child: Text(
                className,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      Color(0xFF596474),
                ),
              ),
            ),

          const SizedBox(width: 8),

          // SUBJECT
          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  subject,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF263143),
                  ),
                ),

                const SizedBox(height: 1),

                Text(
                  room,
                  style: const TextStyle(
                    fontSize: 10,
                    color:
                        Color(0xFF89919E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget _buildBottomNavigation() {

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset:
                const Offset(0, -2),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: SizedBox(
          height: 58,

          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceAround,

            children: [

              _navItem(
                0,
                Icons.home_rounded,
                "Home",
              ),

              _navItem(
                1,
                Icons.menu_book_outlined,
                "Classes",
              ),

              _navItem(
                2,
                Icons.fact_check_outlined,
                "Attendance",
              ),

              _navItem(
                3,
                Icons.people_outline_rounded,
                "Students",
              ),

              _navItem(
                4,
                Icons.more_horiz_rounded,
                "More",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    String label,
  ) {

    final selected =
        selectedIndex == index;

    return GestureDetector(
      behavior:
          HitTestBehavior.opaque,

      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },

      child: SizedBox(
        width: 65,

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(
              icon,
              size: 19,

              color: selected
                  ? primaryColor
                  : const Color(0xFF7E8794),
            ),

            const SizedBox(height: 2),

            Text(
              label,
              style: TextStyle(
                fontSize: 7.5,
                fontWeight: selected
                    ? FontWeight.w700
                    : FontWeight.w500,

                color: selected
                    ? primaryColor
                    : const Color(0xFF7E8794),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
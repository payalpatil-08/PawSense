import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivityHistoryChartWidget extends StatefulWidget {
  const ActivityHistoryChartWidget({super.key});

  @override
  State<ActivityHistoryChartWidget> createState() =>
      _ActivityHistoryChartWidgetState();
}

class _ActivityHistoryChartWidgetState
    extends State<ActivityHistoryChartWidget> {
  final List<double> weeklySteps = [
    8400,
    10120,
    9200,
    11800,
    10800,
    12500,
    9600,
  ];

  final List<String> days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  int _selectedIndex = 5;

  @override
  Widget build(BuildContext context) {
    final double selectedSteps =
    weeklySteps[_selectedIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF0ECE1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --------------------------------------------------
          // HEADER
          // --------------------------------------------------
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '7-DAY OVERVIEW',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFA0988E),
                  letterSpacing: 1.1,
                ),
              ),

              Row(
                children: [
                  Text(
                    'Full history',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF8C7B6B),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF8C7B6B),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 4),

          // --------------------------------------------------
          // TITLE
          // --------------------------------------------------
          Text(
            'Activity History',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2C221E),
            ),
          ),

          const SizedBox(height: 8),

          // --------------------------------------------------
          // SELECTED VALUE
          // --------------------------------------------------
          Row(
            children: [
              Text(
                '${selectedSteps.toInt()} steps',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF4B362C),
                ),
              ),

              const SizedBox(width: 8),

              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1E4),
                  borderRadius:
                  BorderRadius.circular(20),
                ),
                child: Text(
                  days[_selectedIndex],
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF5E8559),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // --------------------------------------------------
          // BAR CHART
          // --------------------------------------------------
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: 14000,
                minY: 0,

                // ------------------------------------------------
                // GRID
                // ------------------------------------------------
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 3500,
                  getDrawingHorizontalLine: (value) {
                    return const FlLine(
                      color: Color(0xFFE2DCD0),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    );
                  },
                ),

                // ------------------------------------------------
                // AXIS
                // ------------------------------------------------
                titlesData: FlTitlesData(
                  topTitles:
                  const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),

                  rightTitles:
                  const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),

                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 3500,
                      reservedSize: 48,
                      getTitlesWidget:
                          (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color:
                            const Color(
                              0xFF9E9488,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget:
                          (value, meta) {
                        final int index =
                        value.toInt();

                        if (index < 0 ||
                            index >=
                                days.length) {
                          return const SizedBox
                              .shrink();
                        }

                        return Padding(
                          padding:
                          const EdgeInsets
                              .only(
                            top: 8,
                          ),
                          child: Text(
                            days[index],
                            style:
                            GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight:
                              index ==
                                  _selectedIndex
                                  ? FontWeight
                                  .w700
                                  : FontWeight
                                  .w400,
                              color:
                              index ==
                                  _selectedIndex
                                  ? const Color(
                                0xFF4B362C,
                              )
                                  : const Color(
                                0xFF9E9488,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ------------------------------------------------
                // BORDER
                // ------------------------------------------------
                borderData:
                FlBorderData(
                  show: false,
                ),

                // ------------------------------------------------
                // TOUCH
                // ------------------------------------------------
                barTouchData:
                BarTouchData(
                  enabled: true,

                  handleBuiltInTouches:
                  true,

                  touchCallback:
                      (
                      FlTouchEvent event,
                      BarTouchResponse?
                      response,
                      ) {
                    if (response == null) {
                      return;
                    }

                    final BarTouchedSpot?
                    touchedSpot =
                        response
                            .spot;

                    if (touchedSpot ==
                        null) {
                      return;
                    }

                    final int index =
                        touchedSpot
                            .touchedBarGroup
                            .x;

                    if (index < 0 ||
                        index >=
                            weeklySteps
                                .length) {
                      return;
                    }

                    // Update immediately
                    // on a single click/tap.
                    if (event
                    is FlTapUpEvent ||
                        event
                        is FlLongPressStart) {
                      setState(() {
                        _selectedIndex =
                            index;
                      });
                    }
                  },

                  touchTooltipData:
                  BarTouchTooltipData(
                    getTooltipColor:
                        (group) {
                      return const Color(
                        0xFF2C221E,
                      );
                    },

                    getTooltipItem:
                        (
                        group,
                        groupIndex,
                        rod,
                        rodIndex,
                        ) {
                      return BarTooltipItem(
                        '${days[groupIndex]}\n'
                            '${rod.toY.toInt()} steps',
                        GoogleFonts.inter(
                          color:
                          Colors.white,
                          fontSize: 12,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),

                // ------------------------------------------------
                // BARS
                // ------------------------------------------------
                barGroups:
                List.generate(
                  weeklySteps.length,
                      (index) {
                    final bool selected =
                        index ==
                            _selectedIndex;

                    return BarChartGroupData(
                      x: index,

                      barRods: [
                        BarChartRodData(
                          toY:
                          weeklySteps[
                          index],

                          color: selected
                              ? const Color(
                            0xFF4B362C,
                          )
                              : const Color(
                            0xFFB88652,
                          ),

                          width: 28,

                          borderRadius:
                          const BorderRadius
                              .vertical(
                            top: Radius
                                .circular(8),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // --------------------------------------------------
          // HELPER TEXT
          // --------------------------------------------------
          Center(
            child: Text(
              'Tap a bar to view steps',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: const Color(0xFFA0988E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
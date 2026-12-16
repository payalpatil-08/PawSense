import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeartRateChartWidget extends StatefulWidget {
  const HeartRateChartWidget({super.key});

  @override
  State<HeartRateChartWidget> createState() =>
      _HeartRateChartWidgetState();
}

class _HeartRateChartWidgetState
    extends State<HeartRateChartWidget> {
  // ============================================================
  // HEART RATE DATA
  // ============================================================

  final List<FlSpot> spots = const [
    FlSpot(6, 72),
    FlSpot(8, 76),
    FlSpot(10, 81),
    FlSpot(12, 79),
    FlSpot(14, 88),
    FlSpot(16, 84),
    FlSpot(18, 78),
    FlSpot(20, 74),
  ];

  // ============================================================
  // SELECTED POINT
  // ============================================================

  int _selectedIndex = 2;

  // ============================================================
  // GET SELECTED SPOT
  // ============================================================

  FlSpot get _selectedSpot {
    if (_selectedIndex < 0 ||
        _selectedIndex >= spots.length) {
      return spots[0];
    }

    return spots[_selectedIndex];
  }

  // ============================================================
  // SELECT POINT
  // ============================================================

  void _selectSpot(FlSpot spot) {
    int nearestIndex = 0;

    double smallestDistance =
        double.infinity;

    for (int i = 0; i < spots.length; i++) {
      final double distance =
      (spots[i].x - spot.x).abs();

      if (distance < smallestDistance) {
        smallestDistance = distance;
        nearestIndex = i;
      }
    }

    if (_selectedIndex != nearestIndex) {
      setState(() {
        _selectedIndex = nearestIndex;
      });
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final FlSpot selectedSpot =
        _selectedSpot;

    final String selectedHour = selectedSpot.x
        .toInt()
        .toString()
        .padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F5),

        borderRadius:
        BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFF0ECE1),
        ),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          // ==================================================
          // HEADER
          // ==================================================

          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

            children: [
              Text(
                'HEALTH SIGNAL',

                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight:
                  FontWeight.w600,
                  color:
                  const Color(0xFFA0988E),
                  letterSpacing: 1.1,
                ),
              ),

              Row(
                children: [
                  Text(
                    'View details',

                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color:
                      const Color(0xFF8C7B6B),
                    ),
                  ),

                  const SizedBox(width: 2),

                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color:
                    Color(0xFF8C7B6B),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 4),

          // ==================================================
          // TITLE
          // ==================================================

          Text(
            'Heart Rate Today',

            style:
            GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight:
              FontWeight.bold,
              color:
              const Color(0xFF2C221E),
            ),
          ),

          const SizedBox(height: 12),

          // ==================================================
          // SELECTED HEART RATE
          // ==================================================

          Row(
            children: [
              Text(
                '${selectedSpot.y.toInt()}',

                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight:
                  FontWeight.bold,
                  color:
                  const Color(0xFF2C221E),
                ),
              ),

              const SizedBox(width: 6),

              Text(
                'bpm',

                style: GoogleFonts.inter(
                  fontSize: 12,
                  color:
                  const Color(0xFF8C7B6B),
                ),
              ),

              const SizedBox(width: 12),

              // Selected time
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration:
                BoxDecoration(
                  color:
                  const Color(0xFFE2EBD8),

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                child: Text(
                  '$selectedHour:00',

                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color:
                    const Color(0xFF4D6A38),
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Selected reading',

            style: GoogleFonts.inter(
              fontSize: 11,
              color:
              const Color(0xFFA0988E),
            ),
          ),

          const SizedBox(height: 20),

          // ==================================================
          // HEART RATE CHART
          // ==================================================

          SizedBox(
            height: 220,

            child: LineChart(
              LineChartData(
                minX: 6,
                maxX: 20,

                minY: 60,
                maxY: 100,

                // =================================================
                // GRID
                // =================================================

                gridData: FlGridData(
                  show: true,

                  drawVerticalLine:
                  false,

                  horizontalInterval:
                  10,

                  getDrawingHorizontalLine:
                      (value) {
                    return const FlLine(
                      color:
                      Color(0xFFE2DCD0),
                      strokeWidth: 1,
                      dashArray: [
                        4,
                        4
                      ],
                    );
                  },
                ),

                // =================================================
                // AXIS TITLES
                // =================================================

                titlesData:
                FlTitlesData(
                  // TOP
                  topTitles:
                  const AxisTitles(
                    sideTitles:
                    SideTitles(
                      showTitles: false,
                    ),
                  ),

                  // RIGHT
                  rightTitles:
                  const AxisTitles(
                    sideTitles:
                    SideTitles(
                      showTitles: false,
                    ),
                  ),

                  // LEFT
                  leftTitles:
                  AxisTitles(
                    sideTitles:
                    SideTitles(
                      showTitles: true,

                      interval: 10,

                      reservedSize: 35,

                      getTitlesWidget:
                          (value, meta) {
                        return Text(
                          value
                              .toInt()
                              .toString(),

                          style:
                          GoogleFonts
                              .inter(
                            fontSize: 12,
                            color:
                            const Color(
                              0xFF9E9488,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // BOTTOM
                  bottomTitles:
                  AxisTitles(
                    sideTitles:
                    SideTitles(
                      showTitles: true,

                      interval: 2,

                      reservedSize: 30,

                      getTitlesWidget:
                          (value, meta) {
                        final String hour =
                        value
                            .toInt()
                            .toString()
                            .padLeft(
                          2,
                          '0',
                        );

                        return Padding(
                          padding:
                          const EdgeInsets
                              .only(
                            top: 8,
                          ),

                          child: Text(
                            '$hour:00',

                            style:
                            GoogleFonts
                                .inter(
                              fontSize: 11,
                              color:
                              const Color(
                                0xFF9E9488,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // =================================================
                // BORDER
                // =================================================

                borderData:
                FlBorderData(
                  show: false,
                ),

                // =================================================
                // TOUCH
                // =================================================

                lineTouchData:
                LineTouchData(
                  enabled: true,

                  handleBuiltInTouches:
                  true,

                  // Makes the touch area easier
                  // to hit.
                  touchSpotThreshold: 40,

                  // ------------------------------------------------
                  // IMMEDIATE SELECTION
                  // ------------------------------------------------

                  touchCallback:
                      (
                      FlTouchEvent event,
                      LineTouchResponse?
                      response,
                      ) {
                    if (response == null) {
                      return;
                    }

                    final List<LineBarSpot>?
                    touchedSpots =
                        response.lineBarSpots;

                    if (touchedSpots ==
                        null ||
                        touchedSpots.isEmpty) {
                      return;
                    }

                    // The first touched
                    // point is the one
                    // we need.
                    final LineBarSpot
                    touchedSpot =
                        touchedSpots.first;

                    _selectSpot(
                      touchedSpot,
                    );
                  },

                  // ------------------------------------------------
                  // SELECTED POINT INDICATOR
                  // ------------------------------------------------

                  getTouchedSpotIndicator:
                      (
                      LineChartBarData
                      barData,
                      List<int>
                      spotIndexes,
                      ) {
                    return spotIndexes
                        .map(
                          (index) {
                        return TouchedSpotIndicatorData(
                          const FlLine(
                            color:
                            Color(
                              0xFF6B8E57,
                            ),
                            strokeWidth: 1,
                            dashArray: [
                              4,
                              4
                            ],
                          ),

                          FlDotData(
                            show: true,

                            getDotPainter:
                                (
                                spot,
                                percent,
                                barData,
                                index,
                                ) {
                              return FlDotCirclePainter(
                                radius: 7,

                                color:
                                const Color(
                                  0xFF4B362C,
                                ),

                                strokeWidth:
                                3,

                                strokeColor:
                                Colors.white,
                              );
                            },
                          ),
                        );
                      },
                    ).toList();
                  },

                  // =================================================
                  // TOOLTIP
                  // =================================================

                  touchTooltipData:
                  LineTouchTooltipData(
                    getTooltipColor:
                        (spot) {
                      return const Color(
                        0xFF2C221E,
                      );
                    },

                    getTooltipItems:
                        (touchedSpots) {
                      return touchedSpots
                          .map(
                            (spot) {
                          final String
                          hour =
                          spot.x
                              .toInt()
                              .toString()
                              .padLeft(
                            2,
                            '0',
                          );

                          return LineTooltipItem(
                            '$hour:00\n'
                                '${spot.y.toInt()} BPM',

                            GoogleFonts
                                .inter(
                              color:
                              Colors.white,

                              fontSize:
                              12,

                              fontWeight:
                              FontWeight
                                  .w600,
                            ),
                          );
                        },
                      ).toList();
                    },
                  ),
                ),

                // =================================================
                // LINE
                // =================================================

                lineBarsData: [
                  LineChartBarData(
                    spots: spots,

                    isCurved: true,

                    curveSmoothness:
                    0.35,

                    color:
                    const Color(
                      0xFF6B8E57,
                    ),

                    barWidth: 3.5,

                    isStrokeCapRound:
                    true,

                    // =================================================
                    // DATA POINTS
                    // =================================================

                    dotData: FlDotData(
                      show: true,

                      getDotPainter:
                          (
                          spot,
                          percent,
                          barData,
                          index,
                          ) {
                        final bool
                        selected =
                            index ==
                                _selectedIndex;

                        return FlDotCirclePainter(
                          radius: selected
                              ? 6
                              : 3,

                          color: selected
                              ? const Color(
                            0xFF4B362C,
                          )
                              : const Color(
                            0xFF6B8E57,
                          ),

                          strokeWidth:
                          selected
                              ? 3
                              : 2,

                          strokeColor:
                          Colors.white,
                        );
                      },
                    ),

                    // =================================================
                    // AREA BELOW LINE
                    // =================================================

                    belowBarData:
                    BarAreaData(
                      show: true,

                      gradient:
                      LinearGradient(
                        begin: Alignment
                            .topCenter,

                        end: Alignment
                            .bottomCenter,

                        colors: [
                          const Color(
                            0xFF6B8E57,
                          ).withOpacity(
                            0.25,
                          ),

                          const Color(
                            0xFF6B8E57,
                          ).withOpacity(
                            0.02,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ==================================================
          // HELPER TEXT
          // ==================================================

          Center(
            child: Text(
              'Tap a point to view heart rate',

              style: GoogleFonts.inter(
                fontSize: 11,
                color:
                const Color(0xFFA0988E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const int maxPoints = 100;

  final String selectedUser = "user123";
  String selectedSector = "home";

  final Color primaryBlue = const Color(0xFF2563EB);
  final Color darkBlue = const Color(0xFF1E3A8A);
  final Color bgColor = const Color(0xFFF8FAFC);

  DatabaseReference get ref =>
      FirebaseDatabase.instance.ref("graph/$selectedUser");

  DatabaseReference get configRef =>
      FirebaseDatabase.instance.ref("users/$selectedUser/config/selectedSite");

  double toDoubleValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bgColor,
      child: StreamBuilder<DatabaseEvent>(
        stream: configRef.onValue,
        builder: (context, configSnapshot) {
          if (configSnapshot.hasData &&
              configSnapshot.data!.snapshot.value != null) {
            selectedSector = configSnapshot.data!.snapshot.value.toString();
          }

          return StreamBuilder<DatabaseEvent>(
            stream: ref.limitToLast(maxPoints).onValue,
            builder: (context, snapshot) {
              if (!snapshot.hasData ||
                  snapshot.data!.snapshot.value == null) {
                return emptyState("Aucune donnée disponible");
              }

              final data = _parse(snapshot.data!.snapshot.value);

              if (data.isEmpty) {
                return emptyState("Aucune donnée pour ce secteur");
              }

              final stats = _stats(data);
              final peak = _peak(data);

              final maxValue = data
                  .map((e) => e.real > e.pred ? e.real : e.pred)
                  .reduce((a, b) => a > b ? a : b);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: statCard(
                            title: "Current",
                            value: stats.current,
                            icon: Icons.flash_on_outlined,
                            color: primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: statCard(
                            title: "Average",
                            value: stats.average,
                            icon: Icons.analytics_outlined,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    statCard(
                      title: "Peak",
                      value: peak.value,
                      icon: Icons.trending_up,
                      color: Colors.orange,
                      fullWidth: true,
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Prediction vs Real",
                            style: TextStyle(
                              color: darkBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              legend(primaryBlue, "Prediction"),
                              legend(Colors.green, "Real"),
                              legend(Colors.red, "Anomaly"),
                              legend(Colors.orange, "Energy Theft"),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 300,
                            child: LineChart(
                              LineChartData(
                                minY: 0,
                                maxY: maxValue <= 0 ? 1 : maxValue + 0.5,
                                backgroundColor: Colors.white,
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (v) => FlLine(
                                    color: Colors.grey.shade200,
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 42,
                                      interval: maxValue <= 1 ? 0.2 : null,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toStringAsFixed(1),
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 10,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      interval: data.length < 10 ? 1 : 10,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();

                                        if (index < 0 || index >= data.length) {
                                          return const SizedBox();
                                        }

                                        return Text(
                                          DateFormat("HH:mm")
                                              .format(data[index].date),
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 9,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(
                                  show: true,
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _spots(data, true),
                                    isCurved: true,
                                    barWidth: 3,
                                    color: primaryBlue,
                                    dotData: const FlDotData(show: false),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: primaryBlue.withOpacity(0.08),
                                    ),
                                  ),
                                  LineChartBarData(
                                    spots: _spots(data, false),
                                    isCurved: true,
                                    barWidth: 3,
                                    color: Colors.green,
                                    dotData: const FlDotData(show: false),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: Colors.green.withOpacity(0.08),
                                    ),
                                  ),
                                  LineChartBarData(
                                    spots: anomalySpots(data, maxValue),
                                    isCurved: false,
                                    barWidth: 0,
                                    color: Colors.red,
                                    dotData: FlDotData(
                                      show: true,
                                      getDotPainter:
                                          (spot, percent, barData, index) {
                                        return FlDotCirclePainter(
                                          radius: 6,
                                          color: Colors.red,
                                          strokeWidth: 2,
                                          strokeColor: Colors.white,
                                        );
                                      },
                                    ),
                                  ),
                                  LineChartBarData(
                                    spots: theftSpots(data, maxValue),
                                    isCurved: false,
                                    barWidth: 0,
                                    color: Colors.orange,
                                    dotData: FlDotData(
                                      show: true,
                                      getDotPainter:
                                          (spot, percent, barData, index) {
                                        return FlDotCirclePainter(
                                          radius: 7,
                                          color: Colors.orange,
                                          strokeWidth: 2,
                                          strokeColor: Colors.white,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Peak at ${DateFormat("HH:mm").format(peak.date)}",
                            style: TextStyle(
                              color: darkBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<_Point> _parse(dynamic raw) {
    List<_Point> list = [];

    if (raw is! Map) return list;

    raw.forEach((key, value) {
      try {
        if (value is! Map) return;

        final m = Map<String, dynamic>.from(value);

        if (m["sector"] != selectedSector) return;

        final real = toDoubleValue(m["y_real"]);
        final pred = toDoubleValue(m["y_pred"]);

        final date =
            DateTime.tryParse((m["x"] ?? "").toString()) ?? DateTime.now();

        final status = (m["status"] ?? "NORMAL").toString();
        final theftStatus = (m["theft_status"] ?? "NORMAL").toString();

        list.add(
          _Point(
            date: date,
            real: real,
            pred: pred,
            status: status,
            theftStatus: theftStatus,
          ),
        );
      } catch (_) {}
    });

    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  List<FlSpot> _spots(List<_Point> data, bool pred) {
    return List.generate(
      data.length,
          (i) => FlSpot(
        i.toDouble(),
        pred ? data[i].pred : data[i].real,
      ),
    );
  }

  List<FlSpot> anomalySpots(List<_Point> data, double maxY) {
    final List<FlSpot> spots = [];

    for (int i = 0; i < data.length; i++) {
      final isAnomaly = data[i].status == "ANOMALY";

      if (isAnomaly) {
        spots.add(
          FlSpot(
            i.toDouble(),
            data[i].real + (maxY * 0.03),
          ),
        );
      }
    }

    return spots;
  }

  List<FlSpot> theftSpots(List<_Point> data, double maxY) {
    final List<FlSpot> spots = [];

    for (int i = 0; i < data.length; i++) {
      final isTheft =
          data[i].theftStatus != "NORMAL" ||
              data[i].status.startsWith("THEFT");

      if (isTheft) {
        spots.add(
          FlSpot(
            i.toDouble(),
            data[i].real + (maxY * 0.06),
          ),
        );
      }
    }

    return spots;
  }

  _Stats _stats(List<_Point> data) {
    final current = data.last.real;
    final avg = data.fold<double>(0, (s, e) => s + e.real) / data.length;

    return _Stats(
      current: current.toStringAsFixed(2),
      average: avg.toStringAsFixed(2),
    );
  }

  _Peak _peak(List<_Point> data) {
    final p = data.reduce((a, b) => a.real > b.real ? a : b);

    return _Peak(
      value: p.real.toStringAsFixed(2),
      date: p.date,
    );
  }

  Widget statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: darkBlue,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget legend(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget emptyState(String text) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: cardDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insights_outlined, size: 60, color: primaryBlue),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkBlue,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point {
  final DateTime date;
  final double real;
  final double pred;
  final String status;
  final String theftStatus;

  _Point({
    required this.date,
    required this.real,
    required this.pred,
    required this.status,
    required this.theftStatus,
  });
}

class _Stats {
  final String current;
  final String average;

  _Stats({
    required this.current,
    required this.average,
  });
}

class _Peak {
  final String value;
  final DateTime date;

  _Peak({
    required this.value,
    required this.date,
  });
}
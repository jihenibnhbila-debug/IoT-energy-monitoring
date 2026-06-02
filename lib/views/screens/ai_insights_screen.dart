import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:firebase_database/firebase_database.dart';

class AIInsightsScreen extends StatefulWidget {
  const AIInsightsScreen({super.key});

  @override
  State<AIInsightsScreen> createState() => _AIInsightsScreenState();
}

class _AIInsightsScreenState extends State<AIInsightsScreen> {
  final String userId = "user123";

  final Color primaryBlue = const Color(0xFF2563EB);
  final Color darkBlue = const Color(0xFF1E3A8A);
  final Color softBlue = const Color(0xFFEFF6FF);
  final Color bgColor = const Color(0xFFF8FAFC);

  bool learningLoading = false;

  double toDoubleValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<void> updateLearningMode(bool value) async {
    setState(() => learningLoading = true);

    try {
      await FirebaseDatabase.instance
          .ref("users/$userId/config")
          .update({"learning": value});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur: impossible de modifier Learning Mode"),
        ),
      );
    }

    if (mounted) {
      setState(() => learningLoading = false);
    }
  }

  Widget _aiControl() {
    final ref = FirebaseDatabase.instance.ref();

    return _box(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeader(Icons.memory, "AI Control"),
          const SizedBox(height: 12),

          StreamBuilder<DatabaseEvent>(
            stream: ref.child("users/$userId/config/learning").onValue,
            builder: (context, snapshot) {
              bool value = false;

              if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                value = snapshot.data!.snapshot.value == true;
              }

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: value ? Colors.green.withOpacity(0.08) : softBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: value
                        ? Colors.green.withOpacity(0.35)
                        : primaryBlue.withOpacity(0.15),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                      value ? Colors.green.withOpacity(0.15) : softBlue,
                      child: Icon(
                        value ? Icons.school : Icons.school_outlined,
                        color: value ? Colors.green : primaryBlue,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Learning Mode",
                            style: TextStyle(
                              color: darkBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            value
                                ? "AI learning is active"
                                : "AI learning is disabled",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    learningLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Switch(
                      value: value,
                      activeColor: Colors.green,
                      onChanged: updateLearningMode,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _energyScore() {
    final ref = FirebaseDatabase.instance.ref();

    return StreamBuilder<DatabaseEvent>(
      stream: ref.child("prediction/$userId").onValue,
      builder: (context, snapshot) {
        double real = 0.0;
        double pred = 0.0;
        double score = 0.0;

        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          final data = Map<String, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );

          real = toDoubleValue(data["real"]);
          pred = toDoubleValue(data["prediction"]);

          if (real > 0) {
            final diff = (real - pred).abs();
            score = (1 / (1 + diff)).clamp(0.0, 1.0).toDouble();
          }
        }

        final Color color = score >= 0.75
            ? Colors.green
            : score >= 0.50
            ? Colors.orange
            : Colors.red;

        final String label = score >= 0.75
            ? "Good"
            : score >= 0.50
            ? "Medium"
            : "Low";

        return _box(
          child: Column(
            children: [
              sectionHeader(Icons.insights, "AI Performance"),
              const SizedBox(height: 14),
              CircularPercentIndicator(
                radius: 62,
                lineWidth: 10,
                percent: score,
                animation: true,
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: color,
                backgroundColor: color.withOpacity(0.12),
                center: Text(
                  "${(score * 100).toStringAsFixed(0)}%",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              infoRow(
                "Real",
                "${real.toStringAsFixed(2)} kWh",
                Icons.bolt,
                Colors.green,
              ),
              infoRow(
                "Prediction",
                "${pred.toStringAsFixed(2)} kWh",
                Icons.auto_graph,
                primaryBlue,
              ),
              infoRow(
                "Difference",
                "${(real - pred).abs().toStringAsFixed(2)}",
                Icons.compare_arrows,
                color,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _insights() {
    final ref = FirebaseDatabase.instance.ref();

    return StreamBuilder<DatabaseEvent>(
      stream: ref.child("prediction/$userId").onValue,
      builder: (context, snapshot) {
        final List<Widget> list = [];

        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          final data = Map<String, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );

          final real = toDoubleValue(data["real"]);
          final pred = toDoubleValue(data["prediction"]);

          if (real > 0) {
            final diff = (real - pred).abs();
            final error = diff / (real + 1e-6);

            if (error > 0.30) {
              list.add(insightCard(
                "Anomaly",
                "Consommation anormale détectée",
                Icons.warning_amber_rounded,
                Colors.red,
              ));
            } else if (real > pred * 1.15) {
              list.add(insightCard(
                "High Usage",
                "Consommation supérieure à la normale",
                Icons.flash_on,
                Colors.orange,
              ));
            } else if (error < 0.15 && real <= pred) {
              list.add(insightCard(
                "Efficient",
                "Bonne performance énergétique",
                Icons.check_circle_outline,
                Colors.green,
              ));
            } else {
              list.add(insightCard(
                "Stable",
                "Consommation normale",
                Icons.verified_outlined,
                Colors.blue,
              ));
            }
          }
        }

        if (list.isEmpty) {
          list.add(insightCard(
            "No Data",
            "Aucune donnée disponible",
            Icons.info_outline,
            Colors.grey,
          ));
        }

        return Column(children: list);
      },
    );
  }

  Widget sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: softBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryBlue),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget infoRow(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget insightCard(
      String title,
      String desc,
      IconData icon,
      Color color,
      ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: darkBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  softWrap: true,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _box({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: child,
    );
  }

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bgColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _aiControl(),
          const SizedBox(height: 12),
          _energyScore(),
          const SizedBox(height: 12),
          sectionHeader(Icons.lightbulb_outline, "Insights"),
          const SizedBox(height: 8),
          _insights(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
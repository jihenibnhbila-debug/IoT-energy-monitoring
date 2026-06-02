import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../viewmodels/energy_viewmodel.dart';
import '../widgets/site_selector.dart';

import 'dashboard_screen.dart';
import 'analytics_screen.dart';
import 'ai_insights_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final String userId = "user123";

  final Color primaryBlue = const Color(0xFF2563EB);
  final Color darkBlue = const Color(0xFF1E3A8A);
  final Color softBlue = const Color(0xFFEFF6FF);
  final Color bgColor = const Color(0xFFF8FAFC);

  final List<Widget> _screens = const [
    DashboardScreen(),
    AnalyticsScreen(),
    AIInsightsScreen(),
  ];

  final List<String> _titles = const [
    "Dashboard",
    "Analytics",
    "AI Insights",
  ];

  double toDoubleValue(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String formatDate(String time) {
    try {
      final date = DateTime.parse(time);
      return "${date.day.toString().padLeft(2, '0')}/"
          "${date.month.toString().padLeft(2, '0')}/"
          "${date.year}  "
          "${date.hour.toString().padLeft(2, '0')}:"
          "${date.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return time;
    }
  }

  bool isRealAlert(Map<String, dynamic> alert) {
    final status = (alert["status"] ?? "NORMAL").toString();
    final theftStatus = (alert["theft_status"] ?? "NORMAL").toString();

    return status == "ANOMALY" || theftStatus != "NORMAL";
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkBlue,
      ),
    );
  }

  Future<void> _showAlerts() async {
    final snapshot = await FirebaseDatabase.instance
        .ref("alerts/$userId")
        .limitToLast(30)
        .get();

    if (!snapshot.exists || snapshot.value == null) {
      showMessage("Aucune alerte");
      return;
    }

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);

    final alertsList = data.entries.map((e) {
      return Map<String, dynamic>.from(e.value as Map);
    }).where(isRealAlert).toList();

    alertsList.sort(
          (a, b) => (b["time"] ?? "").toString().compareTo(
        (a["time"] ?? "").toString(),
      ),
    );

    if (alertsList.isEmpty) {
      showMessage("Aucune anomalie détectée");
      return;
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 12, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: softBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.notifications_active_outlined,
                        color: primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Energy Alerts",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: darkBlue,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: alertsList.length,
                  itemBuilder: (context, index) {
                    final alert = alertsList[index];

                    final real = toDoubleValue(alert["real"]);
                    final pred = toDoubleValue(alert["prediction"]);
                    final error = toDoubleValue(alert["error"]);
                    final theftScore = toDoubleValue(alert["theft_score"]);

                    final sector = (alert["sector"] ?? "unknown").toString();
                    final status = (alert["status"] ?? "NORMAL").toString();
                    final theftStatus =
                    (alert["theft_status"] ?? "NORMAL").toString();
                    final time = (alert["time"] ?? "").toString();

                    final isAnomaly = status == "ANOMALY";
                    final isTheft = theftStatus != "NORMAL";

                    Color color;
                    IconData icon;
                    String title;
                    String subtitle;

                    if (isTheft) {
                      color = Colors.red;
                      icon = Icons.security;
                      title = theftStatus == "THEFT_HIGH"
                          ? "Vol d'énergie détecté"
                          : "Vol d'énergie suspecté";
                      subtitle = "Comportement suspect dans $sector";
                    } else if (isAnomaly) {
                      color = Colors.orange;
                      icon = Icons.warning_amber_rounded;
                      title = "Anomalie détectée";
                      subtitle = "Consommation anormale dans $sector";
                    } else {
                      return const SizedBox.shrink();
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: color.withOpacity(0.12),
                            child: Icon(icon, color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    alertChip("Real", real.toStringAsFixed(2)),
                                    alertChip("Pred", pred.toStringAsFixed(2)),
                                    alertChip(
                                        "Error", error.toStringAsFixed(2)),
                                    if (isTheft)
                                      alertChip(
                                        "Risk",
                                        theftScore.toStringAsFixed(2),
                                      ),
                                  ],
                                ),
                                if (time.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    formatDate(time),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget alertChip(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: softBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "$title: $value",
        style: TextStyle(
          color: darkBlue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget drawerItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final bool active = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        color: active ? primaryBlue : Colors.grey.shade700,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: active ? primaryBlue : Colors.black87,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: active,
      selectedTileColor: softBlue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context);
      },
    );
  }

  Widget topControlCard(EnergyViewModel energyVM) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SiteSelector(),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_mode, color: primaryBlue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Smart Eco Mode",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: darkBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: energyVM.isEcoMode,
                    activeColor: Colors.green,
                    onChanged: energyVM.toggleEcoMode,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_graph, color: primaryBlue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "AI Prediction",
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: darkBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                StreamBuilder<DatabaseEvent>(
                  stream: FirebaseDatabase.instance
                      .ref("prediction/$userId")
                      .onValue,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData ||
                        snapshot.data!.snapshot.value == null) {
                      return Text(
                        "-- kWh",
                        style: TextStyle(color: Colors.grey.shade600),
                      );
                    }

                    final data = Map<String, dynamic>.from(
                      snapshot.data!.snapshot.value as Map,
                    );

                    final prediction = toDoubleValue(data["prediction"]);

                    return Flexible(
                      child: Text(
                        "${prediction.toStringAsFixed(2)} kWh",
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: primaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int countRealAlerts(dynamic raw) {
    if (raw == null || raw is! Map) return 0;

    final data = Map<dynamic, dynamic>.from(raw);

    int count = 0;

    for (final e in data.entries) {
      try {
        final alert = Map<String, dynamic>.from(e.value as Map);
        if (isRealAlert(alert)) count++;
      } catch (_) {}
    }

    return count;
  }

  @override
  Widget build(BuildContext context) {
    final energyVM = Provider.of<EnergyViewModel>(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: darkBlue,
        title: Text(
          _titles[_selectedIndex],
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          StreamBuilder<DatabaseEvent>(
            stream: FirebaseDatabase.instance.ref("alerts/$userId").onValue,
            builder: (context, snapshot) {
              int count = 0;

              if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                count = countRealAlerts(snapshot.data!.snapshot.value);
              }

              return Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications_none,
                      color: darkBlue,
                    ),
                    onPressed: _showAlerts,
                  ),
                  if (count > 0)
                    Positioned(
                      right: 7,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          count > 99 ? "99+" : "$count",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: bgColor,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: softBlue,
                      child: Icon(
                        Icons.bolt,
                        color: primaryBlue,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Smart Energy",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: darkBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            "AI Energy Manager",
                            overflow: TextOverflow.ellipsis,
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
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    drawerItem(
                      icon: Icons.dashboard_outlined,
                      title: "Dashboard",
                      index: 0,
                    ),
                    drawerItem(
                      icon: Icons.bar_chart_outlined,
                      title: "Analytics",
                      index: 1,
                    ),
                    drawerItem(
                      icon: Icons.psychology_outlined,
                      title: "AI Insights",
                      index: 2,
                    ),
                    const Divider(height: 28),
                    ListTile(
                      leading: Icon(Icons.notifications_none, color: darkBlue),
                      title: const Text("Alerts"),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _showAlerts();
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.info_outline, color: darkBlue),
                      title: const Text("About"),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        showAboutDialog(
                          context: context,
                          applicationName: "Smart Energy Manager",
                          applicationVersion: "1.0.0",
                          children: const [
                            Text(
                              "Application de monitoring énergétique avec ESP32, Firebase et AI.",
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    Text(
                      "Version 1.0",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            topControlCard(energyVM),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: primaryBlue,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: "Analytics",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.psychology_outlined),
            activeIcon: Icon(Icons.psychology),
            label: "AI",
          ),
        ],
      ),
    );
  }
}
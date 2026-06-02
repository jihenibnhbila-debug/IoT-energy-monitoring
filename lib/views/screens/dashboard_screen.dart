import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../widgets/energy_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final String userId = "user123";

  final Color primaryBlue = const Color(0xFF2563EB);
  final Color darkBlue = const Color(0xFF1E3A8A);
  final Color bgColor = const Color(0xFFF8FAFC);
  final Color softBlue = const Color(0xFFEFF6FF);

  DatabaseReference get configRef =>
      FirebaseDatabase.instance.ref("users/$userId/config");

  DatabaseReference get liveRef =>
      FirebaseDatabase.instance.ref("live/$userId");

  DatabaseReference get pumpRef =>
      FirebaseDatabase.instance.ref("users/$userId/control/pump");

  DatabaseReference get devicesRef =>
      FirebaseDatabase.instance.ref("devices/$userId");

  double toDoubleValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  bool toBoolValue(dynamic value) {
    return value == true || value == 1 || value == "1" || value == "true";
  }

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: softBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: primaryBlue),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            color: darkBlue,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget modeCard({
    required bool ecoMode,
    required String autoText,
    required String manualText,
  }) {
    final color = ecoMode ? Colors.green : Colors.orange;
    final icon = ecoMode ? Icons.smart_toy : Icons.touch_app;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ecoMode ? autoText : manualText,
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

  Widget emptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 65, color: primaryBlue),
            const SizedBox(height: 14),
            Text(
              "Aucune donnée",
              style: TextStyle(
                color: darkBlue,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Vérifiez la connexion ESP32 ou Firebase",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget deviceCard({
    required String title,
    required IconData icon,
    required bool value,
    required Color color,
    required Function(bool) onChanged,
  }) {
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
        children: [
          CircleAvatar(
            backgroundColor:
            value ? color.withOpacity(0.15) : Colors.grey.shade100,
            child: Icon(icon, color: value ? color : Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            value ? "ON" : "OFF",
            style: TextStyle(
              color: value ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            activeColor: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget pumpControl(bool pump, bool ecoMode) {
    return Column(
      children: [
        Container(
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
            children: [
              CircleAvatar(
                backgroundColor:
                pump ? Colors.green.shade50 : Colors.red.shade50,
                child: Icon(
                  Icons.power,
                  color: pump ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "Pump Status",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                pump ? "ON" : "OFF",
                style: TextStyle(
                  color: pump ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        modeCard(
          ecoMode: ecoMode,
          autoText: "AUTO MODE: AI controls pump based on soil moisture",
          manualText: "MANUAL MODE: You can control the pump",
        ),

        const SizedBox(height: 12),

        if (!ecoMode)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => pumpRef.set(true),
                  icon: const Icon(Icons.power),
                  label: const Text("PUMP ON"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => pumpRef.set(false),
                  icon: const Icon(Icons.power_off),
                  label: const Text("PUMP OFF"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget summaryCard({
    required double power,
    required double energy,
    required String sector,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: softBlue,
            child: Icon(
              sector == "agriculture" ? Icons.agriculture : Icons.home,
              color: primaryBlue,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sector == "agriculture"
                      ? "Agriculture Monitoring"
                      : "Home Monitoring",
                  style: TextStyle(
                    color: darkBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  "ESP32 • Firebase • AI Control",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${power.toStringAsFixed(0)} W",
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "${energy.toStringAsFixed(2)} kWh",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bgColor,
      child: StreamBuilder<DatabaseEvent>(
        stream: configRef.onValue,
        builder: (context, configSnap) {
          String sector = "home";
          bool ecoMode = false;

          if (configSnap.hasData && configSnap.data!.snapshot.value != null) {
            final cfg = Map<String, dynamic>.from(
              configSnap.data!.snapshot.value as Map,
            );

            sector = cfg["selectedSite"] ?? "home";
            ecoMode = toBoolValue(cfg["ecoMode"]);
          }

          return StreamBuilder<DatabaseEvent>(
            stream: liveRef.onValue,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                return emptyState();
              }

              final data = Map<String, dynamic>.from(
                snapshot.data!.snapshot.value as Map,
              );

              final voltage = toDoubleValue(data["voltage"]);
              final current = toDoubleValue(data["current"]);
              final power = toDoubleValue(data["power"]);
              final energy = toDoubleValue(data["energy"]);
              final frequency = toDoubleValue(data["frequency"]);
              final pf = toDoubleValue(data["pf"]);
              final soil = toDoubleValue(data["soil_moisture"]);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    summaryCard(
                      power: power,
                      energy: energy,
                      sector: sector,
                    ),

                    const SizedBox(height: 18),

                    sectionTitle("Mesures en Temps Réel", Icons.bolt),

                    const SizedBox(height: 15),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.15,
                      children: [
                        EnergyCard(
                          title: 'Tension',
                          value: voltage.toStringAsFixed(1),
                          unit: 'V',
                          icon: Icons.bolt,
                          color: Colors.orange,
                        ),
                        EnergyCard(
                          title: 'Courant',
                          value: current.toStringAsFixed(2),
                          unit: 'A',
                          icon: Icons.electric_bolt,
                          color: Colors.blue,
                        ),
                        EnergyCard(
                          title: 'Puissance',
                          value: power.toStringAsFixed(0),
                          unit: 'W',
                          icon: Icons.speed,
                          color: Colors.red,
                        ),
                        EnergyCard(
                          title: 'Énergie',
                          value: energy.toStringAsFixed(2),
                          unit: 'kWh',
                          icon: Icons.battery_charging_full,
                          color: Colors.green,
                        ),
                        EnergyCard(
                          title: 'Fréquence',
                          value: frequency.toStringAsFixed(1),
                          unit: 'Hz',
                          icon: Icons.graphic_eq,
                          color: Colors.purple,
                        ),
                        EnergyCard(
                          title: 'Power Factor',
                          value: pf.toStringAsFixed(2),
                          unit: '',
                          icon: Icons.settings,
                          color: Colors.teal,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    if (sector == "agriculture") ...[
                      sectionTitle("Agriculture Sensors", Icons.grass),
                      const SizedBox(height: 12),

                      EnergyCard(
                        title: "Soil Moisture",
                        value: soil.toStringAsFixed(1),
                        unit: "%",
                        icon: Icons.water_drop,
                        color: Colors.blue,
                      ),

                      const SizedBox(height: 12),

                      StreamBuilder<DatabaseEvent>(
                        stream: pumpRef.onValue,
                        builder: (context, snap) {
                          bool pump = false;

                          if (snap.hasData &&
                              snap.data!.snapshot.value != null) {
                            pump = toBoolValue(snap.data!.snapshot.value);
                          }

                          return pumpControl(pump, ecoMode);
                        },
                      ),
                    ],

                    if (sector == "home") ...[
                      sectionTitle("Home Smart Mode", Icons.home),
                      const SizedBox(height: 12),

                      modeCard(
                        ecoMode: ecoMode,
                        autoText:
                        "AUTO MODE: AI controls home devices automatically",
                        manualText:
                        "MANUAL MODE: You can control your devices",
                      ),

                      const SizedBox(height: 12),

                      if (!ecoMode)
                        StreamBuilder<DatabaseEvent>(
                          stream: devicesRef.onValue,
                          builder: (context, snap) {
                            bool led = false;
                            bool ac = false;
                            bool tv = false;

                            if (snap.hasData &&
                                snap.data!.snapshot.value != null) {
                              final dev = Map<String, dynamic>.from(
                                snap.data!.snapshot.value as Map,
                              );

                              led = toBoolValue(dev["led"]);
                              ac = toBoolValue(dev["ac"]);
                              tv = toBoolValue(dev["tv"]);
                            }

                            return Column(
                              children: [
                                deviceCard(
                                  title: "LED",
                                  icon: Icons.lightbulb,
                                  value: led,
                                  color: Colors.amber,
                                  onChanged: (value) {
                                    devicesRef.update({"led": value});
                                  },
                                ),
                                deviceCard(
                                  title: "AC",
                                  icon: Icons.ac_unit,
                                  value: ac,
                                  color: Colors.blue,
                                  onChanged: (value) {
                                    devicesRef.update({"ac": value});
                                  },
                                ),
                                deviceCard(
                                  title: "TV",
                                  icon: Icons.tv,
                                  value: tv,
                                  color: Colors.purple,
                                  onChanged: (value) {
                                    devicesRef.update({"tv": value});
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
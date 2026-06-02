class EnergyData {
  final DateTime timestamp;
  final double voltage;
  final double current;
  final double power;
  final double energy;
  final double frequency;   // NEW
  final double powerFactor; // NEW

  EnergyData({
    required this.timestamp,
    required this.voltage,
    required this.current,
    required this.power,
    required this.energy,
    required this.frequency,
    required this.powerFactor,
  });

  factory EnergyData.fromMap(Map<dynamic, dynamic> map) {
    return EnergyData(
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      voltage: map['voltage']?.toDouble() ?? 0.0,
      current: map['current']?.toDouble() ?? 0.0,
      power: map['power']?.toDouble() ?? 0.0,
      energy: map['energy']?.toDouble() ?? 0.0,
      frequency: map['frequency']?.toDouble() ?? 0.0,
      powerFactor: map['pf']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.millisecondsSinceEpoch,
      'voltage': voltage,
      'current': current,
      'power': power,
      'energy': energy,
      'frequency': frequency,
      'pf': powerFactor,
    };
  }
}
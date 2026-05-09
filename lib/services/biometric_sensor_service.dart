import 'dart:math';

class BiometricData {
  final double sleepDuration; // hours
  final int heartRate; // BPM
  final double deepSleepPercentage; // %
  final double activeFocusHours; // hours

  const BiometricData({
    required this.sleepDuration,
    required this.heartRate,
    required this.deepSleepPercentage,
    required this.activeFocusHours,
  });

  String get sleepQuality {
    if (sleepDuration >= 7.5 && deepSleepPercentage >= 20) return 'OPTIMAL';
    if (sleepDuration >= 6.0) return 'MODERATE';
    return 'CRITICAL DEPRIVATION';
  }
}

class BiometricSensorService {
  static final BiometricSensorService _instance = BiometricSensorService._internal();
  factory BiometricSensorService() => _instance;
  BiometricSensorService._internal();

  // Simulated live sensor values
  BiometricData getVitals() {
    final random = Random();
    // Simulate realistic sub-optimal sleep & heart metrics for cyberpunk flavor
    return BiometricData(
      sleepDuration: 5.8 + (random.nextDouble() * 1.5), // 5.8 - 7.3 hours
      heartRate: 72 + random.nextInt(15), // 72 - 87 BPM
      deepSleepPercentage: 14.0 + (random.nextDouble() * 8.0), // 14% - 22%
      activeFocusHours: 3.5 + (random.nextDouble() * 2.5), // 3.5 - 6.0 hours
    );
  }
}

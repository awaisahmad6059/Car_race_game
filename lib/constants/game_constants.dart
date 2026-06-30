import 'app_constants.dart';

class GameConstants {
  static const int roadLanes = 3;
  static const double roadWidth = 320;
  static const double roadContainerWidth = 360;
  static const double laneMarkerWidth = 6;
  static const double laneMarkerHeight = 35;

  static double get laneWidth => roadWidth / roadLanes;

  static double initialSpeed(Difficulty d) => switch (d) {
    Difficulty.easy => 4,
    Difficulty.medium => 5,
    Difficulty.hard => 7,
  };

  static double obstacleSpawnRate(Difficulty d) => switch (d) {
    Difficulty.easy => 0.02,
    Difficulty.medium => 0.025,
    Difficulty.hard => 0.035,
  };

  static int targetTime(Difficulty d) => switch (d) {
    Difficulty.easy => 90,
    Difficulty.medium => 60,
    Difficulty.hard => 45,
  };

  static const Map<VehicleType, String> vehicleAssets = {
    VehicleType.car: 'assets/vehicles/car.png',
    VehicleType.bugatti: 'assets/vehicles/bugatti.png',
    VehicleType.truck: 'assets/vehicles/truck.png',
  };

  static const List<String> trafficAssets = [
    'assets/vehicles/car.png',
    'assets/vehicles/bugatti.png',
    'assets/vehicles/truck.png',
    'assets/vehicles/traffic1.png',
    'assets/vehicles/traffic2.png',
  ];
}

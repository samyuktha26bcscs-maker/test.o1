class RainwaterEstimate {
  const RainwaterEstimate({
    required this.collectedVolume,
    required this.barrelsNeeded,
    required this.barrelFillPercent,
  });

  final double collectedVolume;
  final int barrelsNeeded;
  final double barrelFillPercent;
}

RainwaterEstimate calculateRainwater({
  required double roofArea,
  required double rainfall,
  required double runoffCoefficient,
  required double barrelCapacity,
  bool metric = false,
}) {
  final collectedVolume = metric
      ? roofArea * rainfall * runoffCoefficient
      : roofArea * rainfall * 0.623 * runoffCoefficient;

  final barrelsNeeded = collectedVolume <= 0 || barrelCapacity <= 0
      ? 0
      : (collectedVolume / barrelCapacity).ceil();
  final double barrelFillPercent;
  if (collectedVolume <= 0 || barrelCapacity <= 0) {
    barrelFillPercent = 0;
  } else {
    barrelFillPercent = (collectedVolume / barrelCapacity * 100)
        .clamp(0, 100)
        .toDouble();
  }

  return RainwaterEstimate(
    collectedVolume: collectedVolume,
    barrelsNeeded: barrelsNeeded,
    barrelFillPercent: barrelFillPercent,
  );
}

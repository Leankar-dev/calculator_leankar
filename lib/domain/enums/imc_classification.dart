enum ImcClassification {
  underweight(
    minImc: 0,
    maxImc: 18.5,
  ),
  normal(
    minImc: 18.5,
    maxImc: 25.0,
  ),
  overweight(
    minImc: 25.0,
    maxImc: 30.0,
  ),
  obesityI(
    minImc: 30.0,
    maxImc: 35.0,
  ),
  obesityII(
    minImc: 35.0,
    maxImc: 40.0,
  ),
  obesityIII(
    minImc: 40.0,
    maxImc: double.infinity,
  );

  final double minImc;
  final double maxImc;

  const ImcClassification({
    required this.minImc,
    required this.maxImc,
  });

  static ImcClassification fromImc(double imc) {
    for (final classification in ImcClassification.values) {
      if (imc >= classification.minImc && imc < classification.maxImc) {
        return classification;
      }
    }
    return ImcClassification.obesityIII;
  }
}

enum MeasurementPeriod {
  day(1),
  week(7),
  month(30);

  const MeasurementPeriod(this.days);
  final int days;
}

/// Relógio falso: o tempo só anda quando o teste manda.
class FakeClock {
  FakeClock(this.current);

  DateTime current;

  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

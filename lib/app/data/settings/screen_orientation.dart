/// Posição em que a TV foi pendurada. O Android TV não tem modo retrato, então
/// o app gira o próprio conteúdo em [quarterTurns] quartos de volta, no sentido
/// horário. O nome de cada valor é gravado no aparelho: não renomeie.
enum ScreenOrientation {
  portrait(1),
  portraitReversed(3),
  landscape(0);

  const ScreenOrientation(this.quarterTurns);

  final int quarterTurns;

  ScreenOrientation get next => values[(index + 1) % values.length];
}

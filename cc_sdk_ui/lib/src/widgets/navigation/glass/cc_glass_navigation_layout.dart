/// How [CcGlassNavigationBar] lays its destinations out.
enum CcGlassNavigationLayout {
  /// Icons on one pill; the selected one carries its label beside it, and the
  /// bar can collapse to that item alone.
  inline,

  /// Every destination always shows its icon with the label under it, and the
  /// selected one sits in a soft bubble. Never collapses.
  stacked,
}

/// The four honest categories from the project plan, plus "not flagged" for
/// anything that isn't in the alias list.
enum Verdict {
  contains,
  hidden,
  cross,
  usuallyFine,
  notFlagged;

  String get label => switch (this) {
    Verdict.contains => 'Contains gluten',
    Verdict.hidden => 'Hidden – verify',
    Verdict.cross => 'Cross-contamination',
    Verdict.usuallyFine => 'Usually fine',
    Verdict.notFlagged => 'No gluten source known',
  };

  String get shortLabel => switch (this) {
    Verdict.contains => 'Contains gluten',
    Verdict.hidden => 'Verify',
    Verdict.cross => 'May contain',
    Verdict.usuallyFine => 'Usually fine',
    Verdict.notFlagged => 'Safe',
  };

  bool get isFlag => this == Verdict.contains || this == Verdict.hidden || this == Verdict.cross;
}

/// Scam types covered by the Awareness and Learning Module.
///
/// The first four are the tiles on the prototype's "Learn About Common Scams"
/// screen. Parcel/Macau and charity scams come from the FYP1 survey
/// (Figure 4.7) and literature review (Section 2.2).
enum ScamCategory {
  banking('Banking & OTP', 'Banking & OTP Scams', '🏦'),
  lottery('Lottery & Prize', 'Lottery & Prize Scams', '🎁'),
  job('Job Offers', 'Job Offer Scams', '💼'),
  investment('Investments', 'Investment Scams', '📈'),
  authority('Parcel & Macau', 'Parcel & Macau Scams', '📦'),
  charity('Charity', 'Charity Scams', '💝');

  const ScamCategory(this.label, this.title, this.emoji);

  /// Short label used on tiles.
  final String label;

  /// Full title used on the lesson screen.
  final String title;

  final String emoji;

  static ScamCategory? fromName(String? name) => values.asNameMap()[name];
}

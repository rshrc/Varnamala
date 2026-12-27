/// Broad picker sections. Each card still shows its more specific location.
enum LanguageRegion {
  southAsia('South Asia'),
  europe('Europe'),
  africa('Africa'),
  americas('Americas'),
  oceania('Oceania');

  const LanguageRegion(this.label);
  final String label;
}

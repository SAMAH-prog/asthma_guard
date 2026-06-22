/// A predefined asthma medication with a stable [nom] and a locale-key
/// [descriptionKey] that maps to an [AppLocalizations] getter.
class TraitementPredefini {
  final String nom;

  /// Key used to look up the localized short description via AppLocalizations.
  /// Matches a getter of the same name in every locale file.
  final String descriptionKey;

  const TraitementPredefini({
    required this.nom,
    required this.descriptionKey,
  });
}

const List<TraitementPredefini> traitementsPredefinis = [
  TraitementPredefini(
    nom: 'Salbutamol',
    descriptionKey: 'medDescSalbutamol',
  ),
  TraitementPredefini(
    nom: 'Ipratropium',
    descriptionKey: 'medDescIpratropium',
  ),
  TraitementPredefini(
    nom: 'Budesonide',
    descriptionKey: 'medDescBudesonide',
  ),
  TraitementPredefini(
    nom: 'Fluticasone',
    descriptionKey: 'medDescFluticasone',
  ),
  TraitementPredefini(
    nom: 'Formoterol',
    descriptionKey: 'medDescFormoterol',
  ),
  TraitementPredefini(
    nom: 'Montelukast',
    descriptionKey: 'medDescMontelukast',
  ),
  TraitementPredefini(
    nom: 'Prednisone',
    descriptionKey: 'medDescPrednisone',
  ),
];

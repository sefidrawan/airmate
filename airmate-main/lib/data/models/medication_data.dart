class DefaultMedication {
  final String name;
  final String activeIngredient; // Wirkstoff
  final String type; // "Reliever" (Notfall), "Controller" (Basis), "Dual"

  const DefaultMedication(this.name, this.activeIngredient, this.type);
}

// Die Liste basierend auf deutschen Standards
final List<DefaultMedication> commonMedsDE = [
  // NOTFALL (Reliever)
  const DefaultMedication("Salbutamol (z.B. Sultanol)", "Salbutamol", "Reliever"),
  const DefaultMedication("Berodual", "Fenoterol + Ipratropium", "Reliever"),
  const DefaultMedication("Bricanyl", "Terbutalin", "Reliever"),

  // KOMBI (MART / Dual)
  const DefaultMedication("Symbicort", "Budesonid + Formoterol", "Dual"),
  const DefaultMedication("Foster", "Beclometason + Formoterol", "Dual"),

  // BASIS (Controller)
  const DefaultMedication("Viani", "Fluticason + Salmeterol", "Controller"),
  const DefaultMedication("Relvar", "Fluticason + Vilanterol", "Controller"),
  const DefaultMedication("Spiriva", "Tiotropium", "Controller"),
  const DefaultMedication("Ultibro", "Indacaterol + Glycopyrronium", "Controller"),
  const DefaultMedication("Trimbow", "BDP + Formoterol + Glycopyrronium", "Controller"),
];
class WorkDescription {
  final String title;
  final String description;
  final String category;

  const WorkDescription({
    required this.title,
    required this.description,
    required this.category,
  });
}

const List<WorkDescription> commonWorkDescriptions = [
  // Plumbing
  WorkDescription(
    title: 'Replaced garbage disposal',
    description: 'Removed old garbage disposal and installed new unit. Tested for proper operation and checked for leaks.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Fixed leaky faucet',
    description: 'Repaired leaking faucet by replacing worn washers and seals. Tested for proper operation.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Replaced toilet flapper',
    description: 'Replaced worn toilet flapper valve to stop running water. Adjusted chain length and tested flush.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Unclogged drain',
    description: 'Cleared clogged drain using snake/plunger. Restored proper drainage and tested flow.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Replaced P-trap',
    description: 'Removed old P-trap and installed new one. Checked all connections for leaks.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Fixed running toilet',
    description: 'Diagnosed and repaired toilet issue. Replaced faulty components and adjusted water level.',
    category: 'Plumbing',
  ),
  WorkDescription(
    title: 'Replaced water supply line',
    description: 'Replaced worn water supply line with new braided steel line. Checked connections for leaks.',
    category: 'Plumbing',
  ),

  // Electrical
  WorkDescription(
    title: 'Replaced light fixture',
    description: 'Removed old light fixture and installed new one. Tested operation and secured mounting.',
    category: 'Electrical',
  ),
  WorkDescription(
    title: 'Replaced outlet/switch',
    description: 'Replaced faulty electrical outlet/switch. Tested for proper operation and grounding.',
    category: 'Electrical',
  ),
  WorkDescription(
    title: 'Replaced GFCI outlet',
    description: 'Installed new GFCI outlet in kitchen/bathroom. Tested reset function and proper operation.',
    category: 'Electrical',
  ),
  WorkDescription(
    title: 'Replaced smoke detector',
    description: 'Replaced smoke detector with new unit. Tested alarm function.',
    category: 'Electrical',
  ),
  WorkDescription(
    title: 'Reset circuit breaker',
    description: 'Inspected electrical panel and reset tripped circuit breaker. Identified and resolved cause.',
    category: 'Electrical',
  ),

  // HVAC
  WorkDescription(
    title: 'Replaced AC filter',
    description: 'Replaced dirty air filter with new filter. Inspected system operation.',
    category: 'HVAC',
  ),
  WorkDescription(
    title: 'Fixed HVAC issue',
    description: 'Diagnosed and repaired HVAC system issue. Tested heating/cooling operation.',
    category: 'HVAC',
  ),
  WorkDescription(
    title: 'Cleaned AC coils',
    description: 'Cleaned condenser and evaporator coils. Checked refrigerant levels and system operation.',
    category: 'HVAC',
  ),
  WorkDescription(
    title: 'Replaced thermostat',
    description: 'Removed old thermostat and installed new programmable unit. Configured settings and tested.',
    category: 'HVAC',
  ),

  // Doors & Locks
  WorkDescription(
    title: 'Replaced door lock',
    description: 'Removed old lock and installed new deadbolt/knob. Tested operation with all keys.',
    category: 'Doors & Locks',
  ),
  WorkDescription(
    title: 'Adjusted door alignment',
    description: 'Adjusted door hinges and strike plate for proper closure. Lubricated hardware.',
    category: 'Doors & Locks',
  ),
  WorkDescription(
    title: 'Replaced door hardware',
    description: 'Replaced worn door hinges/handles. Tested smooth operation.',
    category: 'Doors & Locks',
  ),
  WorkDescription(
    title: 'Fixed sliding door',
    description: 'Repaired sliding door track and rollers. Cleaned track and adjusted alignment.',
    category: 'Doors & Locks',
  ),

  // Walls & Paint
  WorkDescription(
    title: 'Patched drywall',
    description: 'Repaired hole/damage in drywall. Applied joint compound, sanded, and prepared for paint.',
    category: 'Walls & Paint',
  ),
  WorkDescription(
    title: 'Painted unit',
    description: 'Painted walls/ceiling in unit. Applied primer and paint coats as needed.',
    category: 'Walls & Paint',
  ),
  WorkDescription(
    title: 'Repaired wall damage',
    description: 'Fixed wall damage including drywall repair and touch-up paint.',
    category: 'Walls & Paint',
  ),

  // Appliances
  WorkDescription(
    title: 'Repaired dishwasher',
    description: 'Diagnosed and repaired dishwasher issue. Tested all cycles for proper operation.',
    category: 'Appliances',
  ),
  WorkDescription(
    title: 'Fixed refrigerator',
    description: 'Diagnosed and repaired refrigerator issue. Verified proper cooling temperatures.',
    category: 'Appliances',
  ),
  WorkDescription(
    title: 'Repaired washer/dryer',
    description: 'Diagnosed and repaired washer/dryer issue. Tested operation on multiple cycles.',
    category: 'Appliances',
  ),
  WorkDescription(
    title: 'Replaced range hood filter',
    description: 'Replaced grease filter in range hood. Cleaned housing and tested fan operation.',
    category: 'Appliances',
  ),

  // General
  WorkDescription(
    title: 'General cleaning',
    description: 'Performed general cleaning and maintenance of unit.',
    category: 'General',
  ),
  WorkDescription(
    title: 'Inspection',
    description: 'Conducted inspection of unit. Documented condition and noted any issues.',
    category: 'General',
  ),
  WorkDescription(
    title: 'Move-out inspection',
    description: 'Completed move-out inspection. Documented unit condition and repair needs.',
    category: 'General',
  ),
  WorkDescription(
    title: 'Make ready',
    description: 'Completed make-ready tasks for new tenant move-in.',
    category: 'General',
  ),
];

List<String> get workDescriptionCategories {
  return commonWorkDescriptions
      .map((wd) => wd.category)
      .toSet()
      .toList()
    ..sort();
}

List<WorkDescription> getWorkDescriptionsByCategory(String category) {
  return commonWorkDescriptions
      .where((wd) => wd.category == category)
      .toList();
}

List<WorkDescription> searchWorkDescriptions(String query) {
  if (query.isEmpty) return commonWorkDescriptions;

  final lowerQuery = query.toLowerCase();
  return commonWorkDescriptions.where((wd) {
    return wd.title.toLowerCase().contains(lowerQuery) ||
        wd.description.toLowerCase().contains(lowerQuery) ||
        wd.category.toLowerCase().contains(lowerQuery);
  }).toList();
}

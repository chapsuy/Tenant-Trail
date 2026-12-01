typedef RentalLocationIds = ({String propertyId, String unitId});

class RentalProperty {
  const RentalProperty({
    required this.id,
    required this.name,
    required this.units,
  });

  final String id;
  final String name;
  final List<RentalUnit> units;
}

class RentalUnit {
  const RentalUnit({required this.id, required this.name});

  final String id;
  final String name;
}

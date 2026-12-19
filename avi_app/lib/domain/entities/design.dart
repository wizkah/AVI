enum MaterialKind { organic, metallic, mineral }

class Layer {
  const Layer({
    required this.material,
    required this.kind,
    required this.thicknessMm,
  });

  final String material;
  final MaterialKind kind;
  final double thicknessMm;
}

class Design {
  const Design({
    required this.id,
    required this.name,
    required this.tagline,
    required this.lore,
    required this.layers,
  });

  final String id;
  final String name;
  final String tagline;
  final String lore;
  final List<Layer> layers;
}

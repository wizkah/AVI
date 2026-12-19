/// Was im Hauptbereich gezeigt wird.
sealed class Display {
  const Display();
}

/// Eine Abbildung (Kennung aus dem Shape-Katalog).
class ImageDisplay extends Display {
  const ImageDisplay(this.shapeId);
  final String shapeId;

  @override
  bool operator ==(Object other) =>
      other is ImageDisplay && other.shapeId == shapeId;

  @override
  int get hashCode => shapeId.hashCode;
}

class AnalysenatorDisplay extends Display {
  const AnalysenatorDisplay();

  @override
  bool operator ==(Object other) => other is AnalysenatorDisplay;

  @override
  int get hashCode => 1;
}

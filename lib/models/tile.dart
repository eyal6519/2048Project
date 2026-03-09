class Tile {
  final String id;
  final int value;
  final int r;
  final int c;
  final bool isNew;
  final bool isMerged;

  Tile({
    required this.id,
    required this.value,
    required this.r,
    required this.c,
    this.isNew = false,
    this.isMerged = false,
  });

  Tile copyWith({
    String? id,
    int? value,
    int? r,
    int? c,
    bool? isNew,
    bool? isMerged,
  }) {
    return Tile(
      id: id ?? this.id,
      value: value ?? this.value,
      r: r ?? this.r,
      c: c ?? this.c,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }
}

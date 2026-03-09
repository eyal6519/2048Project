import 'dart:math';
import 'tile.dart';

enum SwipeDirection { up, down, left, right }

class Board {
  static const int size = 4;
  List<Tile> tiles = [];
  int score = 0;
  bool isGameOver = false;
  int _nextId = 0;

  Board() {
    _addRandomTile();
    _addRandomTile();
  }

  void reset() {
    tiles.clear();
    score = 0;
    isGameOver = false;
    _nextId = 0;
    _addRandomTile();
    _addRandomTile();
  }

  void _addRandomTile() {
    List<Point<int>> emptySpots = [];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (!_isOccupied(r, c)) {
          emptySpots.add(Point(r, c));
        }
      }
    }

    if (emptySpots.isEmpty) return;

    var random = Random();
    var spot = emptySpots[random.nextInt(emptySpots.length)];
    tiles.add(
      Tile(
        id: 't_${_nextId++}',
        value: random.nextDouble() < 0.9 ? 2 : 4,
        r: spot.x,
        c: spot.y,
        isNew: true,
      ),
    );
    _checkGameOver();
  }

  bool _isOccupied(int r, int c) {
    return tiles.any((t) => t.r == r && t.c == c && !t.isMerged);
  }

  Tile? _getTileAt(int r, int c) {
    var found = tiles.where((t) => t.r == r && t.c == c && !t.isMerged).toList();
    return found.isNotEmpty ? found.first : null;
  }

  bool move(SwipeDirection direction) {
    if (isGameOver) return false;
    
    bool moved = false;

    // Remove tiles that were merged in previous turn
    tiles.removeWhere((t) => t.isMerged);

    // Reset marks
    for (int i = 0; i < tiles.length; i++) {
        tiles[i] = tiles[i].copyWith(isNew: false);
    }

    if (direction == SwipeDirection.left) {
      for (int r = 0; r < size; r++) {
        moved = _slideRowOrCol(r, 0, 0, 1) || moved;
      }
    } else if (direction == SwipeDirection.right) {
      for (int r = 0; r < size; r++) {
        moved = _slideRowOrCol(r, size - 1, 0, -1) || moved;
      }
    } else if (direction == SwipeDirection.up) {
      for (int c = 0; c < size; c++) {
        moved = _slideRowOrCol(0, c, 1, 0) || moved;
      }
    } else if (direction == SwipeDirection.down) {
      for (int c = 0; c < size; c++) {
        moved = _slideRowOrCol(size - 1, c, -1, 0) || moved;
      }
    }

    if (moved) {
      _addRandomTile();
    }
    return moved;
  }

  bool _slideRowOrCol(int startR, int startC, int dr, int dc) {
    bool moved = false;

    // 1. Collect tiles in this line (sorted by position)
    List<Tile> lineTiles = [];
    for (int i = 0; i < size; i++) {
      int r = startR + i * dr;
      int c = startC + i * dc;
      Tile? t = _getTileAt(r, c);
      if (t != null) lineTiles.add(t);
    }

    if (lineTiles.isEmpty) return false;

    // 2. Merge identical adjacent tiles and calculate new positions
    List<Tile> newTiles = [];
    List<Tile> mergedSources = []; // To keep track of the two old tiles merging into one

    for (int i = 0; i < lineTiles.length; i++) {
        if (i < lineTiles.length - 1 && lineTiles[i].value == lineTiles[i+1].value) {
            Tile t1 = lineTiles[i];
            Tile t2 = lineTiles[i+1];
            
            int targetVal = t1.value * 2;
            score += targetVal;

            Tile mergedTile = Tile(
                id: 'merged_${_nextId++}',
                value: targetVal,
                r: -1, 
                c: -1, 
                isNew: true
            );
            
            newTiles.add(mergedTile);
            mergedSources.add(t1);
            mergedSources.add(t2);
            i++; 
        } else {
            newTiles.add(lineTiles[i]);
            mergedSources.add(lineTiles[i]); // Single tile, 1-to-1 mapping
        }
    }

    // 3. Assign new coordinates to the surviving line and update underlying objects
    int sourceIndex = 0;
    for (int i = 0; i < newTiles.length; i++) {
        int targetR = startR + i * dr;
        int targetC = startC + i * dc;
        
        Tile t = newTiles[i];
        
        if (t.r == -1) {
            // Give the new tile its physical target
            tiles.add(t.copyWith(r: targetR, c: targetC));
            
            // Move the two old tiles visually to the merge target and mark them to disappear
            Tile t1 = mergedSources[sourceIndex];
            Tile t2 = mergedSources[sourceIndex + 1];
            
            if (t1.r != targetR || t1.c != targetC) moved = true;
            if (t2.r != targetR || t2.c != targetC) moved = true;

            int i1 = tiles.indexWhere((tile) => tile.id == t1.id);
            int i2 = tiles.indexWhere((tile) => tile.id == t2.id);
            tiles[i1] = t1.copyWith(r: targetR, c: targetC, isMerged: true);
            tiles[i2] = t2.copyWith(r: targetR, c: targetC, isMerged: true);
            
            sourceIndex += 2;
        } else {
            // Single tile just sliding
            Tile source = mergedSources[sourceIndex];
            
            if (source.r != targetR || source.c != targetC) moved = true;
            
            int ix = tiles.indexWhere((tile) => tile.id == source.id);
            tiles[ix] = source.copyWith(r: targetR, c: targetC);
            
            sourceIndex += 1;
        }
    }
    
    return moved;
  }

  void _checkGameOver() {
    if (tiles.length < size * size) return;
    
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        Tile? t = _getTileAt(r, c);
        if (t == null) return;
        
        Tile? right = _getTileAt(r, c + 1);
        Tile? down = _getTileAt(r + 1, c);
        
        if (right != null && right.value == t.value) return;
        if (down != null && down.value == t.value) return;
      }
    }
    isGameOver = true;
  }
}

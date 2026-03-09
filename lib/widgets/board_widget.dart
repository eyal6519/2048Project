import 'package:flutter/material.dart';
import '../models/board.dart';
import '../models/tile.dart';
import '../constants/colors.dart';
import 'tile_widget.dart';

class BoardWidget extends StatefulWidget {
  final Board board;
  final ValueChanged<SwipeDirection> onSwipe;

  const BoardWidget({super.key, required this.board, required this.onSwipe});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> {
  Offset? _startPosition;

  void _onPanStart(DragStartDetails details) {
    _startPosition = details.globalPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_startPosition == null) return;
    
    final currentPosition = details.globalPosition;
    final delta = currentPosition - _startPosition!;

    if (delta.distance < 40) return;

    if (delta.dx.abs() > delta.dy.abs()) {
      if (delta.dx > 0) {
        widget.onSwipe(SwipeDirection.right);
      } else {
        widget.onSwipe(SwipeDirection.left);
      }
    } else {
      if (delta.dy > 0) {
        widget.onSwipe(SwipeDirection.down);
      } else {
        widget.onSwipe(SwipeDirection.up);
      }
    }
    _startPosition = null;
  }

  void _onPanEnd(DragEndDetails details) {
    _startPosition = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: LayoutBuilder(
        builder: (context, constraints) {
          double boardSize = constraints.maxWidth < constraints.maxHeight
              ? constraints.maxWidth
              : constraints.maxHeight;
          double padding = 8.0;
          double tileSize = (boardSize - padding * 5) / 4;

          return Container(
            width: boardSize,
            height: boardSize,
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: AppColors.boardBackground,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Stack(
              children: [
                // Background grid
                for (int r = 0; r < Board.size; r++)
                  for (int c = 0; c < Board.size; c++)
                    Positioned(
                      left: c * (tileSize + padding),
                      top: r * (tileSize + padding),
                      child: TileWidget(value: 0, size: tileSize),
                    ),
                // Actual tiles
                for (Tile tile in widget.board.tiles)
                  AnimatedPositioned(
                    key: ValueKey(tile.id),
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeInOut,
                    left: tile.c * (tileSize + padding),
                    top: tile.r * (tileSize + padding),
                    child: AnimatedScale(
                      scale: tile.isNew ? 1.0 : 1.0, 
                      duration: const Duration(milliseconds: 150),
                      child: TileWidget(value: tile.value, size: tileSize),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

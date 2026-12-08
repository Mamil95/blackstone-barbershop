import 'package:flutter/material.dart';
import '../config/theme.dart';

class SwipeToConfirmSlider extends StatefulWidget {
  final String text;
  final VoidCallback onConfirmed;

  const SwipeToConfirmSlider({
    super.key,
    this.text = 'GESER JIKA SUDAH TIBA',
    required this.onConfirmed,
  });

  @override
  State<SwipeToConfirmSlider> createState() => _SwipeToConfirmSliderState();
}

class _SwipeToConfirmSliderState extends State<SwipeToConfirmSlider> {
  double _dragPosition = 0.0;
  final double _handleWidth = 56.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - _handleWidth;

        return Container(
          height: 60,
          decoration: BoxDecoration(
            color: BlackstoneTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BlackstoneTheme.borderSubtle, width: 1),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Background track text
              Center(
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: BlackstoneTheme.primaryGold,
                  ),
                ),
              ),

              // Draggable Handle
              Positioned(
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_dragPosition >= maxDrag * 0.8) {
                      // Successfully triggered
                      setState(() {
                        _dragPosition = maxDrag;
                      });
                      widget.onConfirmed();
                    } else {
                      // Snap back
                      setState(() {
                        _dragPosition = 0.0;
                      });
                    }
                  },
                  child: Container(
                    width: _handleWidth,
                    height: 56,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.primaryGold,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.chevron_right,
                      color: Colors.black,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

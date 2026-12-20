import 'package:flutter/material.dart';

import '../models/gem_type.dart';

class GemTile extends StatelessWidget {
  final GemType gem;
  final bool isSelected;
  final VoidCallback onTap;

  const GemTile({
    super.key,
    required this.gem,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: EdgeInsets.all(isSelected ? 1 : 2.5),
        decoration: BoxDecoration(
          color: gem.lightColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.onSurface
                : gem.color,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: gem.color,
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                gem.icon,
                color: gem.color,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
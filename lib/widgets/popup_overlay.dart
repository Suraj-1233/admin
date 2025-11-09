// lib/widgets/popup_overlay.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/i_provider.dart';

class PopupOverlay extends StatelessWidget {
  const PopupOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = Provider.of<UiProvider>(context);

    if (ui.popupMessage == null) return const SizedBox.shrink();

    return Positioned(
      top: 40,
      left: 0,
      right: 0,
      child: Center(
        child: AnimatedSlide(
          offset: ui.popupMessage != null ? Offset.zero : const Offset(0, -1),
          duration: const Duration(milliseconds: 300),
          child: AnimatedOpacity(
            opacity: ui.popupMessage != null ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              margin: const EdgeInsets.symmetric(horizontal: 30),
              decoration: BoxDecoration(
                color: ui.popupColor ?? Colors.black87,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                ui.popupMessage!,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

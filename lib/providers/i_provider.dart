import 'dart:async';
import 'package:flutter/material.dart';

class UiProvider extends ChangeNotifier {
  // Loader
  bool _isLoading = false;
  String? _loadingMessage;

  // Popup message
  String? _popupMessage;
  Color? _popupColor;
  Timer? _popupTimer;

  bool get isLoading => _isLoading;
  String? get message => _loadingMessage;
  String? get popupMessage => _popupMessage;
  Color? get popupColor => _popupColor;

  // Loader controls
  void showLoader(String message) {
    _loadingMessage = message;
    _isLoading = true;
    notifyListeners();
  }

  void hideLoader() {
    _isLoading = false;
    _loadingMessage = null;
    notifyListeners();
  }

  // Popup controls
  void showPopup(String msg, {Color color = Colors.black87, int seconds = 3}) {
    _popupTimer?.cancel();
    _popupMessage = msg;
    _popupColor = color;
    notifyListeners();

    _popupTimer = Timer(Duration(seconds: seconds), () {
      _popupMessage = null;
      _popupColor = null;
      notifyListeners();
    });
  }

  void hidePopup() {
    _popupTimer?.cancel();
    _popupMessage = null;
    _popupColor = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _popupTimer?.cancel();
    super.dispose();
  }
}

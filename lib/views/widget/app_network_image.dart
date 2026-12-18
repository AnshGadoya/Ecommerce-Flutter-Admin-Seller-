import 'dart:convert';
import 'package:flutter/material.dart';

/// Displays either a Base64 `data:image/...` URI or a standard network image URL.
Widget appNetworkImage(
  String url, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  if (url.startsWith('data:image')) {
    final commaIndex = url.indexOf(',');
    if (commaIndex != -1) {
      try {
        final bytes = base64Decode(url.substring(commaIndex + 1));
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _fallbackBox(width, height),
        );
      } catch (_) {
        return _fallbackBox(width, height);
      }
    }
  }
  if (url.isEmpty) {
    return _fallbackBox(width, height);
  }
  return Image.network(
    url,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => _fallbackBox(width, height),
  );
}

Widget _fallbackBox(double? width, double? height) {
  return Container(
    width: width,
    height: height,
    color: Colors.grey.shade200,
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported, color: Colors.grey),
  );
}

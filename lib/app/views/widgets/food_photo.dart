import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

class FoodPhoto extends StatefulWidget {
  final String? photoBase64;
  final String? imageUrl;
  final double size;
  final double borderRadius;

  const FoodPhoto({
    super.key,
    required this.photoBase64,
    required this.imageUrl,
    this.size = 56,
    this.borderRadius = 12,
  });

  @override
  State<FoodPhoto> createState() => _FoodPhotoState();
}

class _FoodPhotoState extends State<FoodPhoto> {
  Uint8List? _photoBytes;
  bool _hasBase64 = false;

  @override
  void initState() {
    super.initState();
    _decodePhoto();
  }

  @override
  void didUpdateWidget(covariant FoodPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoBase64 != widget.photoBase64) _decodePhoto();
  }

  void _decodePhoto() {
    final photoBase64 = widget.photoBase64;
    _hasBase64 = photoBase64 != null && photoBase64.isNotEmpty;
    _photoBytes = null;
    if (photoBase64 != null && photoBase64.isNotEmpty) {
      try {
        _photoBytes = base64Decode(photoBase64);
      } on FormatException {
        _photoBytes = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl;
    return SizedBox.square(
      dimension: widget.size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: _hasBase64
            ? _photoBytes == null
                ? _placeholder()
                : Image.memory(
                    _photoBytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
            : url == null || url.isEmpty
                ? _placeholder()
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  ),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: const Color(0xFFFFF0E8),
        alignment: Alignment.center,
        child: Icon(
          Icons.restaurant_menu,
          size: widget.size * 0.48,
          color: const Color(0xFFC8361A),
        ),
      );
}

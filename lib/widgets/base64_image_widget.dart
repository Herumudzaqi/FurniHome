import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../utils/colors.dart';

class Base64ImageWidget extends StatelessWidget {
  final String? base64String;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool isAvatar;

  const Base64ImageWidget({
    super.key,
    this.base64String,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.isAvatar = false,
  });

  @override
  Widget build(BuildContext context) {
    if (base64String == null || base64String!.trim().isEmpty) {
      return _buildPlaceholder();
    }

    try {
      Uint8List bytes = base64Decode(base64String!);
      if (isAvatar) {
        return CircleAvatar(
          radius: width != null ? width! / 2 : 50,
          backgroundImage: MemoryImage(bytes),
          backgroundColor: AppColors.greyBorder,
        );
      }
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildError(),
      );
    } catch (e) {
      return _buildError();
    }
  }

  Widget _buildPlaceholder() {
    if (isAvatar) {
      return CircleAvatar(
        radius: width != null ? width! / 2 : 50,
        backgroundColor: AppColors.greyBorder,
        backgroundImage: const AssetImage('assets/images/placeholder_profile.png'),
      );
    }
    return Container(
      width: width,
      height: height,
      color: AppColors.grey,
      child: const Center(
        child: Icon(Icons.image, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildError() {
    if (isAvatar) {
      return CircleAvatar(
        radius: width != null ? width! / 2 : 50,
        backgroundColor: AppColors.error.withValues(alpha: 0.1),
        child: const Icon(Icons.broken_image, color: AppColors.error),
      );
    }
    return Container(
      width: width,
      height: height,
      color: AppColors.error.withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.broken_image, color: AppColors.error),
      ),
    );
  }
}

import 'package:flutter/material.dart';

Widget carPhoto(
  String image, {
  double? width = double.infinity,
  double? height,
}) {
  Widget showError(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return SizedBox(
      width: width,
      height: height,
      child: const Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: Colors.white54,
        ),
      ),
    );
  }

  if (image.startsWith('https://')) {
    return Image.network(
      image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: showError,
    );
  }

  return Image.asset(
    'assets/images/$image',
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: showError,
  );
}
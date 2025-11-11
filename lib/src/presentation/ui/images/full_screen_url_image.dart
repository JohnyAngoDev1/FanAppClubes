import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';

class FullScreenUrlImage extends StatefulWidget {
  const FullScreenUrlImage({
    super.key,
    this.cacheKey = '',
    required this.imageUrl,
    required this.subjectName,
    required this.imgAsset,
  });

  final String imageUrl;
  final String cacheKey;
  final String subjectName;
  final String imgAsset;

  @override
  State<FullScreenUrlImage> createState() => _FullScreenUrlImageState();
}

class _FullScreenUrlImageState extends State<FullScreenUrlImage> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) async {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          title: Text(
            widget.subjectName,
            style: robotoTitleMediumStyle(
              context,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          leading: IconButton(
            padding: const EdgeInsets.all(0),
            icon: Icon(
              context.platformIcons.back,
              color: AppTheme.lightModeBackground,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black,
          child: PredefinedImage(
            cacheKey: widget.cacheKey,
            imgUrl: widget.imageUrl,
            imgId: widget.subjectName,
            imgAsset: widget.imgAsset,
          ),
        ),
      ),
    );
  }
}

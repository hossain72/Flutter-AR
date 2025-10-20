/*
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:vector_math/vector_math_64.dart';

class AugmentedPage extends StatefulWidget {
  const AugmentedPage({super.key});

  @override
  State<AugmentedPage> createState() => _AugmentedPageState();
}

class _AugmentedPageState extends State<AugmentedPage> {
  ArCoreController? arCoreController;
  Map<int, ArCoreAugmentedImage> augmentedImagesMap = {};

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('AugmentedPage')),
        body: ArCoreView(
          onArCoreViewCreated: _onArCoreViewCreated,
          type: ArCoreViewType.AUGMENTEDIMAGES,
        ),
      ),
    );
  }

  void _onArCoreViewCreated(ArCoreController controller) async {
    arCoreController = controller;
    arCoreController?.onTrackingImage = (augmentedImage) =>
        _handleOnTrackingImage(augmentedImage);
    loadSingleImage();
    //OR
    //loadImagesDatabase();
  }

  loadSingleImage() async {
    final ByteData bytes = await rootBundle.load('assets/two_taka.jpg');
    arCoreController?.loadSingleAugmentedImage(
      bytes: bytes.buffer.asUint8List(),
    );
  }

  loadImagesDatabase() async {
    final ByteData bytes = await rootBundle.load('assets/myimages.imgdb');
    arCoreController?.loadAugmentedImagesDatabase(
      bytes: bytes.buffer.asUint8List(),
    );
  }

  _handleOnTrackingImage(ArCoreAugmentedImage augmentedImage) {
    debugPrint("Tracking Method: ${augmentedImage.trackingMethod.name}");

    switch (augmentedImage.trackingMethod) {
      case TrackingMethod.FULL_TRACKING:
      // Image is being tracked (in focus)
        if (!augmentedImagesMap.containsKey(augmentedImage.index)) {
          augmentedImagesMap[augmentedImage.index] = augmentedImage;
          //_addSphere(augmentedImage);
          //_add3DModel(augmentedImage);
          _add3DModelWithCustomization(augmentedImage);
        }
        break;

      case TrackingMethod.LAST_KNOWN_POSE:
      // Image tracking has stopped completely - remove everything
        _handleImageStoppedTracking(augmentedImage);
        break;

      case TrackingMethod.NOT_TRACKING:
      // Image is temporarily lost but might come back - just hide/fade
        _handleImageLostTracking(augmentedImage);
        break;
    }
  }

  void _handleImageLostTracking(ArCoreAugmentedImage augmentedImage) {
    debugPrint("Image ${augmentedImage.index} NOT_TRACKING");
    // Hide or remove AR objects
    // You might want to fade out objects or show a "lost tracking" indicator
  }

  void _handleImageStoppedTracking(ArCoreAugmentedImage augmentedImage) {
    debugPrint("Image ${augmentedImage.index} LAST_KNOWN_POSE");
    // Remove AR objects completely
    if (augmentedImagesMap.containsKey(augmentedImage.index)) {
      debugPrint("Image ${augmentedImage.index} LAST_KNOWN_POSE_REMOVE");
      augmentedImagesMap.remove(augmentedImage.index);
      arCoreController?.removeNodeWithIndex(augmentedImage.index);
    }
  }
  // Modified method to load 3D GLB model
  Future _add3DModel(ArCoreAugmentedImage augmentedImage) async {
    try {
      // Create a reference node that loads the GLB model
      final node = ArCoreReferenceNode(
        //name: "my_3d_model_${augmentedImage.index}",
        object3DFileName: "assets/models/horse.glb",
        position: Vector3(0, 0, 0), // Position relative to the tracked image
        scale: Vector3(1.0, 1.0, 1.0), // Scale of the model
        rotation: Vector4(0, 0, 0, 0), // Rotation (x, y, z, w quaternion)
      );

      // Add the node to the tracked image
      arCoreController?.addArCoreNodeToAugmentedImage(node, augmentedImage.index);

      debugPrint("3D model loaded successfully for image ${augmentedImage.index}");
    } catch (e) {
      debugPrint("Error loading 3D model: $e");

      // Fallback to a simple shape if GLB loading fails
      _addSphere(augmentedImage);
    }
  }

  // Alternative method with more customization options
  Future _add3DModelWithCustomization(ArCoreAugmentedImage augmentedImage) async {
    try {
      // Scale the model based on the tracked image size
      double modelScale = augmentedImage.extentX; // Adjust multiplier as needed

      final node = ArCoreReferenceNode(
        name: "animated_model_${augmentedImage.index}",
        objectUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Duck/glTF-Binary/Duck.glb",
        //objectUrl: "https://sketchfab-prod-media.s3.amazonaws.com/archives/844ba0cf144a413ea92c779f18912042/glb/d89fccbb65db4484a01834fea2dad6cb/phoenix_bird.glb?AWSAccessKeyId=ASIAZ4EAQ242CZ3FW2EP&Signature=oeGcl70ApQ8N0FF4xUZTApzWqf4%3D&x-amz-security-token=IQoJb3JpZ2luX2VjEE0aCWV1LXdlc3QtMSJIMEYCIQDtrHR5lxK1Dr5OOn7j3HlISUBaa8iIk%2BslbdpCcOmXegIhAMf3f5yfKSr2r8DCQ2TXuyIIQMIz2X6bebM0YP735jvWKroFCLb%2F%2F%2F%2F%2F%2F%2F%2F%2F%2FwEQABoMNjc4ODc0MzcxODkyIgxp1ulyzRRnSKJN9TMqjgX03VKBtrtO1DY%2ByMLahdVip4%2B9H2u80258N6WiHtibjc4dC09Iqy%2F36QRGGGPQ10y9kgcCvkopzRPlqCs6uq0GFghFtfcKlIIfg6Rrc7tUbQQTtoD9YuMFeIlzHLSmJI4YelWdCZ4tXLNvJbUtn1KoRm8CcfP5ry3KFbu72Y66eiM7sJPlf3PwM7b%2FvFbI4atWX0re0HmJcouJQ6VsZO96zVZ9UWWTzAjxjbdv8T4HP9iTyjAb1LeZXH9mD0uqlrM%2B5Gg7vHvAvwE8W%2B06%2FHt6ExlD%2BGBHXa3OTgAuwG1Vd1w8HdFDwOdvIZCwyq8zPSP2PvIy9n2gDVhgaxTTFVMo1g3Nm6wARfZbcaMviaRXXJj6eODUxdpiTe4FeGJ3f8dpth2edLJPoJnbjFHjH3B4CA9EGRRahaNPIE%2FuLr0iSYx%2Fo4CTGBKlMjIl9HoJCQDazcXHnYHxfxQeqUFDusWVPzJNfRZT40LOvM1MUr8pPsqde6NFZF8e7boB5Gti4hxWXCMVPl4RYgXvu%2BYy1P1TGSAFUD3HpH37PRSGcb%2FG8buuplpT2csVUABdU5LayJrY8uYmGSuGSNH57f4UmAjPhhPYqQ8RPKFI0k7RmYjCtT658bQ82JIsySIExb2b7%2FMNtFG4qnja%2BRhIkBdsEE1T0Xx22L0Mujm%2BHA8992lEuUEApZqUBR0EG0N%2F93%2FrH3iEiggqqxy6HFTyjrSjjn%2FkZmZ28pQMVg0NrmpEBjGz8Os2q07iOwy%2B3nluP23m84aEzt4hj3c5aTjNPAWKLptgOstCR8JqrCovN%2FIOOvw%2B%2FzN0%2FY1e90IYepsm9xz0poepUQYfk5%2FxFtnLqy%2FCOI9BwZVZCGQIzvBBpN%2FbMjkw2735xQY6sAE1yw79sFQw2LTT0E3unaXeqNqbMWwnwloDcXTAsIFxupL0rkanGpNqx0qvyKieEVCSACRBqvWwV%2BWuiSFSI83kiKOP2VfDXu41ZcjXeENftIIaENNaNH%2BVT0CbZjhClnxPqGWwJ%2FKdUFYaUcboVWxGnabR5DC9NCZ6UvhCzFrQaC5Qp9crXOAA5naru7USbnwyydHSGRVNK%2BGtAIMDx00zPgi5xm%2FjGccUQr9v%2FZC2GA%3D%3D&Expires=1757308949",
        position: Vector3(0, 0, 0.1), // Slightly above the image
        scale: Vector3(modelScale, modelScale, modelScale),
        rotation: Vector4(1, 0, 0, -1.5708), // Rotate 90 degrees around X-axis
      );

      arCoreController?.addArCoreNodeToAugmentedImage(node, augmentedImage.index);
      debugPrint("3D model loaded successfully for image ${augmentedImage.index}");
    } catch (e) {
      debugPrint("Error loading customized 3D model: $e");
    }
  }


  Future _addSphere(ArCoreAugmentedImage augmentedImage) async {
    //final ByteData textureBytes = await rootBundle.load('assets/two_taka.jpg');
   // final ByteData textureBytes = await rootBundle.load('assets/topolino.jpg');
    final ByteData textureBytes = await rootBundle.load('assets/TocoToucan.gif');
    //final ByteData textureBytes = await rootBundle.load('assets/myimages.imgdb');

    final material = ArCoreMaterial(
      color: Color.fromARGB(120, 66, 134, 244),
      textureBytes: textureBytes.buffer.asUint8List(),
    );
    final sphere = ArCoreSphere(
      materials: [material],
      //radius: augmentedImage.extentX / 2,
      radius: augmentedImage.extentX,
    );
    final cube = ArCoreCube(
      materials: [material],
      size: Vector3(
        augmentedImage.extentX, // width
        0.001, // depth (make it very small, almost flat)
        augmentedImage.extentZ, // height
      ),
    );
    final node = ArCoreNode(shape: cube, position: Vector3(0, -0.1, 0));
    arCoreController?.addArCoreNodeToAugmentedImage(node, augmentedImage.index);
  }

  @override
  void dispose() {
    arCoreController?.dispose();
    super.dispose();
  }
}
*/

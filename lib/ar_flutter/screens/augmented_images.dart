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
          _add3DModel(augmentedImage);
          //_add3DModelWithCustomization(augmentedImage);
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
        object3DFileName: "models/horse.glb",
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
      double modelScale = augmentedImage.extentX * 2.0; // Adjust multiplier as needed

      final node = ArCoreReferenceNode(
        name: "animated_model_${augmentedImage.index}",
        objectUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Duck/glTF-Binary/Duck.glb",
        position: Vector3(0, 0.01, 0), // Slightly above the image
        scale: Vector3(modelScale, modelScale, modelScale),
        rotation: Vector4(1, 0, 0, -1.5708), // Rotate 90 degrees around X-axis
      );

      arCoreController?.addArCoreNodeToAugmentedImage(node, augmentedImage.index);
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

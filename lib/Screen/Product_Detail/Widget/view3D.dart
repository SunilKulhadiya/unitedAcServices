import 'dart:async';

import 'package:websutility_unitedac/appConstants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';


class d3View extends StatefulWidget {
  final String ModelUrl;

  const d3View({Key? key, required this.ModelUrl}) : super(key: key);

  @override
  State<d3View> createState() => _d3View();
}

class _d3View extends State<d3View> {
  late AnimationController buttonController;
  late Animation buttonSqueezeanimation;
  bool modelView = false;
  double progress = 0.0;
  Flutter3DController controller = Flutter3DController();
  String modelUrl = "";


  @override
  void initState() {
    super.initState();
    _startLoading();
  }


  void _startLoading() {
    controller.onModelLoaded.addListener(() {
      debugPrint('model is loaded : ${controller.onModelLoaded.value}');
    });

    print("--- 37 ----------3dView.dart, line 37, widget.ModelUrl.substring(0, 1) : ${widget.ModelUrl.substring(0, 1)}");
    if( widget.ModelUrl.substring(0, 1) == "u") {
      modelUrl = AppConstants.imageSource + widget.ModelUrl;
    }else{
      modelUrl = widget.ModelUrl;
    }
    // Simulate a loading duration (e.g., 5 seconds) and update the progress bar.
    Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        progress += 0.2; // Increment progress by 20% every 500ms
        if (progress >= 1) {
          timer.cancel(); // Stop the timer once progress reaches 100%
          modelView = true; // Show the 3D model after loading completes
        }
      });
    });
  }

  @override
  void dispose() {
    //controller.dispose();  // Dispose the 3D controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("----- 57 --------------------3dView.dart, line 50 , widget.ModelUrl : ${modelUrl}");
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height - 80,
              margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
              // Your main content (e.g., 3D model viewer)

              child: Flutter3DViewer(
                progressBarColor: Colors.blue, // Hide the default progress bar
                controller: controller,
                //src: 'https://sixads.in/LensCart/uploads/media/2024/glb_files/glasses7.glb',
                //src: widget.ModelUrl,  //
                //src: 'assets/images/glb/glasses7.glb'
                src: modelUrl,

                onError: (String error) {
                  debugPrint('model failed to load : $error');
                },
              ),

              // ModelViewer(
              //   src: "https://dataduck.in/app-project/KuwaitOptical/uploads/media/2024/glb_files/glasses6.glb",
              //   alt: "A 3D model of glasses",
              //   ar: true, // Enables Augmented Reality (if supported)
              //   autoRotate: false, // Rotates model automatically
              //   cameraControls: true, // Allows zoom and rotation
              // ),

                ),
            _buildBackButton(),
              // Floating circular progress bar
              if (!modelView)
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7), // Semi-transparent background
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress, // Link the progress
                          strokeWidth: 6,
                          backgroundColor: Colors.grey[300],
                          color: Colors.blue,
                        ),
                        // Text displaying percentage inside the circle
                        Text(
                          "${(progress * 100).toInt()}%",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );

  }


  Widget _buildBackButton() {
    return Positioned(
      top: 40,
      left: 5,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          width: 60,
          height: 60,
          child: Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.black,
          ),
        )
              ),
    );
  }

}



// return Scaffold(
// body: FutureBuilder(
// future: Future.delayed(Duration(seconds: 2)), // Simulate model loading delay
// builder: (context, snapshot) {
// if (snapshot.connectionState == ConnectionState.waiting) {
// return const Center(child: CircularProgressIndicator());
// }
// return Flutter3DViewer(
// controller: controller,
// src: modelUrl,
// );
// },
// ),
// );




// ModelViewer(
//   backgroundColor: Color.fromARGB(0xFF, 0xEE, 0xEE, 0xEE),
//
//   src: widget.ModelUrl,
//   //src: 'https://sixads.in/LensCart/uploads/media/2024/glb_files/glasses7.glb',
//   //src: 'assets/images/glb/glasses9.glb',
//   alt: 'A 3D model of an astronaut',
//   ar: true,
//   autoRotate: true,
//   iosSrc: widget.ModelUrl,
//   disableZoom: false,
// ),

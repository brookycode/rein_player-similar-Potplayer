import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

class NativeBackendVideo extends StatelessWidget {
  const NativeBackendVideo({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NativePlaybackBackendController.to;
    return Obx(() {
      final textureId = controller.textureId.value;
      final filterQuality = VideoProcessingController.displayFilterQuality(
        VideoProcessingController.to.videoDisplayScalingQuality.value,
        nativeTexture: true,
      );
      if (textureId == null) {
        return const ColoredBox(color: Colors.black);
      }
      return LayoutBuilder(
        builder: (context, constraints) => Builder(
          builder: (videoContext) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!videoContext.mounted) return;
              final renderObject = videoContext.findRenderObject();
              if (renderObject is! RenderBox || !renderObject.hasSize) return;
              final origin = renderObject.localToGlobal(Offset.zero);
              final scale = MediaQuery.devicePixelRatioOf(videoContext);
              controller
                  .setVideoOutputRect(
                    x: (origin.dx * scale).round(),
                    y: (origin.dy * scale).round(),
                    width: (constraints.maxWidth * scale).round(),
                    height: (constraints.maxHeight * scale).round(),
                  )
                  .catchError((Object error) {
                    controller.lastError.value =
                        'Could not position the GStreamer video sink: $error';
                  });
            });
            if (controller.externalVideoSinkActive.value) {
              return const SizedBox.expand();
            }
            return Texture(textureId: textureId, filterQuality: filterQuality);
          },
        ),
      );
    });
  }
}

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/playback/controller/aspect_ratio_controller.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/player_frame/controller/navigation_context_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/settings/controller/menu_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/features/playback/views/playback_speed_overlay.dart';
import 'package:rein_player/features/playback/views/native_backend_video.dart';
import 'package:rein_player/features/playback/views/bookmark_overlay.dart';
import 'package:rein_player/features/playback/views/ab_loop_overlay.dart';
import 'package:rein_player/features/playback/views/live_subtitle_overlay.dart';
import 'package:rein_player/features/settings/views/menu/menu_items.dart';
import 'package:rein_player/listeners/scroll_detector.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

import 'no_media_placeholder.dart';

class RpVideoScreen extends StatelessWidget {
  const RpVideoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final videoController = Get.put(VideoAndControlController());

    return Obx(() {
      return ContextMenuRegion(
        contextMenu: createContextMenu(),
        child: MouseRegion(
          cursor: SettingsController.to.hideMouseCursorDuringPlayback.value &&
                  videoController.isVideoPlaying.value
              ? SystemMouseCursors.none
              : MouseCursor.defer,
          onHover: (_) => MainMenuController.to.hideMenu,
          child: ScrollDetector(
            onPointerScroll: VolumeController.to.onScrollUpdateVolume,
            child: Center(
              child: Obx(() {
                final windowActions = WindowActionsController.to;
                final fullscreenKeepAspectRatio =
                    windowActions.isFullScreenMode.value &&
                        !windowActions.isFullscreenStretch.value;
                final fullscreenStretch =
                    windowActions.isFullScreenMode.value &&
                        windowActions.isFullscreenStretch.value;
                return LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    width: fullscreenStretch
                        ? constraints.maxWidth
                        : MediaQuery.of(context).size.width,
                    height: fullscreenStretch
                        ? constraints.maxHeight
                        : MediaQuery.of(context).size.width * 9.0 / 16.0,
                    child: Stack(
                      children: [
                        /// video
                        GestureDetector(
                          onTap: () {
                            NavigationContextController.to.switchToPlayer();
                          },
                          onDoubleTap: () {
                            final doubleClickAction = SettingsController
                                .to.settings.doubleClickAction;

                            if (doubleClickAction ==
                                DoubleClickAction.toggleWindowSize) {
                              WindowActionsController.to.toggleWindowSize();
                            } else {
                              ControlsController.to.pauseOrPlay();
                            }
                          },
                          onTertiaryTapUp: (details) {
                            if (details.kind == PointerDeviceKind.mouse) {
                              WindowActionsController.to.toggleWindowSize();
                            }
                          },
                          onPanUpdate: (details) {
                            if (Get.isRegistered<VideoProcessingController>()) {
                              VideoProcessingController.to
                                  .updateVideo360FromPointer(
                                deltaX: details.delta.dx,
                                deltaY: details.delta.dy,
                              );
                            }
                          },
                          onPanEnd: (_) {
                            if (Get.isRegistered<VideoProcessingController>()) {
                              unawaited(
                                VideoProcessingController.to
                                    .finishVideo360PointerPan(),
                              );
                            }
                          },
                          onPanCancel: () {
                            if (Get.isRegistered<VideoProcessingController>()) {
                              unawaited(
                                VideoProcessingController.to
                                    .finishVideo360PointerPan(),
                              );
                            }
                          },
                          child: Obx(() {
                            final mediaVideo = VideoAndControlController
                                    .to.currentVideoUrl.isEmpty
                                ? const RpNoMediaPlaceholder()
                                : SettingsController
                                            .to.settings.playbackBackend !=
                                        PlaybackBackendKind.mpv
                                    ? const NativeBackendVideo()
                                    : _buildMpvVideo(
                                        videoController,
                                        fullscreenStretch,
                                        fullscreenKeepAspectRatio,
                                      );

                            if (VideoAndControlController
                                .to.currentVideoUrl.isEmpty) {
                              return mediaVideo;
                            }

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final frameSize =
                                    Get.isRegistered<FrameSizeController>()
                                        ? FrameSizeController.to
                                        : null;
                                final margins = frameSize?.effectiveMargins(
                                      fullscreen:
                                          windowActions.isFullScreenMode.value,
                                    ) ??
                                    FrameSizeMargins.defaultValue;
                                final left =
                                    constraints.maxWidth * margins.left / 100;
                                final top =
                                    constraints.maxHeight * margins.top / 100;
                                final right =
                                    constraints.maxWidth * margins.right / 100;
                                final bottom = constraints.maxHeight *
                                    margins.bottom /
                                    100;
                                final transform = frameSize != null &&
                                        frameSize.presentationTransformSupported
                                    ? frameSize.transform
                                    : FrameSizeTransform.defaultValue;

                                return ClipRect(
                                  child: Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      left,
                                      top,
                                      right,
                                      bottom,
                                    ),
                                    child: LayoutBuilder(
                                      builder: (context, contentConstraints) =>
                                          Transform.translate(
                                        offset: Offset(
                                          contentConstraints.maxWidth *
                                              transform.positionX,
                                          contentConstraints.maxHeight *
                                              transform.positionY,
                                        ),
                                        child: Transform.scale(
                                          scaleX: transform.scaleX,
                                          scaleY: transform.scaleY,
                                          child: mediaVideo,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                        ),

                        /// playback speed overlay
                        const PlaybackSpeedOverlay(),

                        /// bookmark overlay
                        const BookmarkOverlay(),

                        /// A-B loop overlay
                        const ABLoopOverlay(),

                        /// real-time generated subtitle overlay
                        const LiveSubtitleOverlay(),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMpvVideo(
    VideoAndControlController videoController,
    bool fullscreenStretch,
    bool fullscreenKeepAspectRatio,
  ) {
    final subtitleController = SubtitleStylingController.to;
    return LayoutBuilder(
      builder: (context, constraints) => Obx(() {
        final processing = VideoProcessingController.to;
        final aspectRatio =
            Platform.isLinux && Get.isRegistered<AspectRatioController>()
                ? AspectRatioController.to.configuration.value
                : AspectRatioConfiguration.defaultValue;
        final extraSubtitlePadding = processing.subtitleOnlyMarginPixels(
          constraints.maxHeight,
        );
        final displayAspectRatio = constraints.maxHeight > 0
            ? constraints.maxWidth / constraints.maxHeight
            : null;
        final effectiveMode = aspectRatio.effectiveMode(
          fullscreenKeepAspectRatio: fullscreenKeepAspectRatio,
          fullscreenStretch: fullscreenStretch,
        );
        final fit = effectiveMode.stretchesToOutput
            ? BoxFit.fill
            : effectiveMode.fillsOutputPreservingAspect
                ? BoxFit.cover
                : BoxFit.contain;
        final outputScale = fullscreenStretch || fullscreenKeepAspectRatio
            ? 1.0
            : aspectRatio.mode.outputScale;
        final video = Video(
          key: ValueKey(
            VideoAndControlController.to.currentVideoUrl,
          ),
          controller: videoController.videoPlayerController,
          controls: NoVideoControls,
          fit: fit,
          aspectRatio: aspectRatio.aspectRatio(
            displayAspectRatio: displayAspectRatio ?? 16 / 9,
          ),
          filterQuality: VideoProcessingController.displayFilterQuality(
            processing.videoDisplayScalingQuality.value,
            nativeTexture: false,
          ),
          subtitleViewConfiguration: SubtitleViewConfiguration(
            padding: subtitleController.getSubtitlePadding(
              additionalBottomPadding: extraSubtitlePadding,
            ),
            style: subtitleController.getSubtitleTextStyle(),
            textAlign: subtitleController.settings.value.textAlign,
          ),
        );
        return outputScale == 1
            ? video
            : ClipRect(
                child: Transform.scale(
                  scale: outputScale,
                  child: video,
                ),
              );
      }),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_dialog.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';

import '../../../utils/constants/rp_colors.dart';
import '../../../utils/localization/locale_keys.dart';

enum _PlaylistBulkAction {
  removeDuplicates,
  removeMissingLocalItems,
  removeAll,
}

class RpVideoCollectionSources extends StatelessWidget {
  const RpVideoCollectionSources({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AlbumContentController.to;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: RpColors.gray_900,
          child: Row(
            children: [
              InkWell(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 29,
                    vertical: 13,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(width: 1, color: RpColors.black),
                      right: BorderSide(width: 0.5, color: RpColors.black),
                      bottom: BorderSide(width: 1, color: RpColors.black),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      LocaleKeys.menuPlaylist.tr,
                      style: Theme.of(context).textTheme.bodySmall!
                          .copyWith(color: RpColors.black_300),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Obx(
                () => IconButton(
                  tooltip: LocaleKeys.playlistSort.tr,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 32,
                  ),
                  icon: Icon(
                    controller.sortAscending.value
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    size: 15,
                    color: RpColors.black_300,
                  ),
                  onPressed:
                      controller.sortCriterion.value ==
                          PlaylistSortCriterion.random
                      ? null
                      : controller.toggleSortDirection,
                ),
              ),
              PopupMenuButton<PlaylistSortCriterion>(
                tooltip: LocaleKeys.playlistSort.tr,
                icon: const Icon(Icons.sort, size: 18),
                onSelected: controller.sortPlaylistContent,
                itemBuilder: (context) => [
                  _sortMenuItem(
                    PlaylistSortCriterion.name,
                    LocaleKeys.playlistSortName.tr,
                  ),
                  _sortMenuItem(
                    PlaylistSortCriterion.extension,
                    LocaleKeys.playlistSortExtension.tr,
                  ),
                  _sortMenuItem(
                    PlaylistSortCriterion.duration,
                    LocaleKeys.playlistSortDuration.tr,
                  ),
                  _sortMenuItem(
                    PlaylistSortCriterion.size,
                    LocaleKeys.playlistSortSize.tr,
                  ),
                  _sortMenuItem(
                    PlaylistSortCriterion.modified,
                    LocaleKeys.playlistSortModified.tr,
                  ),
                  _sortMenuItem(
                    PlaylistSortCriterion.random,
                    LocaleKeys.playlistSortRandom.tr,
                  ),
                ],
              ),
              Obx(
                () => IconButton(
                  tooltip: LocaleKeys.playlistSearch.tr,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 32,
                  ),
                  icon: Icon(
                    controller.isPlaylistSearchVisible.value
                        ? Icons.search_off
                        : Icons.search,
                    size: 17,
                    color: RpColors.black_300,
                  ),
                  onPressed: controller.togglePlaylistSearch,
                ),
              ),
              Obx(
                () => IconButton(
                  tooltip: LocaleKeys.playlistSelectionMode.tr,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 32,
                  ),
                  icon: Icon(
                    controller.isPlaylistSelectionMode.value
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    size: 18,
                    color: RpColors.black_300,
                  ),
                  onPressed: controller.togglePlaylistSelectionMode,
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.playlistAddFiles.tr,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 28,
                  height: 32,
                ),
                icon: const Icon(Icons.add, size: 17),
                onPressed: controller.isReadOnly.value
                    ? null
                    : controller.addLocalFilesToCurrentPlaylist,
              ),
              IconButton(
                tooltip: LocaleKeys.playlistAddFolder.tr,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 28,
                  height: 32,
                ),
                icon: const Icon(Icons.create_new_folder_outlined, size: 17),
                onPressed: controller.isReadOnly.value
                    ? null
                    : controller.addLocalFolderToCurrentPlaylist,
              ),
            ],
          ),
        ),
        Obx(
          () => controller.isPlaylistSearchVisible.value
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.playlistSearchController,
                          onChanged: controller.updatePlaylistSearch,
                          style: Theme.of(context).textTheme.bodySmall,
                          decoration: InputDecoration(
                            hintText: LocaleKeys.playlistSearchHint.tr,
                            isDense: true,
                            prefixIcon: const Icon(Icons.search, size: 16),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 32,
                            ),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: LocaleKeys.close.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 32,
                        ),
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: controller.togglePlaylistSearch,
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Obx(
          () => controller.isPlaylistSelectionMode.value
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Row(
                    children: [
                      Text(
                        LocaleKeys.playlistSelectedCount.trParams({
                          'count': controller.selectedLocations.length
                              .toString(),
                        }),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: LocaleKeys.playlistSelectAllVisible.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.select_all, size: 17),
                        onPressed: controller.selectAllVisibleItems,
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistInvertVisibleSelection.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.flip_to_back, size: 16),
                        onPressed: controller.invertVisibleItemSelection,
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistMoveUp.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.keyboard_arrow_up, size: 17),
                        onPressed: controller.isReadOnly.value
                            ? null
                            : () => controller.moveSelectedInCustomOrder(-1),
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistMoveDown.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down, size: 17),
                        onPressed: controller.isReadOnly.value
                            ? null
                            : () => controller.moveSelectedInCustomOrder(1),
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistCopyLocations.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.copy, size: 16),
                        onPressed: () {
                          final count = controller
                              .copySelectedLocationsToClipboard();
                          if (count > 0) {
                            RpSnackbar.success(
                              message: LocaleKeys.playlistCopiedLocations.tr,
                            );
                          }
                        },
                      ),
                      PopupMenuButton<_PlaylistBulkAction>(
                        tooltip: LocaleKeys.playlistMoreRemoveActions.tr,
                        icon: const Icon(Icons.more_vert, size: 17),
                        onSelected: (action) async {
                          switch (action) {
                            case _PlaylistBulkAction.removeDuplicates:
                              controller
                                  .removeDuplicateEntriesFromCurrentList();
                              break;
                            case _PlaylistBulkAction.removeMissingLocalItems:
                              await controller
                                  .removeMissingLocalItemsFromCurrentList();
                              break;
                            case _PlaylistBulkAction.removeAll:
                              if (controller.currentContent.isEmpty) return;
                              final confirmed = await RpDialog.showConfirmation(
                                context: context,
                                title:
                                    LocaleKeys.playlistRemoveAllConfirmTitle.tr,
                                message: LocaleKeys
                                    .playlistRemoveAllConfirmMessage
                                    .tr,
                                confirmText: LocaleKeys.playlistRemoveAll.tr,
                              );
                              if (confirmed == true) {
                                controller.removeAllFromCurrentList();
                              }
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: _PlaylistBulkAction.removeDuplicates,
                            child: Text(LocaleKeys.playlistRemoveDuplicates.tr),
                          ),
                          PopupMenuItem(
                            value: _PlaylistBulkAction.removeMissingLocalItems,
                            child: Text(
                              LocaleKeys.playlistRemoveMissingLocalItems.tr,
                            ),
                          ),
                          PopupMenuItem(
                            value: _PlaylistBulkAction.removeAll,
                            enabled: controller.currentContent.isNotEmpty,
                            child: Text(LocaleKeys.playlistRemoveAll.tr),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistRemoveSelected.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(Icons.playlist_remove, size: 17),
                        onPressed: controller.selectedLocations.isEmpty
                            ? null
                            : controller.removeSelectedFromCurrentList,
                      ),
                      IconButton(
                        tooltip: LocaleKeys.playlistRemoveUnselected.tr,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 30,
                        ),
                        icon: const Icon(
                          Icons.indeterminate_check_box,
                          size: 16,
                        ),
                        onPressed: controller.selectedLocations.isEmpty
                            ? null
                            : controller.removeUnselectedFromCurrentList,
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  PopupMenuItem<PlaylistSortCriterion> _sortMenuItem(
    PlaylistSortCriterion criterion,
    String label,
  ) {
    return PopupMenuItem(
      value: criterion,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: AlbumContentController.to.sortCriterion.value == criterion
                ? const Icon(Icons.check, size: 16)
                : null,
          ),
          Text(label),
        ],
      ),
    );
  }
}

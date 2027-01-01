class LocaleKeys {
  LocaleKeys._();

  // Common
  static const success = 'common.success';
  static const error = 'common.error';
  static const info = 'common.info';
  static const warning = 'common.warning';
  static const close = 'common.close';
  static const cancel = 'common.cancel';
  static const confirm = 'common.confirm';
  static const ok = 'common.ok';
  static const save = 'common.save';
  static const delete = 'common.delete';
  static const clearAll = 'common.clearAll';
  static const copied = 'common.copied';
  static const copiedToClipboard = 'common.copiedToClipboard';
  static const noVideoPlaying = 'common.noVideoPlaying';
  static const noSegmentsToClear = 'common.noSegmentsToClear';

  // Menu
  static const menuNavigate = 'menu.navigate';
  static const menuOpenFile = 'menu.openFile';
  static const menuOpenRemote = 'menu.openRemote';
  static const menuLoadSubtitle = 'menu.loadSubtitle';
  static const menuReloadSubtitle = 'menu.reloadSubtitle';
  static const menuOpenScreenCapture = 'menu.openScreenCapture';
  static const menuOpenLiveScreenCapture = 'menu.openLiveScreenCapture';
  static const menuConnect = 'menu.connect';
  static const remoteConnectionName = 'remote.connectionName';
  static const remoteHostRootPath = 'remote.hostRootPath';
  static const remoteUsername = 'remote.username';
  static const remotePassword = 'remote.password';
  static const remotePort = 'remote.port';
  static const remoteSsl = 'remote.ssl';
  static const remotePassive = 'remote.passive';
  static const remoteInvalidPort = 'remote.invalidPort';
  static const remoteInvalidAddress = 'remote.invalidAddress';
  static const remoteCredentialStoreFailed = 'remote.credentialStoreFailed';
  static const remoteConnectionFailed = 'remote.connectionFailed';
  static const remoteS3Bucket = 'remote.s3Bucket';
  static const remoteS3Endpoint = 'remote.s3Endpoint';
  static const remoteS3Region = 'remote.s3Region';
  static const remoteS3AccessKey = 'remote.s3AccessKey';
  static const remoteS3SecretKey = 'remote.s3SecretKey';
  static const remoteS3CredentialHint = 'remote.s3CredentialHint';
  static const remoteRcloneName = 'remote.rcloneName';
  static const remotePathPrefix = 'remote.pathPrefix';
  static const openUrlInvalid = 'openUrl.invalid';
  static const openUrlInvalidHost = 'openUrl.invalidHost';
  static const openUrlRememberHistory = 'openUrl.rememberHistory';
  static const openUrlStoreOnlyEntered = 'openUrl.storeOnlyEntered';
  static const openUrlProcessSubtitles = 'openUrl.processSubtitles';
  static const openUrlAutoPasteClipboard = 'openUrl.autoPasteClipboard';
  static const openUrlRecent = 'openUrl.recent';
  static const openUrlDeleteSelected = 'openUrl.deleteSelected';
  static const openUrlClearHistory = 'openUrl.clearHistory';
  static const openUrlFileList = 'openUrl.fileList';
  static const openUrlRecentList = 'openUrl.recentList';
  static const openUrlOpenFileLocation = 'openUrl.openFileLocation';
  static const openUrlCouldNotOpenLocation = 'openUrl.couldNotOpenLocation';
  static const menuDefaultOpenAction = 'menu.defaultOpenAction';
  static const menuDefaultOpenFiles = 'menu.defaultOpenFiles';
  static const menuDefaultOpenUrl = 'menu.defaultOpenUrl';
  static const menuDefaultOpenFolder = 'menu.defaultOpenFolder';
  static const menuDefaultOpenNavigator = 'menu.defaultOpenNavigator';
  static const menuOpenFileFilter = 'menu.openFileFilter';
  static const openFilterSupported = 'openFilter.supported';
  static const openFilterVideo = 'openFilter.video';
  static const openFilterAudio = 'openFilter.audio';
  static const openFilterPlaylists = 'openFilter.playlists';
  static const openFilterAll = 'openFilter.all';
  static const openOptionSelected = 'openOption.selected';
  static const openFolderIncludeSubfolders = 'openFolder.includeSubfolders';
  static const openFolderSelect = 'openFolder.select';
  static const openFolderListFailed = 'openFolder.listFailed';
  static const menuOpenVideoDevice = 'menu.openVideoDevice';
  static const menuOpenAnalogTv = 'menu.openAnalogTv';
  static const menuOpenDigitalTv = 'menu.openDigitalTv';
  static const menuOpenIptv = 'menu.openIptv';
  static const iptvTitle = 'iptv.title';
  static const iptvM3uUrl = 'iptv.m3uUrl';
  static const iptvPlaylistFile = 'iptv.playlistFile';
  static const iptvXtream = 'iptv.xtream';
  static const iptvServer = 'iptv.server';
  static const iptvUsername = 'iptv.username';
  static const iptvPassword = 'iptv.password';
  static const iptvEpg = 'iptv.epg';
  static const iptvLoad = 'iptv.load';
  static const iptvLoading = 'iptv.loading';
  static const iptvNoChannels = 'iptv.noChannels';
  static const iptvNow = 'iptv.now';
  static const iptvNext = 'iptv.next';
  static const iptvSourceRequired = 'iptv.sourceRequired';
  static const iptvLoadFailed = 'iptv.loadFailed';
  static const iptvPlaybackFailed = 'iptv.playbackFailed';
  static const menuOpenDvd = 'menu.openDvd';
  static const menuOpenBluRay = 'menu.openBluRay';
  static const menuOpenDvdFiles = 'menu.openDvdFiles';
  static const menuOpenBluRayFiles = 'menu.openBluRayFiles';
  static const menuOpenDiscFolder = 'menu.openDiscFolder';
  static const menuOpenDvdIso = 'menu.openDvdIso';
  static const menuOpenBluRayIso = 'menu.openBluRayIso';
  static const linuxMediaInputOnly = 'linuxMediaInput.only';
  static const linuxVideoDeviceNote = 'linuxMediaInput.videoDeviceNote';
  static const linuxAnalogTunerNote = 'linuxMediaInput.analogTunerNote';
  static const linuxNoVideoDevices = 'linuxMediaInput.noVideoDevices';
  static const linuxNoAnalogTuners = 'linuxMediaInput.noAnalogTuners';
  static const linuxNoOpticalDevices = 'linuxMediaInput.noOpticalDevices';
  static const linuxDeviceSettings = 'linuxMediaInput.deviceSettings';
  static const linuxDiscSettings = 'linuxMediaInput.discSettings';
  static const linuxDiscNavigation = 'linuxMediaInput.discNavigation';
  static const linuxDiscNavigationUnavailable =
      'linuxMediaInput.discNavigationUnavailable';
  static const linuxDiscNavigationFailed =
      'linuxMediaInput.discNavigationFailed';
  static const linuxDiscNavigationMenu = 'linuxMediaInput.discNavigationMenu';
  static const linuxDiscNavigationTitleMenu =
      'linuxMediaInput.discNavigationTitleMenu';
  static const linuxDiscNavigationPopup = 'linuxMediaInput.discNavigationPopup';
  static const linuxDiscNavigationPrevious =
      'linuxMediaInput.discNavigationPrevious';
  static const linuxDiscNavigationSelect =
      'linuxMediaInput.discNavigationSelect';
  static const linuxDiscNavigationUp = 'linuxMediaInput.discNavigationUp';
  static const linuxDiscNavigationDown = 'linuxMediaInput.discNavigationDown';
  static const linuxDiscNavigationLeft = 'linuxMediaInput.discNavigationLeft';
  static const linuxDiscNavigationRight = 'linuxMediaInput.discNavigationRight';
  static const linuxDiscAudioLanguages = 'linuxMediaInput.discAudioLanguages';
  static const linuxDiscAudioLanguagesHelp =
      'linuxMediaInput.discAudioLanguagesHelp';
  static const linuxDiscSubtitlesEnabled =
      'linuxMediaInput.discSubtitlesEnabled';
  static const linuxDiscSubtitlesHelp = 'linuxMediaInput.discSubtitlesHelp';
  static const linuxDiscBluRayMinimumTitleLength =
      'linuxMediaInput.discBluRayMinimumTitleLength';
  static const linuxDiscBluRayMinimumTitleLengthHelp =
      'linuxMediaInput.discBluRayMinimumTitleLengthHelp';
  static const linuxDiscBluRayMinimumTitleLengthInvalid =
      'linuxMediaInput.discBluRayMinimumTitleLengthInvalid';
  static const linuxDiscSelectMainBluRayPlaylist =
      'linuxMediaInput.discSelectMainBluRayPlaylist';
  static const linuxDiscSelectMainBluRayPlaylistHelp =
      'linuxMediaInput.discSelectMainBluRayPlaylistHelp';
  static const linuxDiscPromptForBluRayPlaylist =
      'linuxMediaInput.discPromptForBluRayPlaylist';
  static const linuxDiscPromptForBluRayPlaylistHelp =
      'linuxMediaInput.discPromptForBluRayPlaylistHelp';
  static const linuxBluRayPlaylistNavigatorTitle =
      'linuxMediaInput.bluRayPlaylistNavigatorTitle';
  static const linuxBluRayPlaylistNavigatorItem =
      'linuxMediaInput.bluRayPlaylistNavigatorItem';
  static const linuxBluRayPlaylistNavigatorEmpty =
      'linuxMediaInput.bluRayPlaylistNavigatorEmpty';
  static const linuxBluRayPlaylistNavigatorFailed =
      'linuxMediaInput.bluRayPlaylistNavigatorFailed';
  static const linuxBluRayMainTitle = 'linuxMediaInput.bluRayMainTitle';
  static const linuxDiscResumeBehavior = 'linuxMediaInput.discResumeBehavior';
  static const linuxDiscResumeAutomatic = 'linuxMediaInput.discResumeAutomatic';
  static const linuxDiscResumePrompt = 'linuxMediaInput.discResumePrompt';
  static const linuxDiscStartFromBeginning =
      'linuxMediaInput.discStartFromBeginning';
  static const linuxDiscResumePromptTitle =
      'linuxMediaInput.discResumePromptTitle';
  static const linuxDiscResumePromptMessage =
      'linuxMediaInput.discResumePromptMessage';
  static const linuxDiscResumeNow = 'linuxMediaInput.discResumeNow';
  static const linuxDiscStartOver = 'linuxMediaInput.discStartOver';
  static const linuxDiscSettingsSaved = 'linuxMediaInput.discSettingsSaved';
  static const linuxDeviceDriver = 'linuxMediaInput.deviceDriver';
  static const linuxNoAdjustableControls =
      'linuxMediaInput.noAdjustableControls';
  static const linuxVideoFormats = 'linuxMediaInput.videoFormats';
  static const linuxNoVideoFormats = 'linuxMediaInput.noVideoFormats';
  static const linuxVideoFormatsUnavailable =
      'linuxMediaInput.videoFormatsUnavailable';
  static const linuxSelectVideoFormat = 'linuxMediaInput.selectVideoFormat';
  static const linuxApplyVideoFormat = 'linuxMediaInput.applyVideoFormat';
  static const linuxVideoFormatApplied = 'linuxMediaInput.videoFormatApplied';
  static const linuxVideoFormatSetFailed =
      'linuxMediaInput.videoFormatSetFailed';
  static const linuxPreviewAudio = 'linuxMediaInput.previewAudio';
  static const linuxEnableV4l2Timeshift = 'linuxMediaInput.enableV4l2Timeshift';
  static const linuxTimeshiftAudio = 'linuxMediaInput.timeshiftAudio';
  static const linuxAudioCaptureSource = 'linuxMediaInput.audioCaptureSource';
  static const linuxNoAudioCaptureDevices =
      'linuxMediaInput.noAudioCaptureDevices';
  static const linuxAudioCaptureUnavailable =
      'linuxMediaInput.audioCaptureUnavailable';
  static const linuxAudioCaptureRequiresGStreamer =
      'linuxMediaInput.audioCaptureRequiresGStreamer';
  static const linuxDeviceControlsUnavailable =
      'linuxMediaInput.deviceControlsUnavailable';
  static const linuxControlSetFailed = 'linuxMediaInput.controlSetFailed';
  static const linuxTunerFrequency = 'linuxMediaInput.tunerFrequency';
  static const linuxSetTunerFrequency = 'linuxMediaInput.setTunerFrequency';
  static const linuxNoDvbFrontends = 'linuxDvb.noFrontends';
  static const linuxDvbDevice = 'linuxDvb.device';
  static const linuxDvbFrontend = 'linuxDvb.frontend';
  static const linuxNoDvbScanTables = 'linuxDvb.noScanTables';
  static const linuxSelectDvbScanTable = 'linuxDvb.selectScanTable';
  static const linuxChooseDvbScanTable = 'linuxDvb.chooseScanTable';
  static const linuxDvbScan = 'linuxDvb.scan';
  static const linuxDvbScanning = 'linuxDvb.scanning';
  static const linuxDvbChannels = 'linuxDvb.channels';
  static const linuxDvbSavedScans = 'linuxDvb.savedScans';
  static const linuxDvbNoChannels = 'linuxDvb.noChannels';
  static const linuxDvbScanFailed = 'linuxDvb.scanFailed';
  static const linuxDvbScanHint = 'linuxDvb.scanHint';
  static const linuxDvbTimeshiftFailed = 'linuxDvb.timeshiftFailed';
  static const linuxDvbTimeshiftStarting = 'linuxDvb.timeshiftStarting';
  static const linuxDvbNoServiceId = 'linuxDvb.noServiceId';
  static const linuxDvbProgramGuide = 'linuxDvb.programGuide';
  static const linuxDvbNoEpgEvents = 'linuxDvb.noEpgEvents';
  static const linuxDvbEpgWaiting = 'linuxDvb.epgWaiting';
  static const linuxDvbContentCodes = 'linuxDvb.contentCodes';
  static const linuxDvbParentalRatings = 'linuxDvb.parentalRatings';
  static const linuxMediaInputFailed = 'linuxMediaInput.failed';
  static const subtitleBackendRequired = 'subtitle.backendRequired';
  static const subtitleLoadFailed = 'subtitle.loadFailed';
  static const subtitleCombineSelectTwo = 'subtitle.combineSelectTwo';
  static const subtitleTrackBackendRequired = 'subtitle.trackBackendRequired';
  static const subtitleOperationFailed = 'subtitle.operationFailed';
  static const subtitleTrackChanged = 'subtitle.trackChanged';
  static const subtitleTrackFallback = 'subtitle.trackFallback';
  static const subtitleSyncUpdated = 'subtitle.syncUpdated';
  static const subtitleEditorTitle = 'subtitle.editor.title';
  static const subtitleBrowserTitle = 'subtitle.browser.title';
  static const subtitleBrowserOpen = 'subtitle.browser.open';
  static const subtitleBrowserSearch = 'subtitle.browser.search';
  static const subtitleBrowserHelp = 'subtitle.browser.help';
  static const subtitleBrowserNoFile = 'subtitle.browser.noFile';
  static const subtitleEditorOpen = 'subtitle.editor.open';
  static const subtitleEditorAddCue = 'subtitle.editor.addCue';
  static const subtitleEditorDeleteCue = 'subtitle.editor.deleteCue';
  static const subtitleEditorShiftAll = 'subtitle.editor.shiftAll';
  static const subtitleEditorShiftOffset = 'subtitle.editor.shiftOffset';
  static const subtitleEditorShiftOffsetHelp =
      'subtitle.editor.shiftOffsetHelp';
  static const subtitleEditorShiftOffsetInvalid =
      'subtitle.editor.shiftOffsetInvalid';
  static const subtitleEditorShiftInvalid = 'subtitle.editor.shiftInvalid';
  static const subtitleEditorStart = 'subtitle.editor.start';
  static const subtitleEditorEnd = 'subtitle.editor.end';
  static const subtitleEditorText = 'subtitle.editor.text';
  static const subtitleEditorNoCues = 'subtitle.editor.noCues';
  static const subtitleEditorDiscardChanges = 'subtitle.editor.discardChanges';
  static const subtitleEditorOpenFailed = 'subtitle.editor.openFailed';
  static const subtitleEditorSaveFailed = 'subtitle.editor.saveFailed';
  static const subtitleEditorInvalidTime = 'subtitle.editor.invalidTime';
  static const subtitleEditorCueNumber = 'subtitle.editor.cueNumber';
  static const subtitleEditorSaveAs = 'subtitle.editor.saveAs';
  static const subtitleEditorSaved = 'subtitle.editor.saved';
  static const subtitleOnlineSearchTitle = 'subtitle.online.searchTitle';
  static const subtitleOnlineQuery = 'subtitle.online.query';
  static const subtitleOnlineLanguage = 'subtitle.online.language';
  static const subtitleOnlineLanguageHint = 'subtitle.online.languageHint';
  static const subtitleOnlineSearch = 'subtitle.online.search';
  static const subtitleOnlineHashSearchHelp = 'subtitle.online.hashSearchHelp';
  static const subtitleOnlineNoResults = 'subtitle.online.noResults';
  static const subtitleOnlineDownload = 'subtitle.online.download';
  static const subtitleOnlineSettings = 'subtitle.online.settings';
  static const subtitleOnlineApiKey = 'subtitle.online.apiKey';
  static const subtitleOnlineUsername = 'subtitle.online.username';
  static const subtitleOnlinePassword = 'subtitle.online.password';
  static const subtitleOnlineSettingsSaved = 'subtitle.online.settingsSaved';
  static const subtitleOnlineFailed = 'subtitle.online.failed';
  static const subtitleOnlineManualSites = 'subtitle.online.manualSites';
  static const subtitleTranslationManualSites =
      'subtitle.translation.manualSites';
  static const subtitleManualSitesNotice = 'subtitle.manualSites.notice';
  static const subtitleManualOpenWebsite = 'subtitle.manualSites.openWebsite';
  static const subtitleManualOpenFailed = 'subtitle.manualSites.openFailed';
  static const subtitleTranslationTitle = 'subtitle.translation.title';
  static const subtitleTranslationProvider = 'subtitle.translation.provider';
  static const subtitleTranslationSource = 'subtitle.translation.source';
  static const subtitleTranslationTarget = 'subtitle.translation.target';
  static const subtitleTranslationApiKey = 'subtitle.translation.apiKey';
  static const subtitleTranslationEndpoint = 'subtitle.translation.endpoint';
  static const subtitleTranslationModel = 'subtitle.translation.model';
  static const subtitleTranslationRegion = 'subtitle.translation.region';
  static const subtitleTranslationFolderId = 'subtitle.translation.folderId';
  static const subtitleTranslationTranslate = 'subtitle.translation.translate';
  static const subtitleTranslationManualHelp =
      'subtitle.translation.manualHelp';
  static const subtitleTranslationDeepLHelp = 'subtitle.translation.deeplHelp';
  static const subtitleTranslationNaverUnavailable =
      'subtitle.translation.naverUnavailable';
  static const subtitleTranslationFailed = 'subtitle.translation.failed';
  static const subtitleTranscriptionTitle = 'subtitle.transcription.title';
  static const subtitleTranscriptionEngine = 'subtitle.transcription.engine';
  static const subtitleTranscriptionMedia = 'subtitle.transcription.media';
  static const subtitleTranscriptionAudio = 'subtitle.transcription.audio';
  static const subtitleTranscriptionAudioAutomatic =
      'subtitle.transcription.audioAutomatic';
  static const subtitleTranscriptionAudioTrack =
      'subtitle.transcription.audioTrack';
  static const subtitleTranscriptionInspectAudio =
      'subtitle.transcription.inspectAudio';
  static const subtitleTranscriptionWhisper = 'subtitle.transcription.whisper';
  static const subtitleTranscriptionWhisperCpu =
      'subtitle.transcription.whisperCpu';
  static const subtitleTranscriptionWhisperBlas =
      'subtitle.transcription.whisperBlas';
  static const subtitleTranscriptionWhisperVulkan =
      'subtitle.transcription.whisperVulkan';
  static const subtitleTranscriptionWhisperCuda =
      'subtitle.transcription.whisperCuda';
  static const subtitleTranscriptionCustom = 'subtitle.transcription.custom';
  static const subtitleTranscriptionOpenAi = 'subtitle.transcription.openAi';
  static const subtitleTranscriptionExecutable =
      'subtitle.transcription.executable';
  static const subtitleTranscriptionModel = 'subtitle.transcription.model';
  static const subtitleTranscriptionArguments =
      'subtitle.transcription.arguments';
  static const subtitleTranscriptionArgumentsHelp =
      'subtitle.transcription.argumentsHelp';
  static const subtitleTranscriptionLanguage =
      'subtitle.transcription.language';
  static const subtitleTranscriptionModelVariant =
      'subtitle.transcription.modelVariant';
  static const subtitleTranscriptionModelHelp =
      'subtitle.transcription.modelHelp';
  static const subtitleTranscriptionBackendHelp =
      'subtitle.transcription.backendHelp';
  static const subtitleTranscriptionRealtimeHelp =
      'subtitle.transcription.realtimeHelp';
  static const subtitleTranscriptionRealtimeStart =
      'subtitle.transcription.realtimeStart';
  static const subtitleTranscriptionRealtimeStop =
      'subtitle.transcription.realtimeStop';
  static const subtitleTranscriptionRealtimeSave =
      'subtitle.transcription.realtimeSave';
  static const subtitleTranscriptionRealtimeRunning =
      'subtitle.transcription.realtimeRunning';
  static const subtitleTranscriptionRealtimeLagging =
      'subtitle.transcription.realtimeLagging';
  static const subtitleTranscriptionRealtimeComplete =
      'subtitle.transcription.realtimeComplete';
  static const subtitleTranscriptionApiKey = 'subtitle.transcription.apiKey';
  static const subtitleTranscriptionRemoteConsent =
      'subtitle.transcription.remoteConsent';
  static const subtitleTranscriptionGenerate =
      'subtitle.transcription.generate';
  static const subtitleTranscriptionSaved = 'subtitle.transcription.saved';
  static const subtitleTranscriptionFailed = 'subtitle.transcription.failed';
  static const snackSubtitleCombined = 'snack.subtitleCombined';
  static const snackNoSupportedFilesToOpen = 'snack.noSupportedFilesToOpen';
  static const openPlaylistTooLarge = 'open.playlistTooLarge';
  static const openPlaylistReadFailed = 'open.playlistReadFailed';
  static const menuAlbumFavorites = 'menu.albumFavorites';
  static const menuAddCurrentItemToFavorites = 'menu.addCurrentItemToFavorites';
  static const menuAddCurrentFolderToFavorites =
      'menu.addCurrentFolderToFavorites';
  static const menuEditFavorites = 'menu.editFavorites';
  static const favoriteEditorTitle = 'favorite.editorTitle';
  static const favoriteEditorEmpty = 'favorite.editorEmpty';
  static const favoriteTitle = 'favorite.title';
  static const favoritePath = 'favorite.path';
  static const favoriteAddFiles = 'favorite.addFiles';
  static const favoriteAddFolder = 'favorite.addFolder';
  static const favoriteAddUrl = 'favorite.addUrl';
  static const favoriteEdit = 'favorite.edit';
  static const favoriteMoveUp = 'favorite.moveUp';
  static const favoriteMoveDown = 'favorite.moveDown';
  static const favoriteAddToPlaylist = 'favorite.addToPlaylist';
  static const favoritePlay = 'favorite.play';
  static const favoriteRename = 'favorite.rename';
  static const favoriteName = 'favorite.name';
  static const favoriteNameRequired = 'favorite.nameRequired';
  static const favoriteInvalidUrl = 'favorite.invalidUrl';
  static const favoriteAlreadyExists = 'favorite.alreadyExists';
  static const favoriteActionFailed = 'favorite.actionFailed';
  static const menuTools = 'menu.tools';
  static const menuBrowserWindow = 'menu.browserWindow';
  static const menuCaptureFullScreen = 'menu.captureFullScreen';
  static const menuCaptureVideoFrame = 'menu.captureVideoFrame';
  static const menuCopyVideoFrameToClipboard = 'menu.copyVideoFrameToClipboard';
  static const menuVideoFrameImageFormat = 'menu.videoFrameImageFormat';
  static const videoFrameImageFormatPng = 'capture.videoFrameImageFormatPng';
  static const videoFrameImageFormatJpeg = 'capture.videoFrameImageFormatJpeg';
  static const videoFrameImageFormatBmp = 'capture.videoFrameImageFormatBmp';
  static const videoFrameImageFormatWebp = 'capture.videoFrameImageFormatWebp';
  static const videoFrameImageFormatSaveFailed =
      'capture.videoFrameImageFormatSaveFailed';
  static const menuCaptureVideoFrameSequence = 'menu.captureVideoFrameSequence';
  static const menuCreateVideoThumbnailSheet = 'menu.createVideoThumbnailSheet';
  static const menuStartStreamRecording = 'menu.startStreamRecording';
  static const menuStopStreamRecording = 'menu.stopStreamRecording';
  static const menuCaptureArea1 = 'menu.captureArea1';
  static const menuCaptureArea2 = 'menu.captureArea2';
  static const menuSelectCaptureArea1 = 'menu.selectCaptureArea1';
  static const menuSelectCaptureArea2 = 'menu.selectCaptureArea2';
  static const menuCapturePip = 'menu.capturePip';
  static const menuOpenLivePipCapture = 'menu.openLivePipCapture';
  static const menuCapturePipArea1 = 'menu.capturePipArea1';
  static const menuCapturePipArea2 = 'menu.capturePipArea2';
  static const menuScreenCaptureSettings = 'menu.screenCaptureSettings';
  static const browserWindowTitle = 'browser.windowTitle';
  static const browserAddress = 'browser.address';
  static const browserInvalidAddress = 'browser.invalidAddress';
  static const browserCancel = 'browser.cancel';
  static const browserOpen = 'browser.open';
  static const browserOpenFailed = 'browser.openFailed';
  static const captureSelectOnScreen = 'capture.selectOnScreen';
  static const captureUsePip = 'capture.usePip';
  static const captureSettingsSaved = 'capture.settingsSaved';
  static const captureSettingsSave = 'capture.settingsSave';
  static const captureAreaDisableValidation = 'capture.areaDisableValidation';
  static const captureAreaNumberValidation = 'capture.areaNumberValidation';
  static const captureOutputFolder = 'capture.outputFolder';
  static const captureOutputFolderHint = 'capture.outputFolderHint';
  static const captureChooseOutputFolder = 'capture.chooseOutputFolder';
  static const captureAreaCoordinatesHelp = 'capture.areaCoordinatesHelp';
  static const captureLiveSettingsTitle = 'capture.liveSettingsTitle';
  static const captureLiveFrameRate = 'capture.liveFrameRate';
  static const captureLiveSmoothingEnabled = 'capture.liveSmoothingEnabled';
  static const captureLiveIncludeCursor = 'capture.liveIncludeCursor';
  static const captureLiveSplitEnabled = 'capture.liveSplitEnabled';
  static const captureLiveSettingsHelp = 'capture.liveSettingsHelp';
  static const capturePipPrimaryScreen = 'capture.pipPrimaryScreen';
  static const capturePipPrimaryAreaSelected = 'capture.pipPrimaryAreaSelected';
  static const capturePipWindowSize = 'capture.pipWindowSize';
  static const capturePipHorizontalPosition = 'capture.pipHorizontalPosition';
  static const capturePipVerticalPosition = 'capture.pipVerticalPosition';
  static const captureLivePipHelp = 'capture.livePipHelp';
  static const captureSelectionTitle = 'capture.selectionTitle';
  static const captureSelectionInstructions = 'capture.selectionInstructions';
  static const captureSelectionLoadFailed = 'capture.selectionLoadFailed';
  static const captureUseSelection = 'capture.useSelection';
  static const captureAreaSaved = 'capture.areaSaved';
  static const capturePipDisabled = 'capture.pipDisabled';
  static const capturePipConfigureAreas = 'capture.pipConfigureAreas';
  static const capturePipSaved = 'capture.pipSaved';
  static const capturePipFailed = 'capture.pipFailed';
  static const captureAreaSelectionFailed = 'capture.areaSelectionFailed';
  static const captureAreaSelectionUnsupported =
      'capture.areaSelectionUnsupported';
  static const capturePipUnsupported = 'capture.pipUnsupported';
  static const videoFrameSaved = 'capture.videoFrameSaved';
  static const videoFrameCaptureFailed = 'capture.videoFrameCaptureFailed';
  static const videoFrameCopiedToClipboard =
      'capture.videoFrameCopiedToClipboard';
  static const videoFrameClipboardFailed = 'capture.videoFrameClipboardFailed';
  static const videoFrameClipboardCleanupFailed =
      'capture.videoFrameClipboardCleanupFailed';
  static const videoFrameSequenceSaved = 'capture.videoFrameSequenceSaved';
  static const videoFrameSequenceFailed = 'capture.videoFrameSequenceFailed';
  static const videoFrameSequenceNeedsPlayback =
      'capture.videoFrameSequenceNeedsPlayback';
  static const menuVideoFrameSequenceSettings =
      'menu.videoFrameSequenceSettings';
  static const videoFrameSequenceSettingsTitle =
      'capture.videoFrameSequenceSettingsTitle';
  static const videoFrameSequenceCount = 'capture.videoFrameSequenceCount';
  static const videoFrameSequenceInterval =
      'capture.videoFrameSequenceInterval';
  static const videoFrameSequenceIntervalMode =
      'capture.videoFrameSequenceIntervalMode';
  static const videoFrameSequenceIntervalMilliseconds =
      'capture.videoFrameSequenceIntervalMilliseconds';
  static const videoFrameSequenceIntervalFrames =
      'capture.videoFrameSequenceIntervalFrames';
  static const videoFrameSequenceFrameModeMpvOnly =
      'capture.videoFrameSequenceFrameModeMpvOnly';
  static const videoFrameSequenceFilenameConflict =
      'capture.videoFrameSequenceFilenameConflict';
  static const videoFrameSequenceFilenameTemplate =
      'capture.videoFrameSequenceFilenameTemplate';
  static const videoFrameSequenceFilenameTemplateHelp =
      'capture.videoFrameSequenceFilenameTemplateHelp';
  static const videoFrameSequenceFilenameTemplateValidation =
      'capture.videoFrameSequenceFilenameTemplateValidation';
  static const videoFrameSequenceCountValidation =
      'capture.videoFrameSequenceCountValidation';
  static const videoFrameSequenceIntervalValidation =
      'capture.videoFrameSequenceIntervalValidation';
  static const videoFrameSequenceFrameIntervalValidation =
      'capture.videoFrameSequenceFrameIntervalValidation';
  static const videoFrameSequenceSettingsSaved =
      'capture.videoFrameSequenceSettingsSaved';
  static const videoFrameSequenceSettingsFailed =
      'capture.videoFrameSequenceSettingsFailed';
  static const videoThumbnailSheetSaved = 'capture.videoThumbnailSheetSaved';
  static const videoThumbnailSheetFailed = 'capture.videoThumbnailSheetFailed';
  static const videoThumbnailRestoreFailed =
      'capture.videoThumbnailRestoreFailed';
  static const menuVideoThumbnailSettings = 'menu.videoThumbnailSettings';
  static const videoThumbnailSettingsTitle =
      'capture.videoThumbnailSettingsTitle';
  static const videoThumbnailSheetWidth = 'capture.videoThumbnailSheetWidth';
  static const videoThumbnailSheetColumns =
      'capture.videoThumbnailSheetColumns';
  static const videoThumbnailSheetMargin = 'capture.videoThumbnailSheetMargin';
  static const videoThumbnailSheetShowTimestamps =
      'capture.videoThumbnailSheetShowTimestamps';
  static const videoThumbnailSheetShowMediaName =
      'capture.videoThumbnailSheetShowMediaName';
  static const videoThumbnailSheetLabelFontSize =
      'capture.videoThumbnailSheetLabelFontSize';
  static const videoThumbnailSheetBoldLabels =
      'capture.videoThumbnailSheetBoldLabels';
  static const videoThumbnailSheetShowPlayerMark =
      'capture.videoThumbnailSheetShowPlayerMark';
  static const videoThumbnailSettingsValidation =
      'capture.videoThumbnailSettingsValidation';
  static const videoThumbnailSettingsSaved =
      'capture.videoThumbnailSettingsSaved';
  static const videoThumbnailSettingsFailed =
      'capture.videoThumbnailSettingsFailed';
  static const videoRecordingUnsupported = 'recording.unsupported';
  static const videoRecordingNoMedia = 'recording.noMedia';
  static const videoRecordingStarted = 'recording.started';
  static const videoRecordingStopped = 'recording.stopped';
  static const videoRecordingStoppedSegments = 'recording.stoppedSegments';
  static const videoRecordingCaution = 'recording.caution';
  static const videoRecordingSourceCaution = 'recording.sourceCaution';
  static const videoRecordingAudioOnlyCaution = 'recording.audioOnlyCaution';
  static const videoRecordingNotStarted = 'recording.notStarted';
  static const videoRecordingStartFailed = 'recording.startFailed';
  static const videoRecordingStopFailed = 'recording.stopFailed';
  static const menuVideoRecordingCodec = 'recording.codec';
  static const menuVideoRecordingCodecCopy = 'recording.codecCopy';
  static const menuVideoRecordingCodecMpeg4 = 'recording.codecMpeg4';
  static const menuVideoRecordingCodecH264 = 'recording.codecH264';
  static const menuVideoRecordingAudioOnly = 'recording.audioOnly';
  static const menuStartAudioOnlyRecording = 'recording.startAudioOnly';
  static const menuVideoRecordingSegments = 'recording.segments';
  static const menuVideoRecordingSegmentsOff = 'recording.segmentsOff';
  static const menuVideoRecordingSegmentsHour = 'recording.segmentsHour';
  static const menuOpenUrl = 'menu.openUrl';
  static const menuOpenFolder = 'menu.openFolder';
  static const menuOpenClipboard = 'menu.openClipboard';
  static const menuLoadExternalAudio = 'menu.loadExternalAudio';
  static const menuReopenCurrentItem = 'menu.reopenCurrentItem';
  static const menuClosePlayback = 'menu.closePlayback';
  static const menuPlayback = 'menu.playback';
  static const menuPreviousItem = 'menu.previousItem';
  static const menuNextItem = 'menu.nextItem';
  static const menuSkins = 'menu.skins';
  static const menuSetIdleLogo = 'menu.setIdleLogo';
  static const menuClearIdleLogo = 'menu.clearIdleLogo';
  static const menuIdleLogoPosition = 'menu.idleLogoPosition';
  static const menuIdleLogoCenter = 'menu.idleLogoCenter';
  static const menuIdleLogoTile = 'menu.idleLogoTile';
  static const menuIdleLogoStretch = 'menu.idleLogoStretch';
  static const menuIdleLogoFit = 'menu.idleLogoFit';
  static const menuIdleLogoUpdated = 'menu.idleLogoUpdated';
  static const menuIdleLogoInvalid = 'menu.idleLogoInvalid';
  static const menuIdleLogoTooLarge = 'menu.idleLogoTooLarge';
  static const menuIdleLogoLoadFailed = 'menu.idleLogoLoadFailed';
  static const menuIdleLogoOperationFailed = 'menu.idleLogoOperationFailed';
  static const menuMisc = 'menu.misc';
  static const menuStayOnTop = 'menu.stayOnTop';
  static const menuStayOnTopNever = 'menu.stayOnTopNever';
  static const menuStayOnTopWhenMediaOpen = 'menu.stayOnTopWhenMediaOpen';
  static const menuStayOnTopAlways = 'menu.stayOnTopAlways';
  static const menuStayOnTopWhilePlaying = 'menu.stayOnTopWhilePlaying';
  static const menuStayOnTopUpdateFailed = 'menu.stayOnTopUpdateFailed';
  static const miscPresetManager = 'miscPreset.manager';
  static const miscPresetAdd = 'miscPreset.add';
  static const miscPresetDuplicate = 'miscPreset.duplicate';
  static const miscPresetActivate = 'miscPreset.activate';
  static const miscPresetMoveUp = 'miscPreset.moveUp';
  static const miscPresetMoveDown = 'miscPreset.moveDown';
  static const miscPresetRename = 'miscPreset.rename';
  static const miscPresetDelete = 'miscPreset.delete';
  static const miscPresetUpdateCurrent = 'miscPreset.updateCurrent';
  static const miscPresetImport = 'miscPreset.import';
  static const miscPresetExport = 'miscPreset.export';
  static const miscPresetImportSuccess = 'miscPreset.importSuccess';
  static const miscPresetExportSuccess = 'miscPreset.exportSuccess';
  static const miscPresetAutoRule = 'miscPreset.autoRule';
  static const miscPresetAutoRuleEnabled = 'miscPreset.autoRuleEnabled';
  static const miscPresetNoRule = 'miscPreset.noRule';
  static const miscPresetNoPresets = 'miscPreset.noPresets';
  static const miscPresetName = 'miscPreset.name';
  static const miscPresetDefaultName = 'miscPreset.defaultName';
  static const miscPresetNamePrompt = 'miscPreset.namePrompt';
  static const miscPresetNameInvalid = 'miscPreset.nameInvalid';
  static const miscPresetRuleTitle = 'miscPreset.ruleTitle';
  static const miscPresetRuleHelp = 'miscPreset.ruleHelp';
  static const miscPresetFileNameContains = 'miscPreset.fileNameContains';
  static const miscPresetAlbumNameContains = 'miscPreset.albumNameContains';
  static const miscPresetPowerSource = 'miscPreset.powerSource';
  static const miscPresetAnyPowerSource = 'miscPreset.anyPowerSource';
  static const miscPresetOnAcPower = 'miscPreset.onAcPower';
  static const miscPresetOnBattery = 'miscPreset.onBattery';
  static const miscPresetFourCc = 'miscPreset.fourCc';
  static const miscPresetDuration = 'miscPreset.duration';
  static const miscPresetMinDuration = 'miscPreset.minDuration';
  static const miscPresetMaxDuration = 'miscPreset.maxDuration';
  static const miscPresetVideoWidth = 'miscPreset.videoWidth';
  static const miscPresetMinWidth = 'miscPreset.minWidth';
  static const miscPresetMaxWidth = 'miscPreset.maxWidth';
  static const miscPresetVideoHeight = 'miscPreset.videoHeight';
  static const miscPresetMinHeight = 'miscPreset.minHeight';
  static const miscPresetMaxHeight = 'miscPreset.maxHeight';
  static const miscPresetFps = 'miscPreset.fps';
  static const miscPresetMinFps = 'miscPreset.minFps';
  static const miscPresetMaxFps = 'miscPreset.maxFps';
  static const miscPresetAspectRatio = 'miscPreset.aspectRatio';
  static const miscPresetMinAspectRatio = 'miscPreset.minAspectRatio';
  static const miscPresetMaxAspectRatio = 'miscPreset.maxAspectRatio';
  static const miscPresetStorageCorrupt = 'miscPreset.storageCorrupt';
  static const miscPresetResetStorage = 'miscPreset.resetStorage';
  static const miscPresetResetConfirm = 'miscPreset.resetConfirm';
  static const miscPresetDeleteConfirm = 'miscPreset.deleteConfirm';
  static const miscPresetUpdateConfirm = 'miscPreset.updateConfirm';
  static const miscPresetRuleInvalid = 'miscPreset.ruleInvalid';
  static const miscPresetOperationFailed = 'miscPreset.operationFailed';
  static const miscPresetActivated = 'miscPreset.activated';
  static const miscPresetAutoActivated = 'miscPreset.autoActivated';
  static const miscPresetMetadataUnavailable = 'miscPreset.metadataUnavailable';
  static const miscPresetRestartNotice = 'miscPreset.restartNotice';
  static const menuWindowSize = 'menu.windowSize';
  static const menuMinimize = 'menu.minimize';
  static const menuMaximizeRestore = 'menu.maximizeRestore';
  static const menuFullscreen = 'menu.fullscreen';
  static const menuWindowSizeMinimum = 'menu.windowSizeMinimum';
  static const menuWindowSizeVideoScale = 'menu.windowSizeVideoScale';
  static const menuWindowSizeDesktopPercent = 'menu.windowSizeDesktopPercent';
  static const menuWindowSizeMaximum = 'menu.windowSizeMaximum';
  static const menuWindowSizeFitVideo = 'menu.windowSizeFitVideo';
  static const menuWindowSizeCustom = 'menu.windowSizeCustom';
  static const menuWindowSizeControl = 'menu.windowSizeControl';
  static const menuWindowSizeIncrease = 'menu.windowSizeIncrease';
  static const menuWindowSizeDecrease = 'menu.windowSizeDecrease';
  static const menuWindowSizeMove = 'menu.windowSizeMove';
  static const menuWindowSizeMoveLeft = 'menu.windowSizeMoveLeft';
  static const menuWindowSizeMoveRight = 'menu.windowSizeMoveRight';
  static const menuWindowSizeMoveUp = 'menu.windowSizeMoveUp';
  static const menuWindowSizeMoveDown = 'menu.windowSizeMoveDown';
  static const menuWindowSizeCenter = 'menu.windowSizeCenter';
  static const menuWindowSizeTopLeft = 'menu.windowSizeTopLeft';
  static const menuWindowSizeTopRight = 'menu.windowSizeTopRight';
  static const menuWindowSizeBottomLeft = 'menu.windowSizeBottomLeft';
  static const menuWindowSizeBottomRight = 'menu.windowSizeBottomRight';
  static const menuFullscreenKeepAspect = 'menu.fullscreenKeepAspect';
  static const menuFullscreenStretch = 'menu.fullscreenStretch';
  static const windowSizePresetSlot = 'windowSize.presetSlot';
  static const windowSizeControlDescription = 'windowSize.controlDescription';
  static const windowSizeReset = 'windowSize.reset';
  static const windowSizeApply = 'windowSize.apply';
  static const windowSizeWidth = 'windowSize.width';
  static const windowSizeHeight = 'windowSize.height';
  static const windowSizeInvalid = 'windowSize.invalid';
  static const windowSizeVideoRequired = 'windowSize.videoRequired';
  static const windowSizeOperationFailed = 'windowSize.operationFailed';
  static const windowSizeSaveFailed = 'windowSize.saveFailed';
  static const menuExitFullscreen = 'menu.exitFullscreen';
  static const menuControlPanel = 'menu.controlPanel';
  static const controlPanelVolume = 'controlPanel.volume';
  static const controlPanelSystemVolume = 'controlPanel.systemVolume';
  static const controlPanelUseEqualizer = 'controlPanel.useEqualizer';
  static const controlPanelEqualizerPreset = 'controlPanel.equalizerPreset';
  static const controlPanelAudioOutput = 'controlPanel.audioOutput';
  static const controlPanelDefaultAudioOutput =
      'controlPanel.defaultAudioOutput';
  static const controlPanelAudioOutputNextMedia =
      'controlPanel.audioOutputNextMedia';
  static const controlPanelUnavailableAudioOutput =
      'controlPanel.unavailableAudioOutput';
  static const controlPanelSystemVolumeUnavailable =
      'controlPanel.systemVolumeUnavailable';
  static const kbdSystemVolumeLinuxOnly = 'kbd.systemVolumeLinuxOnly';
  static const controlPanelRefreshAudioOutputs =
      'controlPanel.refreshAudioOutputs';
  static const controlPanelBrightness = 'controlPanel.brightness';
  static const controlPanelContrast = 'controlPanel.contrast';
  static const controlPanelSaturation = 'controlPanel.saturation';
  static const controlPanelHue = 'controlPanel.hue';
  static const controlPanelReset = 'controlPanel.reset';
  static const controlPanelPlaybackSpeed = 'controlPanel.playbackSpeed';
  static const controlPanelMoveSubtitleUp = 'controlPanel.moveSubtitleUp';
  static const controlPanelMoveSubtitleDown = 'controlPanel.moveSubtitleDown';
  static const controlPanelMoveSubtitleLeft = 'controlPanel.moveSubtitleLeft';
  static const controlPanelMoveSubtitleRight = 'controlPanel.moveSubtitleRight';
  static const menuVideo = 'menu.video';
  static const menuEnableCustomMpvVideoFilter =
      'menu.enableCustomMpvVideoFilter';
  static const menuDisableCustomMpvVideoFilter =
      'menu.disableCustomMpvVideoFilter';
  static const menuEnableCustomMpvAudioFilter =
      'menu.enableCustomMpvAudioFilter';
  static const menuDisableCustomMpvAudioFilter =
      'menu.disableCustomMpvAudioFilter';
  static const menuMpvHardwareDecoding = 'menu.mpvHardwareDecoding';
  static const menuMpvHardwareDecodingOff = 'menu.mpvHardwareDecodingOff';
  static const menuMpvHardwareDecodingAutoSafe =
      'menu.mpvHardwareDecodingAutoSafe';
  static const menuGStreamerVideoOutput = 'menu.gstreamerVideoOutput';
  static const menuGStreamerGlslShader = 'menu.gstreamerGlslShader';
  static const menuGStreamerShaderOff = 'menu.gstreamerShaderOff';
  static const menuGStreamerShaderGrayscale = 'menu.gstreamerShaderGrayscale';
  static const menuGStreamerShaderInvert = 'menu.gstreamerShaderInvert';
  static const menuGStreamerShaderCustom = 'menu.gstreamerShaderCustom';
  static const menuGStreamerShaderStack = 'menu.gstreamerShaderStack';
  static const menuGStreamerShaderStackTitle = 'menu.gstreamerShaderStackTitle';
  static const menuGStreamerShaderStackHelp = 'menu.gstreamerShaderStackHelp';
  static const menuGStreamerShaderStackReload =
      'menu.gstreamerShaderStackReload';
  static const menuGStreamerShaderStackSaved = 'menu.gstreamerShaderStackSaved';
  static const menuGStreamerShaderRemove = 'menu.gstreamerShaderRemove';
  static const menuGStreamerPostResizeShaderStack =
      'menu.gstreamerPostResizeShaderStack';
  static const menuGStreamerPostResizeShaderStackTitle =
      'menu.gstreamerPostResizeShaderStackTitle';
  static const menuGStreamerPostResizeShaderStackHelp =
      'menu.gstreamerPostResizeShaderStackHelp';
  static const menuGStreamerPostResizeShaderStackReload =
      'menu.gstreamerPostResizeShaderStackReload';
  static const menuGStreamerPostResizeShaderStackClear =
      'menu.gstreamerPostResizeShaderStackClear';
  static const menuGStreamerPostResizeShaderCleared =
      'menu.gstreamerPostResizeShaderCleared';
  static const menuShaderStackTooMany = 'menu.shaderStackTooMany';
  static const menuShaderFileTooLarge = 'menu.shaderFileTooLarge';
  static const menuShaderLoadFailed = 'menu.shaderLoadFailed';
  static const menuVideoGeometry = 'menu.videoGeometry';
  static const menuFrameSize = 'menu.frameSize';
  static const frameSizeActualSize = 'frameSize.actualSize';
  static const frameSizePresets = 'frameSize.presets';
  static const frameSizeCyclePresets = 'frameSize.cyclePresets';
  static const frameSizePresetManager = 'frameSize.presetManager';
  static const frameSizeZoomIn = 'frameSize.zoomIn';
  static const frameSizeZoomOut = 'frameSize.zoomOut';
  static const frameSizeStretchHorizontal = 'frameSize.stretchHorizontal';
  static const frameSizeCompressHorizontal = 'frameSize.compressHorizontal';
  static const frameSizeStretchVertical = 'frameSize.stretchVertical';
  static const frameSizeCompressVertical = 'frameSize.compressVertical';
  static const frameSizeMove = 'frameSize.move';
  static const frameSizeMoveUp = 'frameSize.moveUp';
  static const frameSizeMoveDown = 'frameSize.moveDown';
  static const frameSizeMoveLeft = 'frameSize.moveLeft';
  static const frameSizeMoveRight = 'frameSize.moveRight';
  static const frameSizeActualPosition = 'frameSize.actualPosition';
  static const frameSizeMargins = 'frameSize.margins';
  static const frameSizeMarginsTitle = 'frameSize.marginsTitle';
  static const frameSizeMarginTop = 'frameSize.marginTop';
  static const frameSizeMarginLeft = 'frameSize.marginLeft';
  static const frameSizeMarginRight = 'frameSize.marginRight';
  static const frameSizeMarginBottom = 'frameSize.marginBottom';
  static const frameSizeMarginsOnlyFullscreen =
      'frameSize.marginsOnlyFullscreen';
  static const frameSizeRememberSizePosition = 'frameSize.rememberSizePosition';
  static const frameSizeRememberMargins = 'frameSize.rememberMargins';
  static const frameSizePresetDefault = 'frameSize.presetDefault';
  static const frameSizePresetZoom1 = 'frameSize.presetZoom1';
  static const frameSizePresetZoom2 = 'frameSize.presetZoom2';
  static const frameSizePresetZoom3 = 'frameSize.presetZoom3';
  static const frameSizePresetWidth1 = 'frameSize.presetWidth1';
  static const frameSizePresetWidth2 = 'frameSize.presetWidth2';
  static const frameSizePresetWidth3 = 'frameSize.presetWidth3';
  static const frameSizePresetHeight1 = 'frameSize.presetHeight1';
  static const frameSizePresetHeight2 = 'frameSize.presetHeight2';
  static const frameSizePresetHeight3 = 'frameSize.presetHeight3';
  static const frameSizePresetAdd = 'frameSize.presetAdd';
  static const frameSizePresetRename = 'frameSize.presetRename';
  static const frameSizePresetUpdate = 'frameSize.presetUpdate';
  static const frameSizePresetMoveUp = 'frameSize.presetMoveUp';
  static const frameSizePresetMoveDown = 'frameSize.presetMoveDown';
  static const frameSizePresetName = 'frameSize.presetName';
  static const frameSizePresetApply = 'frameSize.presetApply';
  static const frameSizePresetNameInvalid = 'frameSize.presetNameInvalid';
  static const frameSizeMarginsInvalid = 'frameSize.marginsInvalid';
  static const frameSizeTransformInvalid = 'frameSize.transformInvalid';
  static const frameSizeExternalSinkWarning = 'frameSize.externalSinkWarning';
  static const frameSizeSaveFailed = 'frameSize.saveFailed';
  static const menuAspectRatio = 'menu.aspectRatio';
  static const aspectRatioSettings = 'aspectRatio.settings';
  static const aspectRatioCycleMode = 'aspectRatio.cycleMode';
  static const aspectRatioCycleOverride = 'aspectRatio.cycleOverride';
  static const aspectRatioMode = 'aspectRatio.mode';
  static const aspectRatioOverride = 'aspectRatio.override';
  static const aspectRatioKeepAspect = 'aspectRatio.keepAspect';
  static const aspectRatioStretchKeepAspect = 'aspectRatio.stretchKeepAspect';
  static const aspectRatioStretch = 'aspectRatio.stretch';
  static const aspectRatioHalfOutputSize = 'aspectRatio.halfOutputSize';
  static const aspectRatioOutputSize = 'aspectRatio.outputSize';
  static const aspectRatioOneAndHalfOutputSize =
      'aspectRatio.oneAndHalfOutputSize';
  static const aspectRatioDoubleOutputSize = 'aspectRatio.doubleOutputSize';
  static const aspectRatioDisplay = 'aspectRatio.display';
  static const aspectRatioOriginal = 'aspectRatio.original';
  static const aspectRatioCustom = 'aspectRatio.custom';
  static const aspectRatioWidth = 'aspectRatio.width';
  static const aspectRatioHeight = 'aspectRatio.height';
  static const aspectRatioInvalid = 'aspectRatio.invalid';
  static const aspectRatioMpvOnly = 'aspectRatio.mpvOnly';
  static const aspectRatioSaveFailed = 'aspectRatio.saveFailed';
  static const kbdAspectRatioCycleMode = 'kbd.aspectRatioCycleMode';
  static const kbdAspectRatioCycleOverride = 'kbd.aspectRatioCycleOverride';
  static const kbdWindowSizeDesktop1 = 'kbd.windowSizeDesktop1';
  static const kbdWindowSizeDesktop2 = 'kbd.windowSizeDesktop2';
  static const kbdWindowSizeDesktop3 = 'kbd.windowSizeDesktop3';
  static const kbdWindowSizeDesktop4 = 'kbd.windowSizeDesktop4';
  static const kbdWindowSizeIncrease = 'kbd.windowSizeIncrease';
  static const kbdWindowSizeDecrease = 'kbd.windowSizeDecrease';
  static const kbdWindowSizeMoveLeft = 'kbd.windowSizeMoveLeft';
  static const kbdWindowSizeMoveRight = 'kbd.windowSizeMoveRight';
  static const kbdWindowSizeMoveUp = 'kbd.windowSizeMoveUp';
  static const kbdWindowSizeMoveDown = 'kbd.windowSizeMoveDown';
  static const kbdWindowSizePlaceCenter = 'kbd.windowSizePlaceCenter';
  static const kbdWindowSizePlaceTopLeft = 'kbd.windowSizePlaceTopLeft';
  static const kbdWindowSizePlaceTopRight = 'kbd.windowSizePlaceTopRight';
  static const kbdWindowSizePlaceBottomLeft = 'kbd.windowSizePlaceBottomLeft';
  static const kbdWindowSizePlaceBottomRight = 'kbd.windowSizePlaceBottomRight';
  static const menuVideoPanScan = 'menu.videoPanScan';
  static const menuVideoPanScanTitle = 'menu.videoPanScanTitle';
  static const menuVideoPanScanZoom = 'menu.videoPanScanZoom';
  static const menuVideoPanScanHorizontal = 'menu.videoPanScanHorizontal';
  static const menuVideoPanScanVertical = 'menu.videoPanScanVertical';
  static const menuVideoPanScanReset = 'menu.videoPanScanReset';
  static const menuMpvIccProfile = 'menu.mpvIccProfile';
  static const menuMpvIccProfileClear = 'menu.mpvIccProfileClear';
  static const menuMpvIccProfileMissing = 'menu.mpvIccProfileMissing';
  static const menuMpvIccProfileFailed = 'menu.mpvIccProfileFailed';
  static const menuMpvIccProfileMpvOnly = 'menu.mpvIccProfileMpvOnly';
  static const menuVideoDisplayScalingQuality =
      'menu.videoDisplayScalingQuality';
  static const menuVideoScalingBackendDefault =
      'menu.videoScalingBackendDefault';
  static const menuVideoScalingNearest = 'menu.videoScalingNearest';
  static const menuVideoScalingLow = 'menu.videoScalingLow';
  static const menuVideoScalingMedium = 'menu.videoScalingMedium';
  static const menuVideoScalingHigh = 'menu.videoScalingHigh';
  static const menuVideoResize = 'menu.videoResize';
  static const menuVideoResizeCondition = 'menu.videoResizeCondition';
  static const menuVideoResizeNever = 'menu.videoResizeNever';
  static const menuVideoResizeSmaller = 'menu.videoResizeSmaller';
  static const menuVideoResizeLarger = 'menu.videoResizeLarger';
  static const menuVideoResizeAlways = 'menu.videoResizeAlways';
  static const menuVideoResizeSettings = 'menu.videoResizeSettings';
  static const menuVideoResizeSettingsTitle = 'menu.videoResizeSettingsTitle';
  static const menuVideoResizeWidth = 'menu.videoResizeWidth';
  static const menuVideoResizeHeight = 'menu.videoResizeHeight';
  static const menuVideoResizeDimensionsInvalid =
      'menu.videoResizeDimensionsInvalid';
  static const menuVideoResizeAppliesNextOpen =
      'menu.videoResizeAppliesNextOpen';
  static const menuVideoResizer = 'menu.videoResizer';
  static const menuVideoResizerBackendDefault =
      'menu.videoResizerBackendDefault';
  static const menuVideoResizerFastBilinear = 'menu.videoResizerFastBilinear';
  static const menuVideoResizerBilinear = 'menu.videoResizerBilinear';
  static const menuVideoResizerBicubic = 'menu.videoResizerBicubic';
  static const menuVideoResizerGauss = 'menu.videoResizerGauss';
  static const menuVideoResizerLanczos = 'menu.videoResizerLanczos';
  static const menuVideoResizerSpline = 'menu.videoResizerSpline';
  static const menuVideoEffects = 'menu.videoEffects';
  static const menuVideoGamma = 'menu.videoGamma';
  static const menuVideoEffectStrength = 'menu.videoEffectStrength';
  static const menuVideoEffectOff = 'menu.videoEffectOff';
  static const menuVideoEffectBlurLow = 'menu.videoEffectBlurLow';
  static const menuVideoEffectBlurHigh = 'menu.videoEffectBlurHigh';
  static const menuVideoEffectSharpenLow = 'menu.videoEffectSharpenLow';
  static const menuVideoEffectSharpenHigh = 'menu.videoEffectSharpenHigh';
  static const menuVideoStereoConversion = 'menu.videoStereoConversion';
  static const menuVideoStereoLayout = 'menu.videoStereoLayout';
  static const menuVideoStereoDetectMetadata = 'menu.videoStereoDetectMetadata';
  static const videoStereoMetadataUnavailable =
      'video.stereoMetadataUnavailable';
  static const videoStereoMetadataMpvOnly = 'video.stereoMetadataMpvOnly';
  static const menuVideoStereoEye = 'menu.videoStereoEye';
  static const menuVideoStereoDisabled = 'menu.videoStereoDisabled';
  static const menuVideoStereoSideBySide = 'menu.videoStereoSideBySide';
  static const menuVideoStereoTopBottom = 'menu.videoStereoTopBottom';
  static const menuVideoStereoSwapEyes = 'menu.videoStereoSwapEyes';
  static const menuVideoStereoLeftEye = 'menu.videoStereoLeftEye';
  static const menuVideoStereoRightEye = 'menu.videoStereoRightEye';
  static const menuMpvStereoOutput = 'menu.mpvStereoOutput';
  static const menuMpvStereoMono = 'menu.mpvStereoMono';
  static const menuMpvStereoSideBySide = 'menu.mpvStereoSideBySide';
  static const menuMpvStereoTopBottom = 'menu.mpvStereoTopBottom';
  static const menuMpvStereoRedCyan = 'menu.mpvStereoRedCyan';
  static const menuMpvStereoRedCyanGray = 'menu.mpvStereoRedCyanGray';
  static const menuMpvStereoRedCyanHalfColor = 'menu.mpvStereoRedCyanHalfColor';
  static const menuMpvStereoRedCyanColor = 'menu.mpvStereoRedCyanColor';
  static const menuMpvStereoGreenMagentaGray = 'menu.mpvStereoGreenMagentaGray';
  static const menuMpvStereoGreenMagentaHalfColor =
      'menu.mpvStereoGreenMagentaHalfColor';
  static const menuMpvStereoGreenMagentaColor =
      'menu.mpvStereoGreenMagentaColor';
  static const menuMpvStereoGreenMagentaDubois =
      'menu.mpvStereoGreenMagentaDubois';
  static const menuMpvStereoYellowBlueGray = 'menu.mpvStereoYellowBlueGray';
  static const menuMpvStereoYellowBlueHalfColor =
      'menu.mpvStereoYellowBlueHalfColor';
  static const menuMpvStereoYellowBlueColor = 'menu.mpvStereoYellowBlueColor';
  static const menuMpvStereoYellowBlueDubois = 'menu.mpvStereoYellowBlueDubois';
  static const menuMpvStereoRedGreenGray = 'menu.mpvStereoRedGreenGray';
  static const menuMpvStereoRowInterleaved = 'menu.mpvStereoRowInterleaved';
  static const menuMpvStereoColumnInterleaved =
      'menu.mpvStereoColumnInterleaved';
  static const menuMpvStereoCheckerboard = 'menu.mpvStereoCheckerboard';
  static const menuVideo360 = 'menu.video360';
  static const menuVideo360Enable = 'menu.video360Enable';
  static const menuVideo360AutoDetect = 'menu.video360AutoDetect';
  static const menuVideo360Projection = 'menu.video360Projection';
  static const menuVideo360Equirectangular = 'menu.video360Equirectangular';
  static const menuVideo360CubeMap3x2 = 'menu.video360CubeMap3x2';
  static const menuVideo360CubeMap6x1 = 'menu.video360CubeMap6x1';
  static const menuVideo360EquiAngular = 'menu.video360EquiAngular';
  static const menuVideo360DualFisheye = 'menu.video360DualFisheye';
  static const menuVideo360YawLeft = 'menu.video360YawLeft';
  static const menuVideo360YawRight = 'menu.video360YawRight';
  static const menuVideo360PitchUp = 'menu.video360PitchUp';
  static const menuVideo360PitchDown = 'menu.video360PitchDown';
  static const menuVideo360Reset = 'menu.video360Reset';
  static const menuMpvVideoProcessing = 'menu.mpvVideoProcessing';
  static const menuMpvVideoProcessingMpvOnly = 'menu.mpvVideoProcessingMpvOnly';
  static const menuHdrToneMapping = 'menu.hdrToneMapping';
  static const menuMpvHdrAutoDetect = 'menu.mpvHdrAutoDetect';
  static const menuHdr10PlusToneMapping = 'menu.hdr10PlusToneMapping';
  static const menuMpvHdr10PlusToneMappingFailed =
      'menu.mpvHdr10PlusToneMappingFailed';
  static const menuMpvYcgcoConversion = 'menu.mpvYcgcoConversion';
  static const menuMpvYcgcoFailed = 'menu.mpvYcgcoFailed';
  static const menuMpvYcgcoMetadataUnavailable =
      'menu.mpvYcgcoMetadataUnavailable';
  static const menuSdrLuminance = 'menu.sdrLuminance';
  static const menuSdrLuminanceHelp = 'menu.sdrLuminanceHelp';
  static const menuMpvSoftwareEffect = 'menu.mpvSoftwareEffect';
  static const menuMpvEffectNone = 'menu.mpvEffectNone';
  static const menuMpvEffectGrayscale = 'menu.mpvEffectGrayscale';
  static const menuMpvEffectInvert = 'menu.mpvEffectInvert';
  static const menuMpvEffectSharpen = 'menu.mpvEffectSharpen';
  static const menuMpvEffectDenoise = 'menu.mpvEffectDenoise';
  static const menuMpvEffectDeblock = 'menu.mpvEffectDeblock';
  static const menuMpvEffectDeband = 'menu.mpvEffectDeband';
  static const menuMpvEffectSoften = 'menu.mpvEffectSoften';
  static const menuMpvEffectAutoLevels = 'menu.mpvEffectAutoLevels';
  static const menuMpvEffectStackTitle = 'menu.mpvEffectStackTitle';
  static const menuMpvEffectStackHelp = 'menu.mpvEffectStackHelp';
  static const menuMpvEffectStrength = 'menu.mpvEffectStrength';
  static const menuVideoEffectStrengthInvalid =
      'menu.videoEffectStrengthInvalid';
  static const menuSdrLuminanceInvalid = 'menu.sdrLuminanceInvalid';
  static const menuMpvEffectCas = 'menu.mpvEffectCas';
  static const menuMpvEffectCasHelp = 'menu.mpvEffectCasHelp';
  static const menuMpvEffectFrameDoubler = 'menu.mpvEffectFrameDoubler';
  static const menuMpvEffectFrameDoublerHelp = 'menu.mpvEffectFrameDoublerHelp';
  static const menuMpvFrameDoublerFpsUnavailable =
      'menu.mpvFrameDoublerFpsUnavailable';
  static const menuMpvVapourSynth = 'menu.mpvVapourSynth';
  static const menuMpvVapourSynthDisable = 'menu.mpvVapourSynthDisable';
  static const menuMpvVapourSynthWarningTitle =
      'menu.mpvVapourSynthWarningTitle';
  static const menuMpvVapourSynthWarning = 'menu.mpvVapourSynthWarning';
  static const menuMpvVapourSynthUnavailable = 'menu.mpvVapourSynthUnavailable';
  static const menuMpvVapourSynthMpvOnly = 'menu.mpvVapourSynthMpvOnly';
  static const menuMpvVapourSynthInvalidScript =
      'menu.mpvVapourSynthInvalidScript';
  static const menuVideoCropAspect = 'menu.videoCropAspect';
  static const menuVideoCropMargins = 'menu.videoCropMargins';
  static const menuVideoCropMarginsTitle = 'menu.videoCropMarginsTitle';
  static const menuVideoCropMarginsInvalid = 'menu.videoCropMarginsInvalid';
  static const menuVideoBottomMargin = 'menu.videoBottomMargin';
  static const menuVideoBottomMarginNone = 'menu.videoBottomMarginNone';
  static const menuVideoBottomMargin5 = 'menu.videoBottomMargin5';
  static const menuVideoBottomMargin10 = 'menu.videoBottomMargin10';
  static const menuVideoBottomMargin15 = 'menu.videoBottomMargin15';
  static const menuVideoBottomMargin20 = 'menu.videoBottomMargin20';
  static const menuVideoBottomMargin25 = 'menu.videoBottomMargin25';
  static const menuVideoBottomMargin30 = 'menu.videoBottomMargin30';
  static const menuVideoBottomMarginSubtitleOnly =
      'menu.videoBottomMarginSubtitleOnly';
  static const menuVideoBottomMarginInvalid = 'menu.videoBottomMarginInvalid';
  static const menuVideoBottomMarginSelected = 'menu.videoBottomMarginSelected';
  static const menuVideoCropLeft = 'menu.videoCropLeft';
  static const menuVideoCropRight = 'menu.videoCropRight';
  static const menuVideoCropTop = 'menu.videoCropTop';
  static const menuVideoCropBottom = 'menu.videoCropBottom';
  static const menuVideoCropOriginal = 'menu.videoCropOriginal';
  static const menuVideoCrop4x3 = 'menu.videoCrop4x3';
  static const menuVideoCrop16x9 = 'menu.videoCrop16x9';
  static const menuVideoCrop21x9 = 'menu.videoCrop21x9';
  static const menuVideoCrop16x10 = 'menu.videoCrop16x10';
  static const menuVideoCrop185 = 'menu.videoCrop185';
  static const menuVideoCrop235 = 'menu.videoCrop235';
  static const menuVideoCropSquare = 'menu.videoCropSquare';
  static const menuVideoIdentity = 'menu.videoIdentity';
  static const menuVideoRotate90 = 'menu.videoRotate90';
  static const menuVideoRotate180 = 'menu.videoRotate180';
  static const menuVideoRotate270 = 'menu.videoRotate270';
  static const menuVideoFlipHorizontal = 'menu.videoFlipHorizontal';
  static const menuVideoFlipVertical = 'menu.videoFlipVertical';
  static const menuVideoTranspose = 'menu.videoTranspose';
  static const menuVideoTransverse = 'menu.videoTransverse';
  static const menuVideoDeinterlace = 'menu.videoDeinterlace';
  static const videoDeinterlaceBackendRequired =
      'video.deinterlaceBackendRequired';
  static const menuColorAdjustments = 'menu.colorAdjustments';
  static const menuDisableRestoreColorControls =
      'menu.disableRestoreColorControls';
  static const menuDecreaseBrightness = 'menu.decreaseBrightness';
  static const menuIncreaseBrightness = 'menu.increaseBrightness';
  static const menuDecreaseContrast = 'menu.decreaseContrast';
  static const menuIncreaseContrast = 'menu.increaseContrast';
  static const menuDecreaseSaturation = 'menu.decreaseSaturation';
  static const menuIncreaseSaturation = 'menu.increaseSaturation';
  static const menuDecreaseHue = 'menu.decreaseHue';
  static const menuIncreaseHue = 'menu.increaseHue';
  static const menuPlaybackSystemInfo = 'menu.playbackSystemInfo';
  static const menuSubtitles = 'menu.subtitles';
  static const menuAddSubtitle = 'menu.addSubtitle';
  static const menuCombineSubtitle = 'menu.combineSubtitle';
  static const menuDisableSubtitle = 'menu.disableSubtitle';
  static const menuSubtitleTrack = 'menu.subtitleTrack';
  static const menuSubtitleTrackAuto = 'menu.subtitleTrackAuto';
  static const menuCycleSubtitle = 'menu.cycleSubtitle';
  static const menuSubtitleSync = 'menu.subtitleSync';
  static const menuSubtitleSyncEarlier = 'menu.subtitleSyncEarlier';
  static const menuSubtitleSyncLater = 'menu.subtitleSyncLater';
  static const menuSubtitleSyncEarlier5 = 'menu.subtitleSyncEarlier5';
  static const menuSubtitleSyncLater5 = 'menu.subtitleSyncLater5';
  static const menuSubtitleSyncEarlier50 = 'menu.subtitleSyncEarlier50';
  static const menuSubtitleSyncLater50 = 'menu.subtitleSyncLater50';
  static const menuSubtitleSyncReset = 'menu.subtitleSyncReset';
  static const menuCopyCurrentSubtitle = 'menu.copyCurrentSubtitle';
  static const menuSubtitleSettings = 'menu.subtitleSettings';
  static const menuAudio = 'menu.audio';
  static const menuPreferences = 'menu.preferences';
  static const preferencesOpen = 'preferences.open';
  static const preferencesGeneral = 'preferences.general';
  static const preferencesKeyboard = 'preferences.keyboard';
  static const preferencesPlayback = 'preferences.playback';
  static const preferencesSubtitles = 'preferences.subtitles';
  static const preferencesVideo = 'preferences.video';
  static const preferencesAudio = 'preferences.audio';
  static const preferencesWindow = 'preferences.window';
  static const preferencesLocations = 'preferences.locations';
  static const preferencesDevices = 'preferences.devices';
  static const preferencesAdvanced = 'preferences.advanced';
  static const preferencesPlayLastLocalMedia = 'preferences.playLastLocalMedia';
  static const preferencesPlayLastLocalMediaHelp =
      'preferences.playLastLocalMediaHelp';
  static const preferencesPauseOnMinimize = 'preferences.pauseOnMinimize';
  static const preferencesPauseOnFocusLost = 'preferences.pauseOnFocusLost';
  static const preferencesRestoreLastWindowState =
      'preferences.restoreLastWindowState';
  static const preferencesRestoreLastWindowStateHelp =
      'preferences.restoreLastWindowStateHelp';
  static const preferencesWindowStateSaveFailed =
      'preferences.windowStateSaveFailed';
  static const preferencesWindowPauseFailed = 'preferences.windowPauseFailed';
  static const preferencesCheckUpdatesAtStartup =
      'preferences.checkUpdatesAtStartup';
  static const preferencesCheckUpdatesNow = 'preferences.checkUpdatesNow';
  static const preferencesUpdateAvailable = 'preferences.updateAvailable';
  static const preferencesUpdateAvailableHelp =
      'preferences.updateAvailableHelp';
  static const preferencesUpdateCurrent = 'preferences.updateCurrent';
  static const preferencesUpdateCheckFailed = 'preferences.updateCheckFailed';
  static const preferencesUpdateOpenFailed = 'preferences.updateOpenFailed';
  static const preferencesOpenRelease = 'preferences.openRelease';
  static const preferencesTrayIcon = 'preferences.trayIcon';
  static const preferencesTrayIconHelp = 'preferences.trayIconHelp';
  static const preferencesTrayFailed = 'preferences.trayFailed';
  static const preferencesTrayQuit = 'preferences.trayQuit';
  static const preferencesPreventScreenSaver = 'preferences.preventScreenSaver';
  static const preferencesPreventScreenSaverHelp =
      'preferences.preventScreenSaverHelp';
  static const preferencesScreenSaverInhibitFailed =
      'preferences.screenSaverInhibitFailed';
  static const preferencesSystemMediaControls =
      'preferences.systemMediaControls';
  static const preferencesSystemMediaControlsHelp =
      'preferences.systemMediaControlsHelp';
  static const preferencesSystemMediaFailed = 'preferences.systemMediaFailed';
  static const preferencesMouseClickAction = 'preferences.mouseClickAction';
  static const preferencesMouseDoNothing = 'preferences.mouseDoNothing';
  static const preferencesMouseSwitchToPlayer =
      'preferences.mouseSwitchToPlayer';
  static const preferencesMouseWheelAction = 'preferences.mouseWheelAction';
  static const preferencesMouseWheelVolume = 'preferences.mouseWheelVolume';
  static const preferencesMouseWheelSeek = 'preferences.mouseWheelSeek';
  static const preferencesGlobalMediaShortcuts =
      'preferences.globalMediaShortcuts';
  static const preferencesGlobalMediaShortcutsHelp =
      'preferences.globalMediaShortcutsHelp';
  static const preferencesGlobalShortcutsFailed =
      'preferences.globalShortcutsFailed';
  static const preferencesTheme = 'preferences.theme';
  static const preferencesThemeDark = 'preferences.themeDark';
  static const preferencesThemeLight = 'preferences.themeLight';
  static const preferencesThemeSystem = 'preferences.themeSystem';
  static const preferencesTouchGestures = 'preferences.touchGestures';
  static const preferencesTouchGesturesHelp = 'preferences.touchGesturesHelp';
  static const preferencesTouchGesturesDuringPlayback =
      'preferences.touchGesturesDuringPlayback';
  static const preferencesTouchGestureFailed = 'preferences.touchGestureFailed';
  static const menuKeyboardBindings = 'menu.keyboardBindings';
  static const menuDoubleClickAction = 'menu.doubleClickAction';
  static const menuMaximizeMinimizeWindow = 'menu.maximizeMinimizeWindow';
  static const menuPlayPauseVideo = 'menu.playPauseVideo';
  static const playbackRepeatMode = 'playback.repeatMode';
  static const playbackRepeatOff = 'playback.repeatOff';
  static const playbackRepeatPlaylist = 'playback.repeatPlaylist';
  static const playbackRepeatCurrentItem = 'playback.repeatCurrentItem';
  static const playbackShuffleMode = 'playback.shuffleMode';
  static const playbackSettingsTitle = 'playback.settingsTitle';
  static const playbackSkipIntroSeconds = 'playback.skipIntroSeconds';
  static const playbackSkipOutroSeconds = 'playback.skipOutroSeconds';
  static const playbackHideMouseCursor = 'playback.hideMouseCursor';
  static const playbackSeekThumbnailPreview = 'playback.seekThumbnailPreview';
  static const playbackSeekTimeTooltip = 'playback.seekTimeTooltip';
  static const playbackPauseWhenSeekingWithMouse =
      'playback.pauseWhenSeekingWithMouse';
  static const playbackSeamless = 'playback.seamless';
  static const playbackSeamlessHelp = 'playback.seamlessHelp';
  static const playbackSeamlessPrepareFailed = 'playback.seamlessPrepareFailed';
  static const playbackNextChapter = 'playback.nextChapter';
  static const playbackPreviousChapter = 'playback.previousChapter';
  static const playbackChapterUnavailable = 'playback.chapterUnavailable';
  static const playbackJumpMenu = 'playback.jumpMenu';
  static const playbackJumpToStart = 'playback.jumpToStart';
  static const playbackJumpToMiddle = 'playback.jumpToMiddle';
  static const playbackJumpBeforeEnd = 'playback.jumpBeforeEnd';
  static const playbackJumpBackwardSeconds = 'playback.jumpBackwardSeconds';
  static const playbackJumpForwardSeconds = 'playback.jumpForwardSeconds';
  static const playbackJumpToTime = 'playback.jumpToTime';
  static const playbackJumpToTimeTitle = 'playback.jumpToTimeTitle';
  static const playbackJumpTimeLabel = 'playback.jumpTimeLabel';
  static const playbackJumpTimeInvalid = 'playback.jumpTimeInvalid';
  static const playbackPreviousFrame = 'playback.previousFrame';
  static const playbackNextFrame = 'playback.nextFrame';
  static const playbackPreviousKeyframe = 'playback.previousKeyframe';
  static const playbackNextKeyframe = 'playback.nextKeyframe';
  static const keyframePositionUnavailable =
      'playback.keyframePositionUnavailable';
  static const keyframeBoundaryReached = 'playback.keyframeBoundaryReached';
  static const keyframeIndexFailed = 'playback.keyframeIndexFailed';
  static const keyframeIndexEmpty = 'playback.keyframeIndexEmpty';
  static const navigatorScenesKeyframeBased = 'navigator.scenes.keyframeBased';
  static const navigatorKeyframeIndex = 'navigator.keyframeIndex';
  static const subtitleRepeatMenu = 'playback.subtitleRepeatMenu';
  static const subtitleRepeatLoadFile = 'playback.subtitleRepeatLoadFile';
  static const subtitleRepeatLoaded = 'playback.subtitleRepeatLoaded';
  static const subtitleRepeatNoCues = 'playback.subtitleRepeatNoCues';
  static const subtitleRepeatLoadFirst = 'playback.subtitleRepeatLoadFirst';
  static const subtitleRepeatLoadFailed = 'playback.subtitleRepeatLoadFailed';
  static const subtitleRepeatSectionLabel =
      'playback.subtitleRepeatSectionLabel';
  static const subtitleRepeatPrevious = 'playback.subtitleRepeatPrevious';
  static const subtitleRepeatCurrent = 'playback.subtitleRepeatCurrent';
  static const subtitleRepeatNext = 'playback.subtitleRepeatNext';
  static const markedSectionRepeatMenu = 'playback.markedSectionRepeatMenu';
  static const markedSectionRepeatNone = 'playback.markedSectionRepeatNone';
  static const markedSectionRepeatLabel = 'playback.markedSectionRepeatLabel';
  static const markedSectionRepeatPrevious =
      'playback.markedSectionRepeatPrevious';
  static const markedSectionRepeatCurrent =
      'playback.markedSectionRepeatCurrent';
  static const markedSectionRepeatNext = 'playback.markedSectionRepeatNext';
  static const playbackSectionNotFound = 'playback.sectionNotFound';
  static const playbackSectionRepeatStop = 'playback.sectionRepeatStop';
  static const playbackSectionRepeatFailed = 'playback.sectionRepeatFailed';
  static const playbackSectionRepeatSettingsTitle =
      'playback.sectionRepeatSettingsTitle';
  static const playbackSubtitleSectionRepeatSettingsTitle =
      'playback.subtitleSectionRepeatSettingsTitle';
  static const playbackMarkedSectionRepeatSettingsTitle =
      'playback.markedSectionRepeatSettingsTitle';
  static const playbackSectionRepeatSettingsHelp =
      'playback.sectionRepeatSettingsHelp';
  static const playbackSectionRepeatLoopCount =
      'playback.sectionRepeatLoopCount';
  static const playbackSectionRepeatDelay = 'playback.sectionRepeatDelay';
  static const playbackSectionRepeatStartShift =
      'playback.sectionRepeatStartShift';
  static const playbackSectionRepeatEndShift = 'playback.sectionRepeatEndShift';
  static const playbackSectionRepeatDelayAtEnd =
      'playback.sectionRepeatDelayAtEnd';
  static const playbackSectionRepeatNextSection =
      'playback.sectionRepeatNextSection';
  static const playbackSectionRepeatLoopCountInvalid =
      'playback.sectionRepeatLoopCountInvalid';
  static const playbackSectionRepeatDelayInvalid =
      'playback.sectionRepeatDelayInvalid';
  static const playbackSectionRepeatShiftInvalid =
      'playback.sectionRepeatShiftInvalid';
  static const playbackKeepSpeedChanges = 'playback.keepSpeedChanges';
  static const playbackSpeed = 'playback.speed';
  static const playbackSpeedOption = 'playback.speedOption';
  static const playbackSpeedDecrease = 'playback.speedDecrease';
  static const playbackSpeedIncrease = 'playback.speedIncrease';
  static const playbackSkipEnabled = 'playback.skipEnabled';
  static const playbackSkipIntervals = 'playback.skipIntervals';
  static const playbackSkipIntervalStart = 'playback.skipIntervalStart';
  static const playbackSkipIntervalEnd = 'playback.skipIntervalEnd';
  static const playbackSkipIntervalBackward = 'playback.skipIntervalBackward';
  static const playbackSkipIntervalAdd = 'playback.skipIntervalAdd';
  static const playbackSkipIntervalRemove = 'playback.skipIntervalRemove';
  static const playbackSkipIntervalInvalid = 'playback.skipIntervalInvalid';
  static const playbackSkipIntervalsOverlap = 'playback.skipIntervalsOverlap';
  static const playbackSkipIntervalFailed = 'playback.skipIntervalFailed';
  static const playbackRememberVideoPosition = 'playback.rememberVideoPosition';
  static const playbackRememberAudioPosition = 'playback.rememberAudioPosition';
  static const playbackShowBookmarkMarkers = 'playback.showBookmarkMarkers';
  static const playbackPromptBeforeBookmark = 'playback.promptBeforeBookmark';
  static const playbackDeleteBookmarkAfterJump =
      'playback.deleteBookmarkAfterJump';
  static const playbackBookmarkThumbnailView = 'playback.bookmarkThumbnailView';
  static const bookmarkMoveUp = 'bookmark.moveUp';
  static const bookmarkMoveDown = 'bookmark.moveDown';
  static const bookmarkLoadFailed = 'bookmark.loadFailed';
  static const playbackAutoLoadExternalAudio = 'playback.autoLoadExternalAudio';
  static const playbackBookmarkPbfStorage = 'playback.bookmarkPbfStorage';
  static const playbackAudioTimeStretchMode = 'playback.audioTimeStretchMode';
  static const playbackAudioTimeStretchPreservePitch =
      'playback.audioTimeStretchPreservePitch';
  static const playbackAudioTimeStretchShiftPitch =
      'playback.audioTimeStretchShiftPitch';
  static const playbackAudioTimeStretchRubberband =
      'playback.audioTimeStretchRubberband';
  static const playbackAudioTimeStretchFfmpegAtempo =
      'playback.audioTimeStretchFfmpegAtempo';
  static const playbackAudioAlgorithmUnavailable =
      'playback.audioAlgorithmUnavailable';
  static const playbackAudioTimeStretchMpvOnly =
      'playback.audioTimeStretchMpvOnly';
  static const playbackABQuickRepeatInterval = 'playback.abQuickRepeatInterval';
  static const playbackABQuickRepeatValidation =
      'playback.abQuickRepeatValidation';
  static const playbackABQuickRepeatMpvOnly = 'playback.abQuickRepeatMpvOnly';
  static const playbackABStopBeforeQuickRepeat =
      'playback.abStopBeforeQuickRepeat';
  static const playbackABRepeatMenu = 'playback.abRepeatMenu';
  static const playbackABQuickRepeat = 'playback.abQuickRepeat';
  static const playbackABStart = 'playback.abStart';
  static const playbackABStop = 'playback.abStop';
  static const playbackABPointEarlier = 'playback.abPointEarlier';
  static const playbackABPointLater = 'playback.abPointLater';
  static const playbackABPointAEarlier = 'playback.abPointAEarlier';
  static const playbackABPointALater = 'playback.abPointALater';
  static const playbackABPointBEarlier = 'playback.abPointBEarlier';
  static const playbackABPointBLater = 'playback.abPointBLater';
  static const abLoopInvalidPointAdjustment = 'playback.abInvalidAdjustment';
  static const playbackSkipHelp = 'playback.skipHelp';
  static const playbackSecondsValidation = 'playback.secondsValidation';
  static const playbackSettingsSaved = 'playback.settingsSaved';
  static const menuSeekIntervals = 'menu.seekIntervals';
  static const menuWhenPlaylistEnds = 'menu.whenPlaylistEnds';
  static const menuShowHomeScreen = 'menu.showHomeScreen';
  static const menuShutdownApplication = 'menu.shutdownApplication';
  static const menuLanguage = 'menu.language';
  static const menuPlaybackBackend = 'menu.playbackBackend';
  static const menuPlaylist = 'menu.playlist';
  static const menuPlaylistType = 'menu.playlistType';
  static const menuDefault = 'menu.default';
  static const menuPotPlayer = 'menu.potPlayer';
  static const menuShufflePlaylist = 'menu.shufflePlaylist';
  static const menuWhenLoadingFiles = 'menu.whenLoadingFiles';
  static const menuClearAndReplacePlaylist = 'menu.clearAndReplacePlaylist';
  static const menuAppendToExistingPlaylist = 'menu.appendToExistingPlaylist';
  static const menuBookmarks = 'menu.bookmarks';
  static const menuAddBookmark = 'menu.addBookmark';
  static const menuShowBookmarks = 'menu.showBookmarks';
  static const menuShowBookmarkListInMenu = 'menu.showBookmarkListInMenu';
  static const menuNextBookmark = 'menu.nextBookmark';
  static const menuPreviousBookmark = 'menu.previousBookmark';
  static const menuClearAllBookmarks = 'menu.clearAllBookmarks';
  static const menuAbLoopSegments = 'menu.abLoopSegments';
  static const menuAddSegmentAtCurrentPosition =
      'menu.addSegmentAtCurrentPosition';
  static const menuShowSegments = 'menu.showSegments';
  static const menuStartStopABLoopPlayback = 'menu.startStopABLoopPlayback';
  static const menuNextSegment = 'menu.nextSegment';
  static const menuPreviousSegment = 'menu.previousSegment';
  static const menuImportPBF = 'menu.importPBF';
  static const menuExportPBF = 'menu.exportPBF';
  static const menuClearAllSegments = 'menu.clearAllSegments';
  static const menuAbout = 'menu.about';
  static const menuExit = 'menu.exit';
  static const menuNoAdditionalTracks = 'menu.noAdditionalTracks';

  // Navigator
  static const navigatorFile = 'navigator.file';
  static const navigatorScenes = 'navigator.scenes';
  static const navigatorScenesTimeBased = 'navigator.scenesTimeBased';
  static const navigatorScenesMarkerBased = 'navigator.scenesMarkerBased';
  static const navigatorScenesSubtitleBased = 'navigator.scenesSubtitleBased';
  static const navigatorScenesNoSubtitle = 'navigator.scenesNoSubtitle';
  static const navigatorScenesChooseSubtitle = 'navigator.scenesChooseSubtitle';
  static const navigatorScenesChooseSubtitleHelp =
      'navigator.scenesChooseSubtitleHelp';
  static const navigatorScenesNoSubtitleCues = 'navigator.scenesNoSubtitleCues';
  static const navigatorSearchSubtitleCues = 'navigator.searchSubtitleCues';
  static const navigatorCouldNotSeekScene = 'navigator.couldNotSeekScene';
  static const navigatorAlbum = 'navigator.album';
  static const navigatorUrl = 'navigator.url';
  static const navigatorMenu = 'navigator.menu';
  static const navigatorSubtitles = 'navigator.subtitles';
  static const navigatorRemoteServers = 'navigator.remoteServers';
  static const navigatorBookmarks = 'navigator.bookmarks';
  static const navigatorCurrentFile = 'navigator.currentFile';
  static const navigatorChapters = 'navigator.chapters';
  static const navigatorNoCurrentFile = 'navigator.noCurrentFile';
  static const navigatorNoBookmarks = 'navigator.noBookmarks';
  static const navigatorNoSubtitleTracks = 'navigator.noSubtitleTracks';
  static const navigatorNoChapters = 'navigator.noChapters';
  static const navigatorChaptersMpvOnly = 'navigator.chaptersMpvOnly';
  static const navigatorCouldNotLoadChapters = 'navigator.couldNotLoadChapters';
  static const navigatorCouldNotSeekChapter = 'navigator.couldNotSeekChapter';
  static const navigatorCouldNotAutoSkipChapter =
      'navigator.couldNotAutoSkipChapter';
  static const navigatorOpenContainingFolder = 'navigator.openContainingFolder';
  static const navigatorOpenSubtitleNavigator =
      'navigator.openSubtitleNavigator';
  static const navigatorAutoSkipMatchingChapters =
      'navigator.autoSkipMatchingChapters';
  static const navigatorChapterSkipKeywords = 'navigator.chapterSkipKeywords';
  static const navigatorChapterSkipKeywordsHint =
      'navigator.chapterSkipKeywordsHint';
  static const navigatorPreviewOnHover = 'navigator.previewOnHover';
  static const navigatorThumbnailFailed = 'navigator.thumbnailFailed';
  static const navigatorHome = 'navigator.home';
  static const navigatorDesktop = 'navigator.desktop';
  static const navigatorDownloads = 'navigator.downloads';
  static const navigatorVideos = 'navigator.videos';
  static const navigatorMusic = 'navigator.music';
  static const navigatorPictures = 'navigator.pictures';
  static const navigatorDocuments = 'navigator.documents';
  static const navigatorParentFolder = 'navigator.parentFolder';
  static const navigatorLocation = 'navigator.location';
  static const navigatorGoToLocation = 'navigator.goToLocation';
  static const navigatorAddSupportedFiles = 'navigator.addSupportedFiles';
  static const navigatorSearchFilesFolders = 'navigator.searchFilesFolders';
  static const navigatorNoSupportedItems = 'navigator.noSupportedItems';
  static const navigatorCouldNotList = 'navigator.couldNotList';
  static const navigatorCouldNotListMountedLocations =
      'navigator.couldNotListMountedLocations';
  static const navigatorNoMediaInFolder = 'navigator.noMediaInFolder';
  static const navigatorAddedFilesToPlaylist = 'navigator.addedFilesToPlaylist';
  static const navigatorCouldNotOpenFile = 'navigator.couldNotOpenFile';
  static const navigatorMediaUrl = 'navigator.mediaUrl';
  static const navigatorOpen = 'navigator.open';
  static const navigatorNoSavedNavigators = 'navigator.noSavedNavigators';
  static const navigatorNoAlbumItems = 'navigator.noAlbumItems';
  static const navigatorCouldNotOpenUrl = 'navigator.couldNotOpenUrl';
  static const navigatorSettings = 'navigator.settings';
  static const navigatorHomeFolder = 'navigator.homeFolder';
  static const navigatorHomeFolderHint = 'navigator.homeFolderHint';
  static const navigatorSidebarWidth = 'navigator.sidebarWidth';
  static const navigatorOpacity = 'navigator.opacity';
  static const navigatorFontScale = 'navigator.fontScale';
  static const navigatorQuickLocations = 'navigator.quickLocations';
  static const navigatorShowSearch = 'navigator.showSearch';
  static const navigatorMountedLocations = 'navigator.mountedLocations';
  static const navigatorSections = 'navigator.sections';
  static const navigatorImagePreviewOnHover = 'navigator.imagePreviewOnHover';
  static const navigatorListView = 'navigator.listView';
  static const navigatorTileView = 'navigator.tileView';
  static const navigatorDetailsView = 'navigator.detailsView';
  static const navigatorThumbnailView = 'navigator.thumbnailView';
  static const navigatorView = 'navigator.view';
  static const navigatorFolderItem = 'navigator.folderItem';
  static const navigatorWindowSize = 'navigator.windowSize';
  static const navigatorWindowSizeAutomatic = 'navigator.windowSizeAutomatic';
  static const navigatorWindowSizeFullscreen = 'navigator.windowSizeFullscreen';
  static const navigatorWindowSizeCustom = 'navigator.windowSizeCustom';
  static const navigatorCustomSizePercent = 'navigator.customSizePercent';
  static const navigatorBackgroundColor = 'navigator.backgroundColor';
  static const navigatorSidebarColor = 'navigator.sidebarColor';
  static const navigatorTextColor = 'navigator.textColor';
  static const navigatorSecondaryTextColor = 'navigator.secondaryTextColor';
  static const navigatorFontFamily = 'navigator.fontFamily';
  static const navigatorFontFamilyHint = 'navigator.fontFamilyHint';
  static const navigatorChooseHomeFolder = 'navigator.chooseHomeFolder';
  static const navigatorCouldNotChooseFolder = 'navigator.couldNotChooseFolder';
  static const navigatorUseSystemHome = 'navigator.useSystemHome';
  static const navigatorSettingsSaved = 'navigator.settingsSaved';
  static const navigatorSettingsSaveFailed = 'navigator.settingsSaveFailed';

  // Dialogs
  static const dialogClearAllBookmarksTitle = 'dialog.clearAllBookmarksTitle';
  static const dialogClearAllBookmarksMessage =
      'dialog.clearAllBookmarksMessage';
  static const dialogClearAllSegmentsTitle = 'dialog.clearAllSegmentsTitle';
  static const dialogClearAllSegmentsMessage = 'dialog.clearAllSegmentsMessage';
  static const dialogDeleteFileTitle = 'dialog.deleteFileTitle';
  static const dialogDeleteFileMessage = 'dialog.deleteFileMessage';

  // Snackbars
  static const snackPlaylistShuffled = 'snack.playlistShuffled';
  static const snackPlaylistShuffledMsg = 'snack.playlistShuffledMsg';
  static const snackPlaylistEndBehaviorUpdated =
      'snack.playlistEndBehaviorUpdated';
  static const snackPlaylistEndHomeMsg = 'snack.playlistEndHomeMsg';
  static const snackPlaylistEndShutdownMsg = 'snack.playlistEndShutdownMsg';
  static const snackPlaylistBehaviorUpdated = 'snack.playlistBehaviorUpdated';
  static const snackPlaylistLoadClearMsg = 'snack.playlistLoadClearMsg';
  static const snackPlaylistLoadAppendMsg = 'snack.playlistLoadAppendMsg';
  static const snackBookmarkAdded = 'snack.bookmarkAdded';
  static const snackBookmarkAddedMsg = 'snack.bookmarkAddedMsg';
  static const snackFailedAddBookmark = 'snack.failedAddBookmark';
  static const snackBookmarkExists = 'snack.bookmarkExists';
  static const snackBookmarkDeleted = 'snack.bookmarkDeleted';
  static const snackBookmarkDeletedMsg = 'snack.bookmarkDeletedMsg';
  static const snackFailedDeleteBookmark = 'snack.failedDeleteBookmark';
  static const snackFailedUpdateBookmarkName = 'snack.failedUpdateBookmarkName';
  static const snackNoBookmarksAvailable = 'snack.noBookmarksAvailable';
  static const snackJumpedFirstBookmark = 'snack.jumpedFirstBookmark';
  static const snackJumpedBookmark = 'snack.jumpedBookmark';
  static const snackJumpedLastBookmark = 'snack.jumpedLastBookmark';
  static const snackJumpedToTime = 'snack.jumpedToTime';
  static const snackBookmarksCleared = 'snack.bookmarksCleared';
  static const snackBookmarksClearedMsg = 'snack.bookmarksClearedMsg';
  static const snackFailedClearBookmarks = 'snack.failedClearBookmarks';
  static const snackABLoopsLoaded = 'snack.abLoopsLoaded';
  static const snackSegmentsLoadedFrom = 'snack.segmentsLoadedFrom';
  static const snackFailedLoadPBF = 'snack.failedLoadPBF';
  static const snackSegmentAdded = 'snack.segmentAdded';
  static const snackSegmentAddedMsg = 'snack.segmentAddedMsg';
  static const snackFailedAddSegment = 'snack.failedAddSegment';
  static const snackUnableGetPosition = 'snack.unableGetPosition';
  static const snackSegmentUpdated = 'snack.segmentUpdated';
  static const snackFailedUpdateSegment = 'snack.failedUpdateSegment';
  static const snackSegmentDeleted = 'snack.segmentDeleted';
  static const snackSegmentDeletedMsg = 'snack.segmentDeletedMsg';
  static const snackFailedDeleteSegment = 'snack.failedDeleteSegment';
  static const snackSegmentsCleared = 'snack.segmentsCleared';
  static const snackSegmentsClearedMsg = 'snack.segmentsClearedMsg';
  static const snackFailedClearSegments = 'snack.failedClearSegments';
  static const snackImportSuccessful = 'snack.importSuccessful';
  static const snackImportSuccessfulMsg = 'snack.importSuccessfulMsg';
  static const snackFailedImportPBF = 'snack.failedImportPBF';
  static const snackNoSegmentsToExport = 'snack.noSegmentsToExport';
  static const snackExportABLoopsTitle = 'snack.exportABLoopsTitle';
  static const snackExportSuccessful = 'snack.exportSuccessful';
  static const snackExportSuccessfulMsg = 'snack.exportSuccessfulMsg';
  static const snackFailedExportPBF = 'snack.failedExportPBF';
  static const snackNoABLoopSegments = 'snack.noABLoopSegments';
  static const snackABLoopStarted = 'snack.abLoopStarted';
  static const snackABLoopStopped = 'snack.abLoopStopped';
  static const snackNoSegments = 'snack.noSegments';
  static const snackJumpedToSegment = 'snack.jumpedToSegment';
  static const snackAudioTrackChanged = 'snack.audioTrackChanged';
  static const snackAudioTrackChangedMsg = 'snack.audioTrackChangedMsg';
  static const snackFailedSwitchAudioTrack = 'snack.failedSwitchAudioTrack';
  static const snackSubtitleLoaded = 'snack.subtitleLoaded';
  static const snackSubtitleLoadedMsg = 'snack.subtitleLoadedMsg';
  static const snackSubtitleFormatError = 'snack.subtitleFormatError';
  static const snackFillAllFields = 'snack.fillAllFields';
  static const snackAlreadyAdded = 'snack.alreadyAdded';
  static const snackAlreadyAddedMsg = 'snack.alreadyAddedMsg';
  static const snackPlaylistCreated = 'snack.playlistCreated';
  static const snackPlaylistCreatedMsg = 'snack.playlistCreatedMsg';
  static const snackFailedDeleteFile = 'snack.failedDeleteFile';
  static const snackDeleted = 'snack.deleted';
  static const snackDeletedAndSkipped = 'snack.deletedAndSkipped';
  static const snackDeletedSuccessfully = 'snack.deletedSuccessfully';
  static const snackKeyBindingUpdated = 'snack.keyBindingUpdated';
  static const snackSwappedKeys = 'snack.swappedKeys';
  static const snackKeyAssignedTo = 'snack.keyAssignedTo';
  static const snackResetComplete = 'snack.resetComplete';
  static const snackResetCompleteMsg = 'snack.resetCompleteMsg';
  static const snackErrorLaunchingUrl = 'snack.errorLaunchingUrl';

  // Seek settings
  static const seekTitle = 'seek.title';
  static const seekResetMsg = 'seek.resetMsg';
  static const seekResetToDefaults = 'seek.resetToDefaults';
  static const seekSeekMode = 'seek.seekMode';
  static const seekRegularSeek = 'seek.regularSeek';
  static const seekBigSeek = 'seek.bigSeek';
  static const seekAdaptive = 'seek.adaptive';
  static const seekAdaptiveDesc = 'seek.adaptiveDesc';
  static const seekFixed = 'seek.fixed';
  static const seekFixedDesc = 'seek.fixedDesc';
  static const seekRangePercentSmall = 'seek.rangePercentSmall';
  static const seekRangePercentBig = 'seek.rangePercentBig';
  static const seekRangeSeconds = 'seek.rangeSeconds';

  // Subtitle settings
  static const subtitleTitle = 'subtitle.title';
  static const subtitleTabFont = 'subtitle.tabFont';
  static const subtitleTabPosition = 'subtitle.tabPosition';
  static const subtitleTabAdvanced = 'subtitle.tabAdvanced';
  static const subtitleTabLoading = 'subtitle.tabLoading';
  static const subtitleAutoLoadMode = 'subtitle.autoLoadMode';
  static const subtitleAutoLoadOff = 'subtitle.autoLoadOff';
  static const subtitleAutoLoadExact = 'subtitle.autoLoadExact';
  static const subtitleAutoLoadFuzzy = 'subtitle.autoLoadFuzzy';
  static const subtitleAutoLoadAll = 'subtitle.autoLoadAll';
  static const subtitlePreferredLanguages = 'subtitle.preferredLanguages';
  static const subtitlePreferredLanguagesHint =
      'subtitle.preferredLanguagesHint';
  static const subtitlePreferredLanguagesHelp =
      'subtitle.preferredLanguagesHelp';
  static const subtitleCodepage = 'subtitle.codepage';
  static const subtitleCodepageHelp = 'subtitle.codepageHelp';
  static const subtitleClipboardCopied = 'subtitle.clipboardCopied';
  static const subtitleClipboardNoText = 'subtitle.clipboardNoText';
  static const subtitleClipboardBackendRequired =
      'subtitle.clipboardBackendRequired';
  static const subtitleSearchPaths = 'subtitle.searchPaths';
  static const subtitleAddSearchPath = 'subtitle.addSearchPath';
  static const subtitleRemoveSearchPath = 'subtitle.removeSearchPath';
  static const subtitleAutoReload = 'subtitle.autoReload';
  static const subtitleAutoReloadHelp = 'subtitle.autoReloadHelp';
  static const subtitleLoadingSave = 'subtitle.loadingSave';
  static const subtitleLoadingSaved = 'subtitle.loadingSaved';
  static const subtitleLoadingInvalidLanguages =
      'subtitle.loadingInvalidLanguages';
  static const subtitleLoadingApplyOnNextOpen =
      'subtitle.loadingApplyOnNextOpen';
  static const subtitleLoadingBackendRequired =
      'subtitle.loadingBackendRequired';
  static const subtitleResetMsg = 'subtitle.resetMsg';
  static const subtitleResetToDefaults = 'subtitle.resetToDefaults';
  static const subtitleFont = 'subtitle.font';
  static const subtitleSize = 'subtitle.size';
  static const subtitleBold = 'subtitle.bold';
  static const subtitleItalic = 'subtitle.italic';
  static const subtitleUnderline = 'subtitle.underline';
  static const subtitleStrikethrough = 'subtitle.strikethrough';
  static const subtitleLetterSpacing = 'subtitle.letterSpacing';
  static const subtitleLetterSpacingHelp = 'subtitle.letterSpacingHelp';
  static const subtitleStyleBackendHelp = 'subtitle.styleBackendHelp';
  static const subtitlePreview = 'subtitle.preview';
  static const subtitleSampleText = 'subtitle.sampleText';
  static const subtitleUp = 'subtitle.up';
  static const subtitleDown = 'subtitle.down';
  static const subtitleLeft = 'subtitle.left';
  static const subtitleRight = 'subtitle.right';
  static const subtitleVerticalHorizontal = 'subtitle.verticalHorizontal';
  static const subtitleTextAlignment = 'subtitle.textAlignment';
  static const subtitleTextColor = 'subtitle.textColor';
  static const subtitleText = 'subtitle.text';
  static const subtitleBackgroundColor = 'subtitle.backgroundColor';
  static const subtitleBackground = 'subtitle.background';
  static const subtitleOutlineWidth = 'subtitle.outlineWidth';
  static const subtitlePickColor = 'subtitle.pickColor';
  static const subtitleSelectColor = 'subtitle.selectColor';
  static const subtitleSelectColorShade = 'subtitle.selectColorShade';
  static const subtitleDone = 'subtitle.done';

  // Keyboard bindings
  static const keyboardLoading = 'keyboard.loading';
  static const keyboardTitle = 'keyboard.title';
  static const keyboardEnabled = 'keyboard.enabled';
  static const keyboardDisabled = 'keyboard.disabled';
  static const keyboardInstruction = 'keyboard.instruction';
  static const keyboardDisabledWarning = 'keyboard.disabledWarning';
  static const keyboardPressAnyKey = 'keyboard.pressAnyKey';
  static const keyboardUnassigned = 'keyboard.unassigned';
  static const keyboardHoldCtrlShift = 'keyboard.holdCtrlShift';
  static const keyboardHoldShift = 'keyboard.holdShift';
  static const keyboardHoldCtrl = 'keyboard.holdCtrl';
  static const keyboardHoldAlt = 'keyboard.holdAlt';
  static const keyboardHoldCtrlAlt = 'keyboard.holdCtrlAlt';
  static const keyboardHoldCtrlAltShift = 'keyboard.holdCtrlAltShift';
  static const keyboardPressKeyFor = 'keyboard.pressKeyFor';
  static const kbdPlayPause = 'kbd.playPause';
  static const kbdEnterFullscreen = 'kbd.enterFullscreen';
  static const kbdFullscreenStretch = 'kbd.fullscreenStretch';
  static const fullscreenStretchUnavailableWithExternalSink =
      'fullscreen.stretchUnavailableWithExternalSink';
  static const kbdToggleMaximize = 'kbd.toggleMaximize';
  static const kbdSeekBackward = 'kbd.seekBackward';
  static const kbdSeekForward = 'kbd.seekForward';
  static const kbdBigSeekBackward = 'kbd.bigSeekBackward';
  static const kbdBigSeekForward = 'kbd.bigSeekForward';
  static const kbdVolumeUp = 'kbd.volumeUp';
  static const kbdVolumeDown = 'kbd.volumeDown';
  static const kbdToggleMute = 'kbd.toggleMute';
  static const kbdToggleSubtitles = 'kbd.toggleSubtitles';
  static const kbdExitFullscreen = 'kbd.exitFullscreen';
  static const kbdTogglePlaylist = 'kbd.togglePlaylist';
  static const kbdToggleDeveloperLog = 'kbd.toggleDeveloperLog';
  static const kbdToggleKeyboardBindings = 'kbd.toggleKeyboardBindings';
  static const kbdDecreaseSpeed = 'kbd.decreaseSpeed';
  static const kbdIncreaseSpeed = 'kbd.increaseSpeed';
  static const kbdNextTrack = 'kbd.nextTrack';
  static const kbdPreviousTrack = 'kbd.previousTrack';
  static const kbdDeleteAndSkip = 'kbd.deleteAndSkip';
  static const kbdShufflePlaylist = 'kbd.shufflePlaylist';
  static const kbdRemoveUnavailablePlaylistItems =
      'kbd.removeUnavailablePlaylistItems';
  static const kbdAddBookmark = 'kbd.addBookmark';
  static const kbdNextBookmark = 'kbd.nextBookmark';
  static const kbdPreviousBookmark = 'kbd.previousBookmark';
  static const kbdToggleBookmarkList = 'kbd.toggleBookmarkList';
  static const kbdAddAbLoopSegment = 'kbd.addAbLoopSegment';
  static const kbdToggleAbLoopOverlay = 'kbd.toggleAbLoopOverlay';
  static const kbdToggleAbLoopPlayback = 'kbd.toggleAbLoopPlayback';
  static const kbdPreviousAbLoopSegment = 'kbd.previousAbLoopSegment';
  static const kbdNextAbLoopSegment = 'kbd.nextAbLoopSegment';
  static const kbdExportAbLoops = 'kbd.exportAbLoops';
  static const kbdOpenFile = 'kbd.openFile';
  static const kbdAddCurrentItemToFavorites = 'kbd.addCurrentItemToFavorites';
  static const kbdAddCurrentFolderToFavorites =
      'kbd.addCurrentFolderToFavorites';
  static const kbdDefaultOpenAction = 'kbd.defaultOpenAction';
  static const kbdOpenVideoDevice = 'kbd.openVideoDevice';
  static const kbdOpenAnalogTv = 'kbd.openAnalogTv';
  static const kbdOpenDigitalTv = 'kbd.openDigitalTv';
  static const kbdOpenDeviceSettings = 'kbd.openDeviceSettings';
  static const kbdOpenBluRay = 'kbd.openBluRay';
  static const kbdToggleVideoColorControls = 'kbd.toggleVideoColorControls';
  static const kbdDecreaseVideoBrightness = 'kbd.decreaseVideoBrightness';
  static const kbdIncreaseVideoBrightness = 'kbd.increaseVideoBrightness';
  static const kbdDecreaseVideoContrast = 'kbd.decreaseVideoContrast';
  static const kbdIncreaseVideoContrast = 'kbd.increaseVideoContrast';
  static const kbdDecreaseVideoSaturation = 'kbd.decreaseVideoSaturation';
  static const kbdIncreaseVideoSaturation = 'kbd.increaseVideoSaturation';
  static const kbdDecreaseVideoHue = 'kbd.decreaseVideoHue';
  static const kbdIncreaseVideoHue = 'kbd.increaseVideoHue';
  static const kbdCycleVideoBottomMargin = 'kbd.cycleVideoBottomMargin';
  static const kbdToggleVideoDeinterlace = 'kbd.toggleVideoDeinterlace';
  static const kbdFrameSizeCyclePresets = 'kbd.frameSizeCyclePresets';
  static const kbdFrameSizeZoomIn = 'kbd.frameSizeZoomIn';
  static const kbdFrameSizeZoomOut = 'kbd.frameSizeZoomOut';
  static const kbdFrameSizeStretchHorizontal = 'kbd.frameSizeStretchHorizontal';
  static const kbdFrameSizeCompressHorizontal =
      'kbd.frameSizeCompressHorizontal';
  static const kbdFrameSizeStretchVertical = 'kbd.frameSizeStretchVertical';
  static const kbdFrameSizeCompressVertical = 'kbd.frameSizeCompressVertical';
  static const kbdFrameSizeMoveRight = 'kbd.frameSizeMoveRight';
  static const kbdFrameSizeMoveLeft = 'kbd.frameSizeMoveLeft';
  static const kbdFrameSizeMoveUp = 'kbd.frameSizeMoveUp';
  static const kbdFrameSizeMoveDown = 'kbd.frameSizeMoveDown';
  static const kbdFrameSizeActualPosition = 'kbd.frameSizeActualPosition';
  static const kbdOpenUrl = 'kbd.openUrl';
  static const kbdOpenFolder = 'kbd.openFolder';
  static const kbdOpenRemote = 'kbd.openRemote';
  static const kbdOpenClipboard = 'kbd.openClipboard';
  static const kbdReopenCurrentItem = 'kbd.reopenCurrentItem';
  static const kbdLoadSubtitle = 'kbd.loadSubtitle';
  static const kbdCycleSubtitleTrack = 'kbd.cycleSubtitleTrack';
  static const kbdReloadSubtitle = 'kbd.reloadSubtitle';
  static const kbdToggleSubtitleBold = 'kbd.toggleSubtitleBold';
  static const kbdIncreaseSubtitleSize = 'kbd.increaseSubtitleSize';
  static const kbdDecreaseSubtitleSize = 'kbd.decreaseSubtitleSize';
  static const kbdOpenScreenCapture = 'kbd.openScreenCapture';
  static const kbdBrowserWindow = 'kbd.browserWindow';
  static const kbdOpenControlPanel = 'kbd.openControlPanel';
  static const kbdOpenPreferences = 'kbd.openPreferences';
  static const kbdToggleAudioEqualizer = 'kbd.toggleAudioEqualizer';
  static const kbdIncreaseSystemVolume = 'kbd.increaseSystemVolume';
  static const kbdOpenMenuNavigator = 'kbd.openMenuNavigator';
  static const kbdOpenSubtitleNavigator = 'kbd.openSubtitleNavigator';
  static const kbdScreenCaptureSettings = 'kbd.screenCaptureSettings';
  static const kbdSelectCaptureArea1 = 'kbd.selectCaptureArea1';
  static const kbdSelectCaptureArea2 = 'kbd.selectCaptureArea2';
  static const kbdCapturePipArea1 = 'kbd.capturePipArea1';
  static const kbdCapturePipArea2 = 'kbd.capturePipArea2';
  static const snackSubtitleReloadUnavailable =
      'snack.subtitleReloadUnavailable';

  // A-B Loop
  static const abLoopSegments = 'abLoop.segments';
  static const abLoopNoVideo = 'abLoop.noVideo';
  static const abLoopActive = 'abLoop.active';
  static const abLoopInactive = 'abLoop.inactive';
  static const abLoopNewSegment = 'abLoop.newSegment';
  static const abLoopStart = 'abLoop.start';
  static const abLoopStop = 'abLoop.stop';
  static const abLoopImportPBF = 'abLoop.importPBF';
  static const abLoopExportPBF = 'abLoop.exportPBF';
  static const abLoopClearAll = 'abLoop.clearAll';
  static const abLoopEmptyTitle = 'abLoop.emptyTitle';
  static const abLoopEmptyHint = 'abLoop.emptyHint';
  static const abLoopKeyNew = 'abLoop.keyNew';
  static const abLoopKeyToggle = 'abLoop.keyToggle';
  static const abLoopKeyPrev = 'abLoop.keyPrev';
  static const abLoopKeyNext = 'abLoop.keyNext';
  static const abLoopJumpToSegment = 'abLoop.jumpToSegment';
  static const abLoopEditSegment = 'abLoop.editSegment';
  static const abLoopDeleteSegment = 'abLoop.deleteSegment';

  // A-B Loop editor
  static const abLoopEditorEditTitle = 'abLoopEditor.editTitle';
  static const abLoopEditorAddTitle = 'abLoopEditor.addTitle';
  static const abLoopEditorPointA = 'abLoopEditor.pointA';
  static const abLoopEditorHhmmss = 'abLoopEditor.hhmmss';
  static const abLoopEditorUseCurrentPosition =
      'abLoopEditor.useCurrentPosition';
  static const abLoopEditorDuration = 'abLoopEditor.duration';
  static const abLoopEditorDurationHint = 'abLoopEditor.durationHint';
  static const abLoopEditorSec = 'abLoopEditor.sec';
  static const abLoopEditorLoopCount = 'abLoopEditor.loopCount';
  static const abLoopEditorLoopCountHint = 'abLoopEditor.loopCountHint';
  static const abLoopEditorEnableRepeatDelay = 'abLoopEditor.enableRepeatDelay';
  static const abLoopEditorRepeatDelay = 'abLoopEditor.repeatDelay';
  static const abLoopEditorRepeatDelayHint = 'abLoopEditor.repeatDelayHint';
  static const abLoopEditorTitle = 'abLoopEditor.title';
  static const abLoopEditorTitleHint = 'abLoopEditor.titleHint';
  static const abLoopEditorUpdate = 'abLoopEditor.update';
  static const abLoopEditorAdd = 'abLoopEditor.add';
  static const abLoopEditorInvalidLoopCount = 'abLoopEditor.invalidLoopCount';
  static const abLoopEditorInvalidLoopCountMsg =
      'abLoopEditor.invalidLoopCountMsg';
  static const abLoopEditorInvalidDuration = 'abLoopEditor.invalidDuration';
  static const abLoopEditorInvalidDurationMsg =
      'abLoopEditor.invalidDurationMsg';
  static const abLoopEditorInvalidInput = 'abLoopEditor.invalidInput';
  static const abLoopEditorInvalidInputMsg = 'abLoopEditor.invalidInputMsg';

  // Bookmarks
  static const bookmarkTitle = 'bookmark.title';
  static const bookmarkEmptyTitle = 'bookmark.emptyTitle';
  static const bookmarkEmptyHint = 'bookmark.emptyHint';
  static const bookmarkKeyAdd = 'bookmark.keyAdd';
  static const bookmarkKeyNext = 'bookmark.keyNext';
  static const bookmarkKeyPrevious = 'bookmark.keyPrevious';
  static const bookmarkDefaultName = 'bookmark.defaultName';
  static const bookmarkEnterName = 'bookmark.enterName';
  static const bookmarkJumpToTooltip = 'bookmark.jumpToTooltip';
  static const bookmarkEditNameTooltip = 'bookmark.editNameTooltip';
  static const bookmarkDeleteTooltip = 'bookmark.deleteTooltip';
  static const bookmarkClearAllTooltip = 'bookmark.clearAllTooltip';
  static const bookmarkEditorTitle = 'bookmark.editorTitle';
  static const bookmarkCurrentFile = 'bookmark.currentFile';
  static const bookmarkCurrentPlaylist = 'bookmark.currentPlaylist';
  static const bookmarkSearch = 'bookmark.search';
  static const bookmarkNoResults = 'bookmark.noResults';
  static const bookmarkEditTime = 'bookmark.editTime';
  static const bookmarkBatchChangeTime = 'bookmark.batchChangeTime';
  static const bookmarkBatchOffsetLabel = 'bookmark.batchOffsetLabel';
  static const bookmarkBatchOffsetInvalid = 'bookmark.batchOffsetInvalid';
  static const bookmarkSelectForBatch = 'bookmark.selectForBatch';
  static const bookmarkTimeAlreadyExists = 'bookmark.timeAlreadyExists';
  static const bookmarkSaveFailed = 'bookmark.saveFailed';

  // Audio
  static const audioTrack = 'audio.track';

  // Playlist
  static const playlistTitle = 'playlist.title';
  static const playlistAddNewPlaylist = 'playlist.addNewPlaylist';
  static const playlistName = 'playlist.playlistName';
  static const playlistNoFolderSelected = 'playlist.noFolderSelected';
  static const playlistBrowse = 'playlist.browse';
  static const playlistCreatePlaylist = 'playlist.createPlaylist';
  static const playlistRename = 'playlist.rename';
  static const playlistRenameTitle = 'playlist.renameTitle';
  static const playlistSort = 'playlist.sort';
  static const playlistSortName = 'playlist.sortName';
  static const playlistSortExtension = 'playlist.sortExtension';
  static const playlistSortDuration = 'playlist.sortDuration';
  static const playlistSortSize = 'playlist.sortSize';
  static const playlistSortModified = 'playlist.sortModified';
  static const playlistSortRandom = 'playlist.sortRandom';
  static const playlistSortAscending = 'playlist.sortAscending';
  static const playlistSortDescending = 'playlist.sortDescending';
  static const playlistSortByName = 'playlist.sortByName';
  static const playlistSortByExtension = 'playlist.sortByExtension';
  static const playlistSortBySize = 'playlist.sortBySize';
  static const playlistSortByDuration = 'playlist.sortByDuration';
  static const playlistSortByModifiedDate = 'playlist.sortByModifiedDate';
  static const playlistSortRandomly = 'playlist.sortRandomly';
  static const playlistSearch = 'playlist.search';
  static const playlistSearchHint = 'playlist.searchHint';
  static const playlistSelectionMode = 'playlist.selectionMode';
  static const playlistSelectedCount = 'playlist.selectedCount';
  static const playlistSelectAllVisible = 'playlist.selectAllVisible';
  static const playlistInvertVisibleSelection =
      'playlist.invertVisibleSelection';
  static const playlistRemoveDuplicates = 'playlist.removeDuplicates';
  static const playlistRemoveMissingLocalItems =
      'playlist.removeMissingLocalItems';
  static const playlistMoreRemoveActions = 'playlist.moreRemoveActions';
  static const playlistRemoveAll = 'playlist.removeAll';
  static const playlistRemoveAllConfirmTitle = 'playlist.removeAllConfirmTitle';
  static const playlistRemoveAllConfirmMessage =
      'playlist.removeAllConfirmMessage';
  static const playlistRemoveSelected = 'playlist.removeSelected';
  static const playlistRemoveUnselected = 'playlist.removeUnselected';
  static const playlistAddFiles = 'playlist.addFiles';
  static const playlistAddFolder = 'playlist.addFolder';
  static const playlistMoveUp = 'playlist.moveUp';
  static const playlistMoveDown = 'playlist.moveDown';
  static const playlistCopyLocations = 'playlist.copyLocations';
  static const playlistCopiedLocations = 'playlist.copiedLocations';

  // Album
  static const albumPlay = 'album.play';
  static const albumShowInFinder = 'album.showInFinder';
  static const albumShowInExplorer = 'album.showInExplorer';
  static const albumCopyFilePath = 'album.copyFilePath';
  static const albumFilePath = 'album.filePath';
  static const albumFileProperties = 'album.fileProperties';
  static const albumRemoveFromPlaylist = 'album.removeFromPlaylist';
  static const albumDeleteFromDisk = 'album.deleteFromDisk';
  static const albumName = 'album.name';
  static const albumFormat = 'album.format';
  static const albumSize = 'album.size';
  static const albumModified = 'album.modified';
  static const albumLocation = 'album.location';
  static const albumNa = 'album.na';
  static const albumFileNotFound = 'album.fileNotFound';
  static const albumFailedGetProperties = 'album.failedGetProperties';

  // About
  static const aboutViewOnGitHub = 'about.viewOnGitHub';
  static const aboutVersion = 'about.version';
  static const aboutPlatform = 'about.platform';
  static const aboutDartRuntime = 'about.dartRuntime';
  static const aboutViewLicense = 'about.viewLicense';
  static const aboutCopyInfo = 'about.copyInfo';

  // Developer log
  static const devLogTitle = 'devLog.title';
  static const devLogClearLogs = 'devLog.clearLogs';
}

cmake_minimum_required(VERSION 3.16)

project(communityAppClient VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD 17)
set(QT_QML_GENERATE_QMLLS_INI ON)

# Qt 模块：Quick(界面) QuickControls2(控件) QuickLayouts(布局) QuickDialogs2(文件选择对话框) Network(HTTP) Multimedia(音频输出)
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts QuickDialogs2 Network Multimedia)

# FFmpeg 配置：客户端用于视频解码播放（移植自 videoPlayer 项目）
# 可通过命令行 -DFFMPEG_ROOT=<path> 覆盖默认路径
if(NOT DEFINED FFMPEG_ROOT)
    set(FFMPEG_ROOT "D:/ffmpeg/ffmpeg-master-latest-win64-gpl-shared" CACHE PATH "FFmpeg 安装根目录")
endif()
set(FFMPEG_INCLUDE_DIR "${FFMPEG_ROOT}/include")
set(FFMPEG_LIB_DIR "${FFMPEG_ROOT}/lib")

qt_standard_project_setup(REQUIRES 6.8)

# Content of downloaded design from Figma or similar
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

# ========== 源文件清单 ==========
# 业务层
set(CLIENT_BUSINESS_SOURCES
    main.cpp
    src/core/logging.cpp
    src/core/apiclient.cpp
    src/core/authmanager.cpp
    src/core/models/postlistmodel.cpp
    src/core/models/videolistmodel.cpp
    src/core/models/commentlistmodel.cpp
    src/core/models/messagelistmodel.cpp
    src/core/models/favoritelistmodel.cpp
)

# 视频管线（FFmpeg 解码 + 渲染 + 缩略图 + 音频输出）
set(CLIENT_VIDEOPLAYER_SOURCES
    src/videoplayer/FFmpegDecoder.cpp
    src/videoplayer/FFmpegLog.cpp
    src/videoplayer/MediaPlayerCore.cpp
    src/videoplayer/AudioOutput.cpp
    src/videoplayer/VideoRenderer.cpp
    src/videoplayer/ThumbnailGenerator.cpp
    src/videoplayer/ThumbnailImageProvider.cpp
    src/videoplayer/FileScanner.cpp
    src/videoplayer/HWAccelHelper.cpp
    src/videoplayer/FormatHelper.cpp
    src/videoplayer/Theme.cpp
    src/videoplayer/PlaylistModel.cpp
)

set(CLIENT_SOURCES
    ${CLIENT_BUSINESS_SOURCES}
    ${CLIENT_VIDEOPLAYER_SOURCES}
)

qt_add_executable(appcommunityAppClient
    ${CLIENT_SOURCES}
)

# ========== 主 QML 模块：communityAppClient ==========
# 包含业务层 QML（Main, AppWindow, Theme, components, pages, views）
#
# Theme.qml 声明了 `pragma Singleton`，但 Qt 6.8 的 CMake 不自动扫描该指令。
# qmldir 生成（Qt6QmlMacros.cmake:3292）仅检查 QT_QML_SINGLETON_TYPE 源文件属性。
# 若不显式设置，qmldir 会将 Theme 注册为普通类型（非 singleton），
# QML 中 Theme.xxx 访问类型名而非实例 → 返回 undefined。
# 必须在 qt_add_qml_module 之前设置此属性。
set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(appcommunityAppClient
    URI communityAppClient
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/AppWindow.qml
        qml/Theme.qml
        # 基础组件
        qml/components/AppButton.qml
        qml/components/AppTextField.qml
        qml/components/AppTextArea.qml
        qml/components/Card.qml
        qml/components/Avatar.qml
        qml/components/SearchBar.qml
        qml/components/Pagination.qml
        qml/components/EmptyState.qml
        qml/components/LoadingIndicator.qml
        qml/components/ImageThumbnail.qml
        qml/components/PostCard.qml
        qml/components/VideoCard.qml
        qml/components/CommentItem.qml
        # 页面
        qml/pages/LoginPage.qml
        qml/pages/CommunityPostsPage.qml
        qml/pages/CommunityVideosPage.qml
        qml/pages/ProfilePage.qml
        qml/pages/PublishPostPage.qml
        qml/pages/PublishVideoPage.qml
        qml/pages/MyPostsPage.qml
        qml/pages/MyVideosPage.qml
        qml/pages/MyFavPostsPage.qml
        qml/pages/MyFavVideosPage.qml
        qml/pages/MessagesPage.qml
        # 弹层
        qml/views/PostDetailView.qml
        qml/views/VideoDetailView.qml
        qml/views/UserInfoView.qml
    RESOURCES
        resources/icons/home.svg
        resources/icons/video.svg
        resources/icons/user.svg
        resources/icons/edit.svg
        resources/icons/message.svg
        resources/icons/star.svg
        resources/icons/star_filled.svg
        resources/icons/logout.svg
        resources/icons/image.svg
        resources/icons/upload.svg
        resources/icons/delete.svg
        resources/icons/back.svg
        resources/icons/search.svg
        resources/icons/search_clear.svg
        resources/icons/close.svg
        resources/icons/send.svg
        resources/icons/play.svg
        resources/icons/pause.svg
        resources/icons/volume.svg
        resources/icons/volume_mute.svg
        resources/icons/fullscreen.svg
        resources/icons/fullscreen_exit.svg
        resources/icons/folder.svg
        resources/icons/maximize.svg
        resources/icons/minimize.svg
        resources/icons/restore.svg
)

# ========== 视频播放器 QML 模块：videoPlayer ==========
# 独立静态库承载 videoPlayer QML 模块。
# Qt 6.8 不允许在同一 target 上调用两次 qt_add_qml_module（"already has a qmltypes file set"），
# 因此为 videoPlayer 模块单独建一个 STATIC 库 target，再链接到主可执行文件。
# 这些组件通过 `import videoPlayer 1.0` 被 communityAppClient 模块下的 VideoDetailView 引用。
# C++ 类型（VideoRenderer, Theme）在 main.cpp 通过 qmlRegisterType / qmlRegisterSingletonInstance
# 注册到 videoPlayer URI，与该 QML 模块合并。
qt_add_library(videoPlayerQml STATIC)
# NO_PLUGIN: 不生成 QQmlEngineExtensionPlugin（videoPlayerQmlplugin / *_init target）。
#
# 原因：C++ 类型（VideoRenderer / Theme）在 main.cpp 通过 qmlRegisterType /
# qmlRegisterSingletonInstance 手动注册到 videoPlayer URI。若同时生成插件，
# 插件的 registerTypes() 会再次调用 qml_register_types_videoPlayer() →
# qmlRegisterModule("videoPlayer", 1, 0)，与 main.cpp 的类型注册冲突，报：
#   static plugin "videoPlayerPlugin" cannot be loaded:
#   Namespace 'videoPlayer' has already been used for type registration
#
# 使用 NO_PLUGIN 后：
# - 不创建插件 target，无需链接 videoPlayerQmlplugin / *_init
# - qmldir 不含 linktarget / plugin / classname 行（引擎不会查找插件）
# - QML 文件与 qmldir 仍编译进 Qt 资源（经 libvideoPlayerQml.a 链接），
#   引擎通过 qrc:/qt/qml/videoPlayer/ 路径发现模块
# - C++ 类型由 main.cpp 手动注册，与 QML 文件合并到同一 videoPlayer URI
qt_add_qml_module(videoPlayerQml
    URI videoPlayer
    VERSION 1.0
    NO_PLUGIN
    QML_FILES
        qml/videoplayer/VideoPlayerArea.qml
        qml/videoplayer/ControlBar.qml
        qml/videoplayer/ProgressBar.qml
        qml/videoplayer/VolumeSlider.qml
        qml/videoplayer/RateMenu.qml
        qml/videoplayer/QualityMenu.qml
        qml/videoplayer/EncodeMenu.qml
)
target_link_libraries(appcommunityAppClient PRIVATE videoPlayerQml)

target_include_directories(appcommunityAppClient PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${FFMPEG_INCLUDE_DIR}
)

target_link_directories(appcommunityAppClient PRIVATE ${FFMPEG_LIB_DIR})

target_link_libraries(appcommunityAppClient PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::QuickLayouts
    Qt6::QuickDialogs2
    Qt6::Network
    Qt6::Multimedia
    # FFmpeg 七个库（客户端用于视频解码播放）
    avcodec
    avformat
    avfilter
    avdevice
    swscale
    swresample
    avutil
)

# Qt for iOS/macOS settings
set_target_properties(appcommunityAppClient PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

# 复制 FFmpeg 运行时 DLL 到输出目录
add_custom_command(TARGET appcommunityAppClient POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/avcodec-62.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/avformat-62.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/avutil-60.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/swscale-9.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/swresample-6.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/avfilter-11.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${FFMPEG_ROOT}/bin/avdevice-62.dll"
        "$<TARGET_FILE_DIR:appcommunityAppClient>/"
)

install(TARGETS appcommunityAppClient
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

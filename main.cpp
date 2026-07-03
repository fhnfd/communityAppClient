#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QLoggingCategory>

// 业务层
#include "core/apiclient.h"
#include "core/authmanager.h"
#include "core/models/postlistmodel.h"
#include "core/models/videolistmodel.h"
#include "core/models/commentlistmodel.h"
#include "core/models/messagelistmodel.h"
#include "core/models/favoritelistmodel.h"

// 视频管线
#include "videoplayer/FFmpegLog.h"
#include "videoplayer/Theme.h"
#include "videoplayer/MediaPlayerCore.h"
#include "videoplayer/PlaylistModel.h"
#include "videoplayer/VideoRenderer.h"
#include "videoplayer/ThumbnailImageProvider.h"

/**
 * @file main.cpp
 * @brief 应用入口
 *
 * 注册全部 C++ 类型到 QML：
 * - 业务单例（ApiClient / AuthManager）作为 contextProperty
 * - 列表模型（PostListModel 等）作为 contextProperty
 * - MediaPlayerCore / PlaylistModel 作为 contextProperty（供 qml/videoplayer/ 组件使用）
 * - VideoRenderer / Theme 注册到 videoPlayer URI（匹配 qml/videoplayer/*.qml 的 import videoPlayer 1.0）
 * - ThumbnailImageProvider 注册为 image://thumbnail
 *
 * 最终通过 engine.loadFromModule("communityAppClient", "Main") 加载主 QML。
 */
int main(int argc, char *argv[])
{
    QGuiApplication::setOrganizationName("CommunityApp");
    QGuiApplication::setApplicationName("communityAppClient");
    QQuickStyle::setStyle("Basic");
    QGuiApplication app(argc, argv);

    // 日志分类：开启 community.client / community.ffmpeg 输出
    QLoggingCategory::setFilterRules(
        QStringLiteral("community.client=true\ncommunity.ffmpeg=true"));

    // FFmpeg 日志重定向（便于排查解码问题）
    FFmpegLog::installCallback();

    // 业务单例（contextProperty）
    ApiClient* apiClient = &ApiClient::instance();
    AuthManager* authManager = &AuthManager::instance();
    authManager->restoreSession();
    // 若已恢复会话，将 token 同步到 ApiClient
    if (authManager->isLoggedIn() && !authManager->token().isEmpty()) {
        apiClient->setToken(authManager->token());
    }

    // 列表模型
    PostListModel postModel;
    VideoListModel videoModel;
    CommentListModel commentModel;
    MessageListModel messageModel;
    FavoriteListModel favoriteModel;

    // 视频播放器核心（contextProperty，供 qml/videoplayer/ 组件直接引用 playerCore）
    MediaPlayerCore playerCore;
    PlaylistModel playlistModel(&playerCore);

    // 视频渲染类型注册到 videoPlayer URI（匹配 QML 中的 import videoPlayer 1.0）
    qmlRegisterType<VideoRenderer>("videoPlayer", 1, 0, "VideoRenderer");

    // Theme 单例注册到 videoPlayer URI（qml/videoplayer/*.qml 中直接使用 Theme.xxx）
    Theme theme;
    qmlRegisterSingletonInstance("videoPlayer", 1, 0, "Theme", &theme);

    QQmlApplicationEngine engine;
    // 注册 thumbnail ImageProvider：使用 MediaPlayerCore 内部的 provider，
    // 保证 image://thumbnail/strip_xxx 等 URL 能解析到 MediaPlayerCore 设置的 QImage
    engine.addImageProvider("thumbnail", playerCore.imageProvider());

    // contextProperty 注册
    engine.rootContext()->setContextProperty("apiClient", apiClient);
    engine.rootContext()->setContextProperty("authManager", authManager);
    engine.rootContext()->setContextProperty("postModel", &postModel);
    engine.rootContext()->setContextProperty("videoModel", &videoModel);
    engine.rootContext()->setContextProperty("commentModel", &commentModel);
    engine.rootContext()->setContextProperty("messageModel", &messageModel);
    engine.rootContext()->setContextProperty("favoriteModel", &favoriteModel);
    engine.rootContext()->setContextProperty("playerCore", &playerCore);
    engine.rootContext()->setContextProperty("playlistModel", &playlistModel);

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("communityAppClient", "Main");
    return QGuiApplication::exec();
}

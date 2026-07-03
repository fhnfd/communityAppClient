#ifndef COMMUNITYAPPCLIENT_CORE_APICLIENT_H
#define COMMUNITYAPPCLIENT_CORE_APICLIENT_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonObject>
#include <QJsonArray>
#include <QUrlQuery>
#include <QHttpMultiPart>
#include <functional>

#include "../config.h"

/**
 * @file apiclient.h
 * @brief HTTP API 客户端单例
 *
 * 封装与社区应用后端通信的全部 HTTP 端点。作为 QObject 单例暴露给 QML，
 * 通过 Q_INVOKABLE 方法触发请求，通过 xxxFinished 信号回传结果。
 *
 * 特性：
 * - 自动附加 `Authorization: Bearer <token>` 请求头（token 非空时）
 * - 非 multipart 请求自动附加 `Content-Type: application/json`
 * - 网络错误或非 2xx 响应时 emit requestError，并仍调用 callback 传入 {code,msg}
 * - 上传图片/视频采用 multipart/form-data
 *
 * 移植自 SimpleCommunity/CommunityClient，适配 Qt Quick（QML 友好）。
 */
class ApiClient : public QObject
{
    Q_OBJECT

public:
    /**
     * @brief 获取单例实例
     * @return ApiClient 单例引用
     */
    static ApiClient& instance();

    /**
     * @brief 设置 Bearer Token（登录成功后由 AuthManager 调用）
     * @param token JWT/会话 token
     */
    Q_INVOKABLE void setToken(const QString& token);

    /**
     * @brief 获取当前 token
     * @return 当前 token
     */
    Q_INVOKABLE QString token() const;

    // ========== Auth ==========
    /// 登录，结果通过 loginFinished 信号返回
    Q_INVOKABLE void login(const QString& username, const QString& password);
    /// 注册，结果通过 registerFinished 信号返回
    Q_INVOKABLE void registerUser(const QString& username, const QString& password);

    // ========== User ==========
    /// 获取用户信息
    Q_INVOKABLE void getUserInfo(int userId);
    /// 更新用户资料
    Q_INVOKABLE void updateProfile(int userId, const QString& username,
                                   const QString& password, const QString& signature);

    // ========== Posts ==========
    /// 获取帖子列表（支持搜索关键字与分页）
    Q_INVOKABLE void getPosts(const QString& keyword = QString(), int page = 1,
                              int size = ClientConfig::PAGE_SIZE);
    /// 获取当前用户的帖子列表
    Q_INVOKABLE void getMyPosts(const QString& keyword = QString(), int page = 1,
                                int size = ClientConfig::PAGE_SIZE);
    /// 获取帖子详情
    Q_INVOKABLE void getPostDetail(int postId);
    /// 创建帖子（imagePaths 为逗号分隔的图片路径字符串）
    Q_INVOKABLE void createPost(const QString& title, const QString& content,
                                const QString& imagePaths);
    /// 删除帖子
    Q_INVOKABLE void deletePost(int postId);

    // ========== Videos ==========
    /// 获取视频列表
    Q_INVOKABLE void getVideos(const QString& keyword = QString(), int page = 1,
                               int size = ClientConfig::PAGE_SIZE);
    /// 获取当前用户的视频列表
    Q_INVOKABLE void getMyVideos(const QString& keyword = QString(), int page = 1,
                                 int size = ClientConfig::PAGE_SIZE);
    /// 获取视频详情
    Q_INVOKABLE void getVideoDetail(int videoId);
    /// 创建视频
    Q_INVOKABLE void createVideo(const QString& title, const QString& videoPath);
    /// 删除视频
    Q_INVOKABLE void deleteVideo(int videoId);

    // ========== Comments ==========
    /// 获取某目标的评论列表（targetType: post/video）
    Q_INVOKABLE void getComments(const QString& targetType, int targetId);
    /// 创建评论
    Q_INVOKABLE void createComment(const QString& targetType, int targetId,
                                   const QString& content);
    /// 删除评论
    Q_INVOKABLE void deleteComment(int commentId);

    // ========== Favorites ==========
    /// 获取收藏列表（type: post/video）
    Q_INVOKABLE void getFavorites(const QString& type, const QString& keyword = QString());
    /// 添加收藏
    Q_INVOKABLE void addFavorite(const QString& favoriteType, int targetId);
    /// 移除收藏
    Q_INVOKABLE void removeFavorite(const QString& favoriteType, int targetId);
    /// 检查是否已收藏
    Q_INVOKABLE void checkFavorite(const QString& favoriteType, int targetId);

    // ========== Messages ==========
    /// 获取消息列表
    Q_INVOKABLE void getMessages();
    /// 将全部消息标记为已读
    Q_INVOKABLE void markMessagesRead();

    // ========== Upload ==========
    /// 上传图片（imageData 为图片二进制数据，filename 为目标文件名）
    Q_INVOKABLE void uploadImage(const QByteArray& imageData, const QString& filename);
    /// 上传视频（filePath 为本地视频文件路径，流式上传以节省内存）
    Q_INVOKABLE void uploadVideo(const QString& filePath);
    /**
     * @brief 从本地文件路径上传图片（QML 友好入口）
     *
     * QML 无法直接构造 QByteArray 传给 uploadImage(QByteArray, QString)。
     * 此方法接收本地文件路径，内部用 QFile 读取 bytes 后调用 sendMultipart，
     * 上传完成后通过 uploadImageFinished 信号返回服务器响应（含 path 字段）。
     *
     * @param filePath 本地图片文件绝对路径（来自 FileDialog 的 fileUrl 转本地路径）
     */
    Q_INVOKABLE void uploadImageFromFile(const QString& filePath);

signals:
    // 端点完成信号
    void loginFinished(const QJsonObject& response);
    void registerFinished(const QJsonObject& response);
    void userInfoFinished(const QJsonObject& response);
    void updateProfileFinished(const QJsonObject& response);
    void getPostsFinished(const QJsonObject& response);
    void getMyPostsFinished(const QJsonObject& response);
    void postDetailFinished(const QJsonObject& response);
    void createPostFinished(const QJsonObject& response);
    void deletePostFinished(const QJsonObject& response);
    void getVideosFinished(const QJsonObject& response);
    void getMyVideosFinished(const QJsonObject& response);
    void videoDetailFinished(const QJsonObject& response);
    void createVideoFinished(const QJsonObject& response);
    void deleteVideoFinished(const QJsonObject& response);
    void getCommentsFinished(const QJsonObject& response);
    void createCommentFinished(const QJsonObject& response);
    void deleteCommentFinished(const QJsonObject& response);
    void getFavoritesFinished(const QJsonObject& response);
    void addFavoriteFinished(const QJsonObject& response);
    void removeFavoriteFinished(const QJsonObject& response);
    void checkFavoriteFinished(const QJsonObject& response);
    void getMessagesFinished(const QJsonObject& response);
    void markMessagesReadFinished(const QJsonObject& response);
    void uploadImageFinished(const QJsonObject& response);
    void uploadVideoFinished(const QJsonObject& response);

    /**
     * @brief 请求发生错误时发射
     * @param endpoint 触发错误的端点路径
     * @param errorString 错误描述
     */
    void requestError(const QString& endpoint, const QString& errorString);

    /**
     * @brief 鉴权失效（token 过期/无效）时发射，触发 AuthManager.logout() 并通知 QML 切换到登录页
     */
    void authExpired();

private:
    explicit ApiClient(QObject* parent = nullptr);
    ~ApiClient() override = default;
    ApiClient(const ApiClient&) = delete;
    ApiClient& operator=(const ApiClient&) = delete;

    /// 发送 GET 请求
    void sendGet(const QString& path, const QUrlQuery& query,
                 const std::function<void(QJsonObject)>& callback);
    /// 发送 POST 请求（JSON body）
    void sendPost(const QString& path, const QJsonObject& body,
                  const std::function<void(QJsonObject)>& callback);
    /// 发送 PUT 请求（JSON body）
    void sendPut(const QString& path, const QJsonObject& body,
                 const std::function<void(QJsonObject)>& callback);
    /// 发送 DELETE 请求
    void sendDelete(const QString& path,
                    const std::function<void(QJsonObject)>& callback);
    /// 发送 multipart/form-data 请求（用于上传文件）
    void sendMultipart(const QString& path, QHttpMultiPart* multiPart,
                       const std::function<void(QJsonObject)>& callback);

    /// 构建基础 QNetworkRequest（附加 Authorization / Content-Type 头）
    QNetworkRequest buildRequest(const QString& path, bool isJson = true) const;

    /// 401 鉴权失效处理：清 token + AuthManager.logout + emit authExpired
    void handleAuthFailure(const QString& path);

    QNetworkAccessManager* m_nam;  ///< 网络访问管理器
    QString m_token;               ///< 当前 Bearer Token
};

#endif // COMMUNITYAPPCLIENT_CORE_APICLIENT_H

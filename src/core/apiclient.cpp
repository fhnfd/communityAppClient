#include "apiclient.h"

#include "authmanager.h"

#include <QJsonDocument>
#include <QNetworkRequest>
#include <QUrl>
#include <QUrlQuery>
#include <QHttpPart>
#include <QFile>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QPointer>
#include <QtLogging>

ApiClient::ApiClient(QObject* parent)
    : QObject(parent)
    , m_nam(new QNetworkAccessManager(this))
{
}

ApiClient& ApiClient::instance()
{
    static ApiClient inst;
    return inst;
}

void ApiClient::setToken(const QString& token)
{
    m_token = token;
}

QString ApiClient::token() const
{
    return m_token;
}

QNetworkRequest ApiClient::buildRequest(const QString& path, bool isJson) const
{
    QNetworkRequest req(QUrl(ClientConfig::apiBase() + path));
    if (isJson) {
        req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    }
    if (!m_token.isEmpty()) {
        req.setRawHeader("Authorization", QStringLiteral("Bearer %1").arg(m_token).toUtf8());
    }
    return req;
}

void ApiClient::handleAuthFailure(const QString& path)
{
    // 未登录请求（如 login/register 流程中 token 尚未设置）不触发自动登出
    if (m_token.isEmpty()) return;
    // login/register 端点返回 401 表示凭据错误，不应触发登出
    if (path.endsWith(QLatin1String("/login")) || path.endsWith(QLatin1String("/register"))) return;
    qWarning() << "Auth expired (401) on" << path << "- logging out";
    m_token.clear();
    AuthManager::instance().logout();
    emit authExpired();
}

// ========== 私有 helper ==========

void ApiClient::sendGet(const QString& path, const QUrlQuery& query,
                        const std::function<void(QJsonObject)>& callback)
{
    QUrl url(ClientConfig::apiBase() + path);
    if (!query.isEmpty()) {
        url.setQuery(query);
    }

    QNetworkRequest req(url);
    req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    if (!m_token.isEmpty()) {
        req.setRawHeader("Authorization", QStringLiteral("Bearer %1").arg(m_token).toUtf8());
    }

    QNetworkReply* reply = m_nam->get(req);
    QPointer<QNetworkReply> replyPtr(reply);
    connect(reply, &QNetworkReply::finished, this, [this, replyPtr, path, callback]() {
        const int httpStatus = replyPtr->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (replyPtr->error() == QNetworkReply::NoError) {
            const QByteArray data = replyPtr->readAll();
            QJsonObject obj = data.isEmpty() ? QJsonObject()
                                            : QJsonDocument::fromJson(data).object();
            // 业务层返回 HTTP 200 但 body code==401（罕见但需兼容）
            if (obj.value("code").toInt() == 401) {
                handleAuthFailure(path);
            }
            callback(obj);
        } else {
            // HTTP 401 -> token 过期/无效，触发自动登出
            if (httpStatus == 401) {
                handleAuthFailure(path);
            }
            const QString errStr = replyPtr->errorString();
            emit requestError(path, errStr);
            QJsonObject err;
            err["code"] = httpStatus > 0 ? httpStatus : static_cast<int>(replyPtr->error());
            err["msg"] = errStr;
            callback(err);
        }
        replyPtr->deleteLater();
    });
}

void ApiClient::sendPost(const QString& path, const QJsonObject& body,
                         const std::function<void(QJsonObject)>& callback)
{
    QNetworkRequest req = buildRequest(path, true);
    QNetworkReply* reply = m_nam->post(req, QJsonDocument(body).toJson());
    QPointer<QNetworkReply> replyPtr(reply);
    connect(reply, &QNetworkReply::finished, this, [this, replyPtr, path, callback]() {
        const int httpStatus = replyPtr->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (replyPtr->error() == QNetworkReply::NoError) {
            const QByteArray data = replyPtr->readAll();
            QJsonObject obj = data.isEmpty() ? QJsonObject()
                                            : QJsonDocument::fromJson(data).object();
            // 业务层返回 HTTP 200 但 body code==401（罕见但需兼容）
            if (obj.value("code").toInt() == 401) {
                handleAuthFailure(path);
            }
            callback(obj);
        } else {
            // HTTP 401 -> token 过期/无效，触发自动登出
            if (httpStatus == 401) {
                handleAuthFailure(path);
            }
            const QString errStr = replyPtr->errorString();
            emit requestError(path, errStr);
            QJsonObject err;
            err["code"] = httpStatus > 0 ? httpStatus : static_cast<int>(replyPtr->error());
            err["msg"] = errStr;
            callback(err);
        }
        replyPtr->deleteLater();
    });
}

void ApiClient::sendPut(const QString& path, const QJsonObject& body,
                        const std::function<void(QJsonObject)>& callback)
{
    QNetworkRequest req = buildRequest(path, true);
    QNetworkReply* reply = m_nam->put(req, QJsonDocument(body).toJson());
    QPointer<QNetworkReply> replyPtr(reply);
    connect(reply, &QNetworkReply::finished, this, [this, replyPtr, path, callback]() {
        const int httpStatus = replyPtr->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (replyPtr->error() == QNetworkReply::NoError) {
            const QByteArray data = replyPtr->readAll();
            QJsonObject obj = data.isEmpty() ? QJsonObject()
                                            : QJsonDocument::fromJson(data).object();
            // 业务层返回 HTTP 200 但 body code==401（罕见但需兼容）
            if (obj.value("code").toInt() == 401) {
                handleAuthFailure(path);
            }
            callback(obj);
        } else {
            // HTTP 401 -> token 过期/无效，触发自动登出
            if (httpStatus == 401) {
                handleAuthFailure(path);
            }
            const QString errStr = replyPtr->errorString();
            emit requestError(path, errStr);
            QJsonObject err;
            err["code"] = httpStatus > 0 ? httpStatus : static_cast<int>(replyPtr->error());
            err["msg"] = errStr;
            callback(err);
        }
        replyPtr->deleteLater();
    });
}

void ApiClient::sendDelete(const QString& path,
                           const std::function<void(QJsonObject)>& callback)
{
    QNetworkRequest req = buildRequest(path, true);
    QNetworkReply* reply = m_nam->deleteResource(req);
    QPointer<QNetworkReply> replyPtr(reply);
    connect(reply, &QNetworkReply::finished, this, [this, replyPtr, path, callback]() {
        const int httpStatus = replyPtr->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (replyPtr->error() == QNetworkReply::NoError) {
            const QByteArray data = replyPtr->readAll();
            QJsonObject obj = data.isEmpty() ? QJsonObject()
                                            : QJsonDocument::fromJson(data).object();
            // 业务层返回 HTTP 200 但 body code==401（罕见但需兼容）
            if (obj.value("code").toInt() == 401) {
                handleAuthFailure(path);
            }
            callback(obj);
        } else {
            // HTTP 401 -> token 过期/无效，触发自动登出
            if (httpStatus == 401) {
                handleAuthFailure(path);
            }
            const QString errStr = replyPtr->errorString();
            emit requestError(path, errStr);
            QJsonObject err;
            err["code"] = httpStatus > 0 ? httpStatus : static_cast<int>(replyPtr->error());
            err["msg"] = errStr;
            callback(err);
        }
        replyPtr->deleteLater();
    });
}

void ApiClient::sendMultipart(const QString& path, QHttpMultiPart* multiPart,
                              const std::function<void(QJsonObject)>& callback)
{
    QNetworkRequest req = buildRequest(path, false);
    QNetworkReply* reply = m_nam->post(req, multiPart);
    multiPart->setParent(reply);
    QPointer<QNetworkReply> replyPtr(reply);
    connect(reply, &QNetworkReply::finished, this, [this, replyPtr, path, callback]() {
        const int httpStatus = replyPtr->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (replyPtr->error() == QNetworkReply::NoError) {
            const QByteArray data = replyPtr->readAll();
            QJsonObject obj = data.isEmpty() ? QJsonObject()
                                            : QJsonDocument::fromJson(data).object();
            // 业务层返回 HTTP 200 但 body code==401（罕见但需兼容）
            if (obj.value("code").toInt() == 401) {
                handleAuthFailure(path);
            }
            callback(obj);
        } else {
            // HTTP 401 -> token 过期/无效，触发自动登出
            if (httpStatus == 401) {
                handleAuthFailure(path);
            }
            const QString errStr = replyPtr->errorString();
            emit requestError(path, errStr);
            QJsonObject err;
            err["code"] = httpStatus > 0 ? httpStatus : static_cast<int>(replyPtr->error());
            err["msg"] = errStr;
            callback(err);
        }
        replyPtr->deleteLater();
    });
}

// ========== Auth ==========

void ApiClient::login(const QString& username, const QString& password)
{
    QJsonObject body;
    body["username"] = username;
    body["password"] = password;
    sendPost("/login", body, [this](QJsonObject resp) { emit loginFinished(resp); });
}

void ApiClient::registerUser(const QString& username, const QString& password)
{
    QJsonObject body;
    body["username"] = username;
    body["password"] = password;
    sendPost("/register", body, [this](QJsonObject resp) { emit registerFinished(resp); });
}

// ========== User ==========

void ApiClient::getUserInfo(int userId)
{
    sendGet("/users/" + QString::number(userId), QUrlQuery(),
            [this](QJsonObject resp) { emit userInfoFinished(resp); });
}

void ApiClient::updateProfile(int userId, const QString& username,
                              const QString& password, const QString& signature)
{
    Q_UNUSED(userId)
    QJsonObject body;
    if (!username.isEmpty())  body["username"]  = username;
    if (!password.isEmpty())  body["password"]  = password;
    if (!signature.isEmpty()) body["signature"] = signature;
    sendPut("/user/profile", body,
            [this](QJsonObject resp) { emit updateProfileFinished(resp); });
}

// ========== Posts ==========

void ApiClient::getPosts(const QString& keyword, int page, int size)
{
    QUrlQuery query;
    if (!keyword.isEmpty()) query.addQueryItem("keyword", keyword);
    query.addQueryItem("page", QString::number(page));
    query.addQueryItem("size", QString::number(size));
    sendGet("/posts", query, [this](QJsonObject resp) { emit getPostsFinished(resp); });
}

void ApiClient::getMyPosts(const QString& keyword, int page, int size)
{
    QUrlQuery query;
    if (!keyword.isEmpty()) query.addQueryItem("keyword", keyword);
    query.addQueryItem("page", QString::number(page));
    query.addQueryItem("size", QString::number(size));
    sendGet("/my/posts", query,
            [this](QJsonObject resp) { emit getMyPostsFinished(resp); });
}

void ApiClient::getPostDetail(int postId)
{
    sendGet("/posts/" + QString::number(postId), QUrlQuery(),
            [this](QJsonObject resp) { emit postDetailFinished(resp); });
}

void ApiClient::createPost(const QString& title, const QString& content,
                           const QString& imagePaths)
{
    QJsonObject body;
    body["title"] = title;
    body["content"] = content;
    body["image_paths"] = imagePaths;
    sendPost("/posts", body, [this](QJsonObject resp) { emit createPostFinished(resp); });
}

void ApiClient::deletePost(int postId)
{
    sendDelete("/posts/" + QString::number(postId),
               [this](QJsonObject resp) { emit deletePostFinished(resp); });
}

// ========== Videos ==========

void ApiClient::getVideos(const QString& keyword, int page, int size)
{
    QUrlQuery query;
    if (!keyword.isEmpty()) query.addQueryItem("keyword", keyword);
    query.addQueryItem("page", QString::number(page));
    query.addQueryItem("size", QString::number(size));
    sendGet("/videos", query, [this](QJsonObject resp) { emit getVideosFinished(resp); });
}

void ApiClient::getMyVideos(const QString& keyword, int page, int size)
{
    QUrlQuery query;
    if (!keyword.isEmpty()) query.addQueryItem("keyword", keyword);
    query.addQueryItem("page", QString::number(page));
    query.addQueryItem("size", QString::number(size));
    sendGet("/my/videos", query,
            [this](QJsonObject resp) { emit getMyVideosFinished(resp); });
}

void ApiClient::getVideoDetail(int videoId)
{
    sendGet("/videos/" + QString::number(videoId), QUrlQuery(),
            [this](QJsonObject resp) { emit videoDetailFinished(resp); });
}

void ApiClient::createVideo(const QString& title, const QString& videoPath)
{
    QJsonObject body;
    body["title"] = title;
    body["video_path"] = videoPath;
    sendPost("/videos", body, [this](QJsonObject resp) { emit createVideoFinished(resp); });
}

void ApiClient::deleteVideo(int videoId)
{
    sendDelete("/videos/" + QString::number(videoId),
               [this](QJsonObject resp) { emit deleteVideoFinished(resp); });
}

// ========== Comments ==========

void ApiClient::getComments(const QString& targetType, int targetId)
{
    sendGet("/comments/" + targetType + "/" + QString::number(targetId), QUrlQuery(),
            [this](QJsonObject resp) { emit getCommentsFinished(resp); });
}

void ApiClient::createComment(const QString& targetType, int targetId, const QString& content)
{
    QJsonObject body;
    body["target_type"] = targetType;
    body["target_id"]   = targetId;
    body["content"]     = content;
    sendPost("/comments", body,
             [this](QJsonObject resp) { emit createCommentFinished(resp); });
}

void ApiClient::deleteComment(int commentId)
{
    sendDelete("/comments/" + QString::number(commentId),
               [this](QJsonObject resp) { emit deleteCommentFinished(resp); });
}

// ========== Favorites ==========

void ApiClient::getFavorites(const QString& type, const QString& keyword)
{
    QUrlQuery query;
    if (!keyword.isEmpty()) query.addQueryItem("keyword", keyword);
    sendGet("/favorites/" + type, query,
            [this](QJsonObject resp) { emit getFavoritesFinished(resp); });
}

void ApiClient::addFavorite(const QString& favoriteType, int targetId)
{
    QJsonObject body;
    body["favorite_type"] = favoriteType;
    body["target_id"]    = targetId;
    sendPost("/favorites", body,
             [this](QJsonObject resp) { emit addFavoriteFinished(resp); });
}

void ApiClient::removeFavorite(const QString& favoriteType, int targetId)
{
    sendDelete("/favorites/" + favoriteType + "/" + QString::number(targetId),
               [this](QJsonObject resp) { emit removeFavoriteFinished(resp); });
}

void ApiClient::checkFavorite(const QString& favoriteType, int targetId)
{
    sendGet("/favorites/" + favoriteType + "/" + QString::number(targetId) + "/check",
            QUrlQuery(),
            [this](QJsonObject resp) { emit checkFavoriteFinished(resp); });
}

// ========== Messages ==========

void ApiClient::getMessages()
{
    sendGet("/messages", QUrlQuery(),
            [this](QJsonObject resp) { emit getMessagesFinished(resp); });
}

void ApiClient::markMessagesRead()
{
    sendPut("/messages/read-all", QJsonObject(),
            [this](QJsonObject resp) { emit markMessagesReadFinished(resp); });
}

// ========== Upload ==========

void ApiClient::uploadImage(const QByteArray& imageData, const QString& filename)
{
    QHttpMultiPart* multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);

    QHttpPart filePart;
    filePart.setHeader(QNetworkRequest::ContentDispositionHeader,
                       QVariant(QStringLiteral("form-data; name=\"file\"; filename=\"%1\"").arg(filename)));
    filePart.setHeader(QNetworkRequest::ContentTypeHeader, QVariant("image/png"));
    filePart.setBody(imageData);

    multiPart->append(filePart);
    sendMultipart("/upload/image", multiPart,
                  [this](QJsonObject resp) { emit uploadImageFinished(resp); });
}

void ApiClient::uploadVideo(const QString& filePath)
{
    QHttpMultiPart* multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);

    QFile* file = new QFile(filePath);
    if (!file->open(QIODevice::ReadOnly)) {
        QJsonObject err;
        err["code"] = -1;
        err["msg"]  = QStringLiteral("Cannot open file: %1").arg(filePath);
        emit requestError("/upload/video", err["msg"].toString());
        emit uploadVideoFinished(err);
        delete file;
        delete multiPart;
        return;
    }

    QHttpPart filePart;
    QFileInfo fi(filePath);
    QMimeDatabase mimeDb;
    QString mimeType = mimeDb.mimeTypeForFile(filePath).name();
    filePart.setHeader(QNetworkRequest::ContentDispositionHeader,
                       QVariant(QStringLiteral("form-data; name=\"file\"; filename=\"%1\"").arg(fi.fileName())));
    filePart.setHeader(QNetworkRequest::ContentTypeHeader, QVariant(mimeType));
    filePart.setBodyDevice(file);
    file->setParent(multiPart);

    multiPart->append(filePart);
    sendMultipart("/upload/video", multiPart,
                  [this](QJsonObject resp) { emit uploadVideoFinished(resp); });
}

void ApiClient::uploadImageFromFile(const QString& filePath)
{
    QHttpMultiPart* multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);

    // 去掉 file:/// 前缀（FileDialog 给的是 URL，需转本地路径）
    QString localPath = filePath;
    if (localPath.startsWith("file:/", Qt::CaseInsensitive)) {
        localPath = QUrl(localPath).toLocalFile();
    }

    QFile file(localPath);
    if (!file.open(QIODevice::ReadOnly)) {
        QJsonObject err;
        err["code"] = -1;
        err["msg"]  = QStringLiteral("Cannot open image file: %1").arg(localPath);
        emit requestError("/upload/image", err["msg"].toString());
        emit uploadImageFinished(err);
        delete multiPart;
        return;
    }

    QByteArray imageData = file.readAll();
    file.close();

    QFileInfo fi(localPath);
    QString suffix = fi.suffix().toLower();
    QString contentType = "image/png";
    if (suffix == "jpg" || suffix == "jpeg") contentType = "image/jpeg";
    else if (suffix == "gif") contentType = "image/gif";
    else if (suffix == "bmp") contentType = "image/bmp";

    QHttpPart filePart;
    filePart.setHeader(QNetworkRequest::ContentDispositionHeader,
                       QVariant(QStringLiteral("form-data; name=\"file\"; filename=\"%1\"").arg(fi.fileName())));
    filePart.setHeader(QNetworkRequest::ContentTypeHeader, QVariant(contentType));
    filePart.setBody(imageData);

    multiPart->append(filePart);
    sendMultipart("/upload/image", multiPart,
                  [this](QJsonObject resp) { emit uploadImageFinished(resp); });
}

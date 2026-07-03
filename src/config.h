#ifndef COMMUNITY_CLIENT_CONFIG_H
#define COMMUNITY_CLIENT_CONFIG_H

#include <QString>

namespace ClientConfig {

// 服务器主机与端口
constexpr int SERVER_PORT = 8080;
inline QString serverHost() {
    QByteArray env = qgetenv("COMMUNITY_APP_SERVER_HOST");
    return env.isEmpty() ? QStringLiteral("localhost") : QString::fromLocal8Bit(env);
}

// 服务器基础 URL（含端口）
inline QString serverBaseUrl() {
    return QStringLiteral("http://") + serverHost() + QStringLiteral(":") + QString::number(SERVER_PORT);
}

// API 基础路径
inline QString apiBase() {
    return serverBaseUrl() + QStringLiteral("/api");
}

// 上传文件访问基础 URL（用于拼接图片/视频的完整访问 URL）
inline QString uploadsBaseUrl() {
    return serverBaseUrl() + QStringLiteral("/uploads");
}

// HTTP 请求超时（毫秒）
constexpr int REQUEST_TIMEOUT_MS = 10000;

// 分页大小
constexpr int PAGE_SIZE = 20;

// Token 签名密钥（与服务端一致，用于本地校验，实际校验在服务端）
constexpr const char* TOKEN_SECRET = "CommunityAppSecretKey2026";

// Token 有效期（天）
constexpr int TOKEN_EXPIRE_DAYS = 7;

// QSettings 组织名与应用名（用于持久化登录态等）
constexpr const char* ORG_NAME = "CommunityApp";
constexpr const char* APP_NAME = "communityAppClient";

} // namespace ClientConfig

#endif // COMMUNITY_CLIENT_CONFIG_H

#ifndef COMMUNITYAPPCLIENT_CORE_AUTHMANAGER_H
#define COMMUNITYAPPCLIENT_CORE_AUTHMANAGER_H

#include <QObject>
#include <QString>

#include "../config.h"

/**
 * @file authmanager.h
 * @brief 登录态管理器（单例）
 *
 * 负责管理客户端的登录态：当前用户 ID、用户名、角色、token。
 * 状态通过 QSettings 持久化（org=ClientConfig::ORG_NAME, app=ClientConfig::APP_NAME），
 * 应用启动时调用 restoreSession() 恢复；登录成功后由 QML 调用 setLoginInfo() 写入；
 * 退出登录时调用 logout() 清除。
 *
 * 所有属性以 Q_PROPERTY 暴露给 QML，便于双向绑定与状态展示。
 */
class AuthManager : public QObject
{
    Q_OBJECT

    /// 是否已登录
    Q_PROPERTY(bool isLoggedIn READ isLoggedIn NOTIFY loginStateChanged)
    /// 当前用户 ID（未登录为 -1）
    Q_PROPERTY(int currentUserId READ currentUserId NOTIFY currentUserIdChanged)
    /// 当前用户名
    Q_PROPERTY(QString currentUsername READ currentUsername NOTIFY currentUsernameChanged)
    /// 当前用户角色（"user" 或 "admin"）
    Q_PROPERTY(QString currentUserRole READ currentUserRole NOTIFY currentUserRoleChanged)
    /// 当前 token
    Q_PROPERTY(QString token READ token NOTIFY tokenChanged)

public:
    /**
     * @brief 获取单例实例
     * @return AuthManager 单例引用
     */
    static AuthManager& instance();

    // getters
    bool isLoggedIn() const;
    int currentUserId() const;
    QString currentUsername() const;
    QString currentUserRole() const;
    QString token() const;

    /**
     * @brief 登录成功后写入登录信息（持久化到 QSettings）
     * @param userId 用户 ID
     * @param username 用户名
     * @param role 角色（"user"/"admin"）
     * @param token 会话 token
     */
    Q_INVOKABLE void setLoginInfo(int userId, const QString& username,
                                  const QString& role, const QString& token);

    /**
     * @brief 退出登录，清除全部状态与持久化数据
     */
    Q_INVOKABLE void logout();

    /**
     * @brief 从 QSettings 恢复上次会话
     * @return 是否成功恢复（即存在有效 token）
     */
    Q_INVOKABLE bool restoreSession();

signals:
    /// 登录/登出状态变化（或 userId 变化）的复合信号
    void loginStateChanged();
    void currentUserIdChanged();
    void currentUsernameChanged();
    void currentUserRoleChanged();
    void tokenChanged();

private:
    explicit AuthManager(QObject* parent = nullptr);
    ~AuthManager() override = default;
    AuthManager(const AuthManager&) = delete;
    AuthManager& operator=(const AuthManager&) = delete;

    bool m_isLoggedIn;
    int m_currentUserId;
    QString m_currentUsername;
    QString m_currentUserRole;
    QString m_token;
};

#endif // COMMUNITYAPPCLIENT_CORE_AUTHMANAGER_H

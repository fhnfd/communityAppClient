#include "authmanager.h"

#include <QSettings>
#include <QCoreApplication>

// QSettings 中使用的键名
namespace {
constexpr const char* KEY_USER_ID   = "auth/userId";
constexpr const char* KEY_USERNAME   = "auth/username";
constexpr const char* KEY_ROLE      = "auth/role";
constexpr const char* KEY_TOKEN     = "auth/token";
constexpr const char* KEY_LOGGED_IN = "auth/loggedIn";
}

AuthManager::AuthManager(QObject* parent)
    : QObject(parent)
    , m_isLoggedIn(false)
    , m_currentUserId(-1)
{
    // 确保 QCoreApplication 的组织/应用名已设置（用于 QSettings 默认构造）
    if (QCoreApplication::organizationName().isEmpty()) {
        QCoreApplication::setOrganizationName(QString::fromUtf8(ClientConfig::ORG_NAME));
    }
    if (QCoreApplication::applicationName().isEmpty()) {
        QCoreApplication::setApplicationName(QString::fromUtf8(ClientConfig::APP_NAME));
    }
}

AuthManager& AuthManager::instance()
{
    static AuthManager inst;
    return inst;
}

// ========== getters ==========

bool AuthManager::isLoggedIn() const
{
    return m_isLoggedIn;
}

int AuthManager::currentUserId() const
{
    return m_currentUserId;
}

QString AuthManager::currentUsername() const
{
    return m_currentUsername;
}

QString AuthManager::currentUserRole() const
{
    return m_currentUserRole;
}

QString AuthManager::token() const
{
    return m_token;
}

// ========== public 槽/Q_INVOKABLE ==========

void AuthManager::setLoginInfo(int userId, const QString& username,
                               const QString& role, const QString& token)
{
    // 记录旧值以判断是否需要 emit 信号
    const bool oldLoggedIn = m_isLoggedIn;
    const int oldUserId     = m_currentUserId;
    const QString oldUsername = m_currentUsername;
    const QString oldRole     = m_currentUserRole;
    const QString oldToken    = m_token;

    m_isLoggedIn     = true;
    m_currentUserId  = userId;
    m_currentUsername = username;
    m_currentUserRole = role;
    m_token          = token;

    // 持久化
    QSettings settings;
    settings.setValue(KEY_USER_ID,   userId);
    settings.setValue(KEY_USERNAME, username);
    settings.setValue(KEY_ROLE,     role);
    settings.setValue(KEY_TOKEN,     token);
    settings.setValue(KEY_LOGGED_IN, true);
    settings.sync();

    // 发射变化信号（仅在值变化时）
    if (oldLoggedIn != m_isLoggedIn || oldUserId != m_currentUserId) {
        emit loginStateChanged();
    }
    if (oldUserId != m_currentUserId) {
        emit currentUserIdChanged();
    }
    if (oldUsername != m_currentUsername) {
        emit currentUsernameChanged();
    }
    if (oldRole != m_currentUserRole) {
        emit currentUserRoleChanged();
    }
    if (oldToken != m_token) {
        emit tokenChanged();
    }
}

void AuthManager::logout()
{
    const bool oldLoggedIn = m_isLoggedIn;
    const int oldUserId     = m_currentUserId;
    const QString oldUsername = m_currentUsername;
    const QString oldRole     = m_currentUserRole;
    const QString oldToken    = m_token;

    m_isLoggedIn     = false;
    m_currentUserId  = -1;
    m_currentUsername.clear();
    m_currentUserRole.clear();
    m_token.clear();

    // 清除持久化数据
    QSettings settings;
    settings.remove(KEY_USER_ID);
    settings.remove(KEY_USERNAME);
    settings.remove(KEY_ROLE);
    settings.remove(KEY_TOKEN);
    settings.remove(KEY_LOGGED_IN);
    settings.sync();

    if (oldLoggedIn != m_isLoggedIn || oldUserId != m_currentUserId) {
        emit loginStateChanged();
    }
    if (oldUserId != m_currentUserId) {
        emit currentUserIdChanged();
    }
    if (oldUsername != m_currentUsername) {
        emit currentUsernameChanged();
    }
    if (oldRole != m_currentUserRole) {
        emit currentUserRoleChanged();
    }
    if (oldToken != m_token) {
        emit tokenChanged();
    }
}

bool AuthManager::restoreSession()
{
    QSettings settings;
    const bool wasLoggedIn = settings.value(KEY_LOGGED_IN, false).toBool();
    const QString token = settings.value(KEY_TOKEN).toString();

    // 仅在显式标记登录且 token 非空时才恢复
    if (!wasLoggedIn || token.isEmpty()) {
        return false;
    }

    m_isLoggedIn     = true;
    m_currentUserId  = settings.value(KEY_USER_ID, -1).toInt();
    m_currentUsername = settings.value(KEY_USERNAME).toString();
    m_currentUserRole = settings.value(KEY_ROLE).toString();
    m_token          = token;

    // 启动恢复时整体发射一次状态变化信号（便于 QML 刷新）
    emit loginStateChanged();
    emit currentUserIdChanged();
    emit currentUsernameChanged();
    emit currentUserRoleChanged();
    emit tokenChanged();

    return true;
}

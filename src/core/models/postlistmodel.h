#ifndef COMMUNITYAPPCLIENT_CORE_MODELS_POSTLISTMODEL_H
#define COMMUNITYAPPCLIENT_CORE_MODELS_POSTLISTMODEL_H

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVector>
#include <QString>

/**
 * @file postlistmodel.h
 * @brief 帖子列表数据模型
 *
 * QAbstractListModel 实现，仅负责数据存储与展示。网络请求由 QML 协调调用 ApiClient，
 * 收到 xxxFinished 信号后调用 setPosts / appendPosts 填充。
 *
 * Roles:
 * - id：帖子 ID
 * - title：标题
 * - content：内容
 * - imagePaths：图片路径（逗号分隔字符串）
 * - username：作者用户名
 * - userId：作者用户 ID
 * - createdAt：创建时间
 * - status：状态
 */
class PostListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int rowCount READ rowCount NOTIFY rowCountChanged)

public:
    /// 角色枚举
    enum Roles {
        IdRole = Qt::UserRole + 1,
        TitleRole,
        ContentRole,
        ImagePathsRole,
        UsernameRole,
        UserIdRole,
        CreatedAtRole,
        StatusRole
    };
    Q_ENUM(Roles)

    explicit PostListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    /// 用数组整体替换列表数据
    Q_INVOKABLE void setPosts(const QJsonArray& array);
    /// 追加数据（用于分页加载更多）
    Q_INVOKABLE void appendPosts(const QJsonArray& array);
    /// 清空
    Q_INVOKABLE void clear();

Q_SIGNALS:
    /// 行数变化信号（供 Q_PROPERTY rowCount 的 NOTIFY 使用）
    void rowCountChanged();

private:
    struct PostItem {
        int id = 0;
        QString title;
        QString content;
        QString imagePaths;
        QString username;
        int userId = 0;
        QString createdAt;
        QString status;
    };

    QVector<PostItem> m_items;
};

#endif // COMMUNITYAPPCLIENT_CORE_MODELS_POSTLISTMODEL_H

#ifndef COMMUNITYAPPCLIENT_CORE_MODELS_COMMENTLISTMODEL_H
#define COMMUNITYAPPCLIENT_CORE_MODELS_COMMENTLISTMODEL_H

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVector>
#include <QString>

/**
 * @file commentlistmodel.h
 * @brief 评论列表数据模型
 *
 * Roles:
 * - id：评论 ID
 * - content：评论内容
 * - username：评论者用户名
 * - userId：评论者用户 ID
 * - targetType：目标类型（post/video）
 * - targetId：目标 ID
 * - createdAt：创建时间
 */
class CommentListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int rowCount READ rowCount NOTIFY rowCountChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        ContentRole,
        UsernameRole,
        UserIdRole,
        TargetTypeRole,
        TargetIdRole,
        CreatedAtRole
    };
    Q_ENUM(Roles)

    explicit CommentListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void setComments(const QJsonArray& array);
    Q_INVOKABLE void appendComments(const QJsonArray& array);
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void rowCountChanged();

private:
    struct CommentItem {
        int id = 0;
        QString content;
        QString username;
        int userId = 0;
        QString targetType;
        int targetId = 0;
        QString createdAt;
    };

    QVector<CommentItem> m_items;
};

#endif // COMMUNITYAPPCLIENT_CORE_MODELS_COMMENTLISTMODEL_H

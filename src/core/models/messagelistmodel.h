#ifndef COMMUNITYAPPCLIENT_CORE_MODELS_MESSAGELISTMODEL_H
#define COMMUNITYAPPCLIENT_CORE_MODELS_MESSAGELISTMODEL_H

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVector>
#include <QString>

/**
 * @file messagelistmodel.h
 * @brief 消息列表数据模型
 *
 * Roles:
 * - id：消息 ID
 * - content：消息内容
 * - isRead：是否已读
 * - createdAt：创建时间
 */
class MessageListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int rowCount READ rowCount NOTIFY rowCountChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        ContentRole,
        IsReadRole,
        CreatedAtRole
    };
    Q_ENUM(Roles)

    explicit MessageListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void setMessages(const QJsonArray& array);
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void rowCountChanged();

private:
    struct MessageItem {
        int id = 0;
        QString content;
        bool isRead = false;
        QString createdAt;
    };

    QVector<MessageItem> m_items;
};

#endif // COMMUNITYAPPCLIENT_CORE_MODELS_MESSAGELISTMODEL_H

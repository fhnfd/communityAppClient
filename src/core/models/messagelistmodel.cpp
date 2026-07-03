#include "messagelistmodel.h"

MessageListModel::MessageListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int MessageListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) return 0;
    return m_items.size();
}

QVariant MessageListModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size()) {
        return {};
    }
    const MessageItem& item = m_items.at(index.row());
    switch (role) {
    case IdRole:        return item.id;
    case ContentRole:   return item.content;
    case IsReadRole:    return item.isRead;
    case CreatedAtRole: return item.createdAt;
    }
    return {};
}

QHash<int, QByteArray> MessageListModel::roleNames() const
{
    return {
        { IdRole,        "id" },
        { ContentRole,   "content" },
        { IsReadRole,    "isRead" },
        { CreatedAtRole, "createdAt" },
    };
}

void MessageListModel::setMessages(const QJsonArray& array)
{
    beginResetModel();
    m_items.clear();
    m_items.reserve(array.size());
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        MessageItem it;
        it.id         = o.value("id").toInt();
        it.content    = o.value("content").toString();
        // 服务器 is_read 返回 JSON 数字（0/1），QJsonValue::toBool() 对数字类型恒返回 false，
        // 故需显式按 int 解析
        const QJsonValue isReadVal = o.value("is_read");
        it.isRead     = isReadVal.isBool() ? isReadVal.toBool() : (isReadVal.toInt() != 0);
        it.createdAt  = o.value("created_at").toString();
        m_items.append(std::move(it));
    }
    endResetModel();
    emit rowCountChanged();
}

void MessageListModel::clear()
{
    if (m_items.isEmpty()) return;
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit rowCountChanged();
}

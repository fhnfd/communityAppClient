#include "commentlistmodel.h"

CommentListModel::CommentListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int CommentListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) return 0;
    return m_items.size();
}

QVariant CommentListModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size()) {
        return {};
    }
    const CommentItem& item = m_items.at(index.row());
    switch (role) {
    case IdRole:         return item.id;
    case ContentRole:    return item.content;
    case UsernameRole:   return item.username;
    case UserIdRole:     return item.userId;
    case TargetTypeRole: return item.targetType;
    case TargetIdRole:   return item.targetId;
    case CreatedAtRole:  return item.createdAt;
    }
    return {};
}

QHash<int, QByteArray> CommentListModel::roleNames() const
{
    return {
        { IdRole,         "id" },
        { ContentRole,    "content" },
        { UsernameRole,   "username" },
        { UserIdRole,     "userId" },
        { TargetTypeRole, "targetType" },
        { TargetIdRole,   "targetId" },
        { CreatedAtRole,  "createdAt" },
    };
}

void CommentListModel::setComments(const QJsonArray& array)
{
    beginResetModel();
    m_items.clear();
    m_items.reserve(array.size());
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        CommentItem it;
        it.id         = o.value("id").toInt();
        it.content    = o.value("content").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.targetType = o.value("target_type").toString();
        it.targetId   = o.value("target_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        m_items.append(std::move(it));
    }
    endResetModel();
    emit rowCountChanged();
}

void CommentListModel::appendComments(const QJsonArray& array)
{
    if (array.isEmpty()) return;
    const int start = m_items.size();
    beginInsertRows(QModelIndex(), start, start + array.size() - 1);
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        CommentItem it;
        it.id         = o.value("id").toInt();
        it.content    = o.value("content").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.targetType = o.value("target_type").toString();
        it.targetId   = o.value("target_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        m_items.append(std::move(it));
    }
    endInsertRows();
    emit rowCountChanged();
}

void CommentListModel::clear()
{
    if (m_items.isEmpty()) return;
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit rowCountChanged();
}

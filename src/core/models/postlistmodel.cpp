#include "postlistmodel.h"

PostListModel::PostListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int PostListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) return 0;
    return m_items.size();
}

QVariant PostListModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size()) {
        return {};
    }
    const PostItem& item = m_items.at(index.row());
    switch (role) {
    case IdRole:         return item.id;
    case TitleRole:      return item.title;
    case ContentRole:    return item.content;
    case ImagePathsRole: return item.imagePaths;
    case UsernameRole:   return item.username;
    case UserIdRole:     return item.userId;
    case CreatedAtRole:  return item.createdAt;
    case StatusRole:     return item.status;
    }
    return {};
}

QHash<int, QByteArray> PostListModel::roleNames() const
{
    return {
        { IdRole,         "id" },
        { TitleRole,      "title" },
        { ContentRole,    "content" },
        { ImagePathsRole, "imagePaths" },
        { UsernameRole,   "username" },
        { UserIdRole,     "userId" },
        { CreatedAtRole,  "createdAt" },
        { StatusRole,     "status" },
    };
}

void PostListModel::setPosts(const QJsonArray& array)
{
    beginResetModel();
    m_items.clear();
    m_items.reserve(array.size());
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        PostItem it;
        it.id         = o.value("id").toInt();
        it.title      = o.value("title").toString();
        it.content    = o.value("content").toString();
        it.imagePaths = o.value("image_paths").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        it.status     = o.value("status").toString();
        m_items.append(std::move(it));
    }
    endResetModel();
    emit rowCountChanged();
}

void PostListModel::appendPosts(const QJsonArray& array)
{
    if (array.isEmpty()) return;
    const int start = m_items.size();
    beginInsertRows(QModelIndex(), start, start + array.size() - 1);
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        PostItem it;
        it.id         = o.value("id").toInt();
        it.title      = o.value("title").toString();
        it.content    = o.value("content").toString();
        it.imagePaths = o.value("image_paths").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        it.status     = o.value("status").toString();
        m_items.append(std::move(it));
    }
    endInsertRows();
    emit rowCountChanged();
}

void PostListModel::clear()
{
    if (m_items.isEmpty()) return;
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit rowCountChanged();
}

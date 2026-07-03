#include "favoritelistmodel.h"

FavoriteListModel::FavoriteListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int FavoriteListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) return 0;
    return m_items.size();
}

QVariant FavoriteListModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size()) {
        return {};
    }
    const FavoriteItem& item = m_items.at(index.row());
    switch (role) {
    case IdRole:           return item.id;
    case TargetIdRole:     return item.targetId;
    case FavoriteTypeRole: return item.favoriteType;
    case TitleRole:        return item.title;
    case ContentRole:      return item.content;
    case VideoPathRole:    return item.videoPath;
    case CoverPathRole:    return item.coverPath;
    case CreatedAtRole:    return item.createdAt;
    }
    return {};
}

QHash<int, QByteArray> FavoriteListModel::roleNames() const
{
    return {
        { IdRole,           "id" },
        { TargetIdRole,     "targetId" },
        { FavoriteTypeRole, "favoriteType" },
        { TitleRole,        "title" },
        { ContentRole,      "content" },
        { VideoPathRole,    "videoPath" },
        { CoverPathRole,    "coverPath" },
        { CreatedAtRole,    "createdAt" },
    };
}

void FavoriteListModel::setFavorites(const QJsonArray& array)
{
    beginResetModel();
    m_items.clear();
    m_items.reserve(array.size());
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        FavoriteItem it;
        // 服务器 getFavorites 序列化为 favorite_id + post_id/video_id（非 id/target_id）
        it.id            = o.value("favorite_id").toInt();
        it.targetId      = o.value("post_id").toInt();
        if (it.targetId == 0) it.targetId = o.value("video_id").toInt();
        it.favoriteType  = o.value("favorite_type").toString();
        it.title         = o.value("title").toString();
        it.content       = o.value("content").toString();
        it.videoPath     = o.value("video_path").toString();
        it.coverPath     = o.value("cover_path").toString();
        it.createdAt     = o.value("created_at").toString();
        m_items.append(std::move(it));
    }
    endResetModel();
    emit rowCountChanged();
}

void FavoriteListModel::clear()
{
    if (m_items.isEmpty()) return;
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit rowCountChanged();
}

#include "videolistmodel.h"

VideoListModel::VideoListModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

int VideoListModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) return 0;
    return m_items.size();
}

QVariant VideoListModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_items.size()) {
        return {};
    }
    const VideoItem& item = m_items.at(index.row());
    switch (role) {
    case IdRole:        return item.id;
    case TitleRole:     return item.title;
    case VideoPathRole: return item.videoPath;
    case CoverPathRole: return item.coverPath;
    case UsernameRole:  return item.username;
    case UserIdRole:    return item.userId;
    case CreatedAtRole: return item.createdAt;
    case StatusRole:    return item.status;
    }
    return {};
}

QHash<int, QByteArray> VideoListModel::roleNames() const
{
    return {
        { IdRole,        "id" },
        { TitleRole,     "title" },
        { VideoPathRole, "videoPath" },
        { CoverPathRole, "coverPath" },
        { UsernameRole,  "username" },
        { UserIdRole,    "userId" },
        { CreatedAtRole, "createdAt" },
        { StatusRole,    "status" },
    };
}

void VideoListModel::setVideos(const QJsonArray& array)
{
    beginResetModel();
    m_items.clear();
    m_items.reserve(array.size());
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        VideoItem it;
        it.id         = o.value("id").toInt();
        it.title      = o.value("title").toString();
        it.videoPath  = o.value("video_path").toString();
        it.coverPath  = o.value("cover_path").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        it.status     = o.value("status").toString();
        m_items.append(std::move(it));
    }
    endResetModel();
    emit rowCountChanged();
}

void VideoListModel::appendVideos(const QJsonArray& array)
{
    if (array.isEmpty()) return;
    const int start = m_items.size();
    beginInsertRows(QModelIndex(), start, start + array.size() - 1);
    for (const QJsonValue& v : array) {
        const QJsonObject o = v.toObject();
        VideoItem it;
        it.id         = o.value("id").toInt();
        it.title      = o.value("title").toString();
        it.videoPath  = o.value("video_path").toString();
        it.coverPath  = o.value("cover_path").toString();
        it.username   = o.value("username").toString();
        it.userId     = o.value("user_id").toInt();
        it.createdAt  = o.value("created_at").toString();
        it.status     = o.value("status").toString();
        m_items.append(std::move(it));
    }
    endInsertRows();
    emit rowCountChanged();
}

void VideoListModel::clear()
{
    if (m_items.isEmpty()) return;
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit rowCountChanged();
}

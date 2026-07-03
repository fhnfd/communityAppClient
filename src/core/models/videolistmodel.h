#ifndef COMMUNITYAPPCLIENT_CORE_MODELS_VIDEOLISTMODEL_H
#define COMMUNITYAPPCLIENT_CORE_MODELS_VIDEOLISTMODEL_H

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVector>
#include <QString>

/**
 * @file videolistmodel.h
 * @brief 视频列表数据模型
 *
 * QAbstractListModel 实现，仅负责数据存储与展示。
 *
 * Roles:
 * - id：视频 ID
 * - title：标题
 * - videoPath：视频文件路径
 * - coverPath：封面图路径
 * - username：作者用户名
 * - userId：作者用户 ID
 * - createdAt：创建时间
 * - status：状态
 */
class VideoListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int rowCount READ rowCount NOTIFY rowCountChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        TitleRole,
        VideoPathRole,
        CoverPathRole,
        UsernameRole,
        UserIdRole,
        CreatedAtRole,
        StatusRole
    };
    Q_ENUM(Roles)

    explicit VideoListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void setVideos(const QJsonArray& array);
    Q_INVOKABLE void appendVideos(const QJsonArray& array);
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void rowCountChanged();

private:
    struct VideoItem {
        int id = 0;
        QString title;
        QString videoPath;
        QString coverPath;
        QString username;
        int userId = 0;
        QString createdAt;
        QString status;
    };

    QVector<VideoItem> m_items;
};

#endif // COMMUNITYAPPCLIENT_CORE_MODELS_VIDEOLISTMODEL_H

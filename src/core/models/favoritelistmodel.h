#ifndef COMMUNITYAPPCLIENT_CORE_MODELS_FAVORITELISTMODEL_H
#define COMMUNITYAPPCLIENT_CORE_MODELS_FAVORITELISTMODEL_H

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVector>
#include <QString>

/**
 * @file favoritelistmodel.h
 * @brief 收藏列表数据模型（通用，帖子/视频共用）
 *
 * Roles:
 * - id：收藏记录 ID
 * - targetId：被收藏目标 ID
 * - favoriteType：收藏类型（post/video）
 * - title：标题
 * - content：内容（帖子场景使用）
 * - videoPath：视频路径（视频场景使用）
 * - coverPath：封面图路径
 * - createdAt：创建时间
 */
class FavoriteListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int rowCount READ rowCount NOTIFY rowCountChanged)

public:
    enum Roles {
        IdRole = Qt::UserRole + 1,
        TargetIdRole,
        FavoriteTypeRole,
        TitleRole,
        ContentRole,
        VideoPathRole,
        CoverPathRole,
        CreatedAtRole
    };
    Q_ENUM(Roles)

    explicit FavoriteListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void setFavorites(const QJsonArray& array);
    Q_INVOKABLE void clear();

Q_SIGNALS:
    void rowCountChanged();

private:
    struct FavoriteItem {
        int id = 0;
        int targetId = 0;
        QString favoriteType;
        QString title;
        QString content;
        QString videoPath;
        QString coverPath;
        QString createdAt;
    };

    QVector<FavoriteItem> m_items;
};

#endif // COMMUNITYAPPCLIENT_CORE_MODELS_FAVORITELISTMODEL_H

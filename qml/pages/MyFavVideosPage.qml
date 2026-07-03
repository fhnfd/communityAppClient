import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import "../views"

/**
 * @brief 我的收藏视频页
 */
Item {
    id: root
    objectName: "myFavVideosPage"

    property string keyword: ""
    property bool loading: false
    property bool needsReload: true
    readonly property string uploadsBaseUrl: "http://localhost:8080/uploads"

    function activate() {
        if (favoriteModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }

    function reload() {
        root.loading = true
        apiClient.getFavorites("video", root.keyword)
    }

    function handleResponse(response) {
        root.loading = false
        root.needsReload = false
        if (response.code !== undefined && response.code >= 400) {
            root.showError(response.msg || "加载失败")
            return
        }
        // 服务器统一返回 {code, msg, data:{list}} 信封格式
        var payload = response.data || response
        var favorites = payload.list || response.favorites || response.list || []
        favoriteModel.setFavorites(favorites)
    }

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    Component.onCompleted: activate()

    Connections {
        target: apiClient
        function onGetFavoritesFinished(response) {
            root.handleResponse(response)
        }
        function onRemoveFavoriteFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.reload()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            Text {
                text: "我的收藏视频"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeSubtitle
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            AppButton {
                text: "刷新"
                variant: "secondary"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/upload.svg"
                onClicked: root.reload()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            LoadingIndicator {
                anchors.centerIn: parent
                visible: root.loading && favoriteModel.rowCount === 0
            }

            EmptyState {
                anchors.fill: parent
                title: "还没有收藏视频"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/star.svg"
                visible: !root.loading && favoriteModel.rowCount === 0
            }

            ScrollView {
                anchors.fill: parent
                visible: favoriteModel.rowCount > 0
                clip: true

                GridView {
                    id: videoGrid
                    width: parent.width
                    height: parent.height
                    // GridView 无 spacing 属性，通过 cellWidth/cellHeight 大于
                    // delegate 尺寸来制造间距（Theme.spacingMd = 12）
                    cellWidth: 280 + Theme.spacingMd
                    cellHeight: 230 + Theme.spacingMd
                    model: favoriteModel
                    clip: true

                    delegate: VideoCard {
                        width: 280
                        height: 230
                        videoId: model.targetId
                        title: model.title
                        videoPath: model.videoPath
                        coverPath: model.coverPath
                        username: ""
                        userId: 0
                        createdAt: model.createdAt
                        uploadsBaseUrl: root.uploadsBaseUrl

                        onVideoClicked: function(videoId) {
                            detailPopup.openDetail(videoId, {
                                videoPath: model.videoPath,
                                coverPath: model.coverPath,
                                title: model.title,
                                username: "",
                                userId: 0,
                                createdAt: model.createdAt
                            })
                        }
                    }
                }
            }
        }
    }

    VideoDetailView {
        id: detailPopup
        uploadsBaseUrl: root.uploadsBaseUrl
        z: 200
    }
}

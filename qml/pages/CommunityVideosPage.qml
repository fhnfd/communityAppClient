import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import "../views"

/**
 * @brief 社区视频浏览页
 *
 * onActive 调 apiClient.getVideos → getVideosFinished → videoModel.setVideos。
 * 搜索 + VideoCard 网格，点击 VideoCard 弹出 VideoDetailView。
 */
Item {
    id: root
    objectName: "communityVideosPage"

    property int currentPage: 1
    property int totalPages: 1
    property string keyword: ""
    property bool loading: false
    property bool needsReload: true
    readonly property string uploadsBaseUrl: "http://localhost:8080/uploads"

    function activate() {
        if (videoModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }

    function reload() {
        root.loading = true
        apiClient.getVideos(root.keyword, root.currentPage)
    }

    function handleResponse(response) {
        root.loading = false
        root.needsReload = false
        if (response.code !== undefined && response.code >= 400) {
            root.showError(response.msg || "加载失败")
            return
        }
        // 服务器统一返回 {code, msg, data:{list, page, size}} 信封格式
        var payload = response.data || response
        var videos = payload.list || response.videos || response.list || []
        videoModel.setVideos(videos)
        var total = payload.total || response.total || videos.length
        var size = payload.size || response.size || 20
        root.totalPages = Math.max(1, Math.ceil(total / size))
    }

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    Component.onCompleted: activate()

    Connections {
        target: apiClient
        function onGetVideosFinished(response) { root.handleResponse(response) }
        function onDeleteVideoFinished(response) {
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

            SearchBar {
                id: searchBar
                Layout.fillWidth: true
                placeholderText: "搜索视频标题..."
                onSearchRequested: function(keyword) {
                    root.keyword = keyword
                    root.currentPage = 1
                    root.reload()
                }
                onCleared: {
                    root.keyword = ""
                    root.currentPage = 1
                    root.reload()
                }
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
                visible: root.loading && videoModel.rowCount === 0
            }

            EmptyState {
                anchors.fill: parent
                title: "暂无视频"
                subtitle: "上传第一个视频吧"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/video.svg"
                visible: !root.loading && videoModel.rowCount === 0
            }

            ScrollView {
                anchors.fill: parent
                visible: videoModel.rowCount > 0
                clip: true

                GridView {
                    id: videoGrid
                    width: parent.width
                    height: parent.height
                    // GridView 无 spacing 属性，通过 cellWidth/cellHeight 大于
                    // delegate 尺寸来制造间距（Theme.spacingMd = 12）
                    cellWidth: 280 + Theme.spacingMd
                    cellHeight: 230 + Theme.spacingMd
                    model: videoModel
                    clip: true

                    delegate: VideoCard {
                        width: 280
                        height: 230
                        videoId: model.id
                        title: model.title
                        videoPath: model.videoPath
                        coverPath: model.coverPath
                        username: model.username
                        userId: model.userId
                        createdAt: model.createdAt
                        uploadsBaseUrl: root.uploadsBaseUrl

                        onVideoClicked: function(videoId) {
                            detailPopup.openDetail(videoId, {
                                videoPath: model.videoPath,
                                coverPath: model.coverPath,
                                title: model.title,
                                username: model.username,
                                userId: model.userId,
                                createdAt: model.createdAt
                            })
                        }
                        onAuthorClicked: function(userId) {
                            userInfoPopup.openUser(userId)
                        }
                    }
                }
            }
        }

        Pagination {
            Layout.alignment: Qt.AlignHCenter
            currentPage: root.currentPage
            totalPages: root.totalPages
            onPageRequested: function(page) {
                root.currentPage = page
                root.reload()
            }
        }
    }

    VideoDetailView {
        id: detailPopup
        uploadsBaseUrl: root.uploadsBaseUrl
        z: 200
    }

    UserInfoView {
        id: userInfoPopup
        z: 250
    }
}

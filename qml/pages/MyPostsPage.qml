import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import "../views"

/**
 * @brief 我的帖子页
 *
 * 调 apiClient.getMyPosts + PostCard + 搜索 + 删除。
 */
Item {
    id: root
    objectName: "myPostsPage"

    property int currentPage: 1
    property int totalPages: 1
    property string keyword: ""
    property bool loading: false
    property bool needsReload: true
    readonly property string uploadsBaseUrl: "http://localhost:8080/uploads"

    function activate() {
        if (postModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }

    function reload() {
        root.loading = true
        apiClient.getMyPosts(root.keyword, root.currentPage)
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
        var posts = payload.list || response.posts || response.list || []
        postModel.setPosts(posts)
        var total = payload.total || response.total || posts.length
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
        function onGetMyPostsFinished(response) { root.handleResponse(response) }
        function onDeletePostFinished(response) {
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
                Layout.fillWidth: true
                placeholderText: "搜索我的帖子..."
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
                visible: root.loading && postModel.rowCount === 0
            }

            EmptyState {
                anchors.fill: parent
                title: "你还没有发过帖子"
                subtitle: "去发布你的第一条帖子吧"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/edit.svg"
                visible: !root.loading && postModel.rowCount === 0
            }

            ScrollView {
                anchors.fill: parent
                visible: postModel.rowCount > 0
                clip: true

                ListView {
                    id: postList
                    width: parent.width
                    spacing: Theme.spacingMd
                    model: postModel

                    delegate: PostCard {
                        width: postList.width
                        postId: model.id
                        title: model.title
                        content: model.content
                        imagePaths: model.imagePaths
                        username: model.username
                        userId: model.userId
                        createdAt: model.createdAt
                        uploadsBaseUrl: root.uploadsBaseUrl

                        onPostClicked: function(postId) {
                            detailPopup.openDetail(postId)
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

    PostDetailView {
        id: detailPopup
        uploadsBaseUrl: root.uploadsBaseUrl
        z: 200
    }

    UserInfoView {
        id: userInfoPopup
        z: 250
    }
}

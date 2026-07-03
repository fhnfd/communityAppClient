import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import "../views"

/**
 * @brief 社区帖子浏览页
 *
 * onActive 调 apiClient.getPosts → getPostsFinished → postModel.setPosts。
 * 搜索栏 + 分页 + PostCard 网格，点击 PostCard 弹出 PostDetailView。
 */
Item {
    id: root
    objectName: "communityPostsPage"

    /// 当前页
    property int currentPage: 1
    /// 总页数
    property int totalPages: 1
    /// 搜索关键字
    property string keyword: ""
    /// 是否加载中
    property bool loading: false
    /// 服务器上传基础 URL
    readonly property string uploadsBaseUrl: "http://localhost:8080/uploads"

    /// 页面激活时加载数据（由 AppWindow 切换时调用）
    function activate() {
        if (postModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }
    property bool needsReload: true

    function reload() {
        root.loading = true
        apiClient.getPosts(root.keyword, root.currentPage)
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
        var posts = payload.list || response.posts || response.list || []
        postModel.setPosts(posts)
        var total = payload.total || response.total || posts.length
        var size = payload.size || response.size || 20
        root.totalPages = Math.max(1, Math.ceil(total / size))
    }

    function showError(msg) {
        // 委托给根窗口的 showError
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    Component.onCompleted: activate()

    Connections {
        target: apiClient
        function onGetPostsFinished(response) { root.handleResponse(response) }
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

        // 工具栏：搜索 + 刷新
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            SearchBar {
                id: searchBar
                Layout.fillWidth: true
                placeholderText: "搜索帖子标题或内容..."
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

        // 内容区
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // 加载中
            LoadingIndicator {
                anchors.centerIn: parent
                visible: root.loading && postModel.rowCount === 0
            }

            // 空状态
            EmptyState {
                anchors.fill: parent
                title: "暂无帖子"
                subtitle: "成为第一个发帖的人吧"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/edit.svg"
                visible: !root.loading && postModel.rowCount === 0
            }

            // 帖子列表（单列 ListView）
            ScrollView {
                anchors.fill: parent
                visible: postModel.rowCount > 0
                clip: true

                ListView {
                    id: postList
                    width: parent.width
                    spacing: Theme.spacingMd
                    model: postModel
                    interactive: true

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

        // 分页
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

    // 帖子详情弹层（Popup 仅支持 anchors.centerIn，不支持 anchors.fill）
    PostDetailView {
        id: detailPopup
        uploadsBaseUrl: root.uploadsBaseUrl
        z: 200
    }

    // 用户信息弹层
    UserInfoView {
        id: userInfoPopup
        z: 250
    }
}

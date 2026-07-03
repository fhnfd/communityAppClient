import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"

/**
 * @brief 帖子详情弹层
 *
 * 显示帖子标题、内容、图片（多图）、评论列表、发评论输入框、收藏 / 删除按钮。
 * 通过 openDetail(postId) 打开，内部调 apiClient.getPostDetail 拉详情，
 * getComments 拉评论，checkFavorite 检查收藏状态。
 */
Popup {
    id: root
    anchors.centerIn: parent
    width: parent.width * 0.7
    height: parent.height * 0.85
    modal: true
    focus: true
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    /// 服务器上传基础 URL
    property string uploadsBaseUrl: ""
    /// 服务器主机（scheme://host:port），用于拼接 image_paths 中已含 /uploads 前缀的完整路径
    readonly property string serverHost: {
        // uploadsBaseUrl 形如 "http://localhost:8080/uploads"
        // image_paths 项形如 "/uploads/images/xxx.png"（已含 /uploads）
        // 故只需取 scheme://host:port 部分拼接
        var base = root.uploadsBaseUrl
        var idx = base.indexOf("/uploads")
        return idx >= 0 ? base.substring(0, idx) : base
    }
    /// 当前帖子 ID
    property int currentPostId: 0
    /// 帖子详情数据
    property var detail: null
    /// 是否已收藏
    property bool favorited: false
    /// 是否作者本人或 admin（可删除）
    property bool canDelete: false
    /// 图片路径（兼容服务器 image_paths 与旧 imagePaths）
    readonly property string imagePathsValue: {
        if (!root.detail) return ""
        if (root.detail.image_paths !== undefined) return root.detail.image_paths
        if (root.detail.imagePaths !== undefined) return root.detail.imagePaths
        return ""
    }

    /// 打开详情
    function openDetail(postId) {
        root.currentPostId = postId
        root.detail = null
        root.favorited = false
        root.open()
        apiClient.getPostDetail(postId)
        apiClient.getComments("post", postId)
        apiClient.checkFavorite("post", postId)
    }

    function refreshComments() {
        apiClient.getComments("post", root.currentPostId)
    }

    onClosed: {
        // 关闭弹层时清空评论，避免下次打开闪烁
        commentModel.clear()
        playerCore.stop()
    }

    background: Rectangle {
        color: Theme.surface
        radius: Theme.radiusPanel
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: 0

        // 顶部标题栏
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: Theme.background

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.spacingXl
                anchors.rightMargin: Theme.spacingMd
                spacing: Theme.spacingMd

                Text {
                    text: "帖子详情"
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeSubtitle
                    font.bold: true
                    font.family: Theme.fontFamily
                }

                Item { Layout.fillWidth: true }

                // 收藏按钮
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: favMa.containsMouse ? Theme.surfaceHover : "transparent"
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        anchors.centerIn: parent
                        source: root.favorited
                            ? "qrc:/qt/qml/communityAppClient/resources/icons/star_filled.svg"
                            : "qrc:/qt/qml/communityAppClient/resources/icons/star.svg"
                        width: 20; height: 20
                        fillMode: Image.PreserveAspectFit
                    }

                    MouseArea {
                        id: favMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.favorited) {
                                apiClient.removeFavorite("post", root.currentPostId)
                            } else {
                                apiClient.addFavorite("post", root.currentPostId)
                            }
                        }
                    }
                }

                // 删除按钮（作者本人或 admin）
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: delMa.containsMouse ? Theme.surfaceHover : "transparent"
                    visible: root.canDelete
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/qt/qml/communityAppClient/resources/icons/delete.svg"
                        width: 20; height: 20
                        fillMode: Image.PreserveAspectFit
                    }

                    MouseArea {
                        id: delMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            deleteConfirmDialog.open()
                        }
                    }
                }

                // 关闭按钮
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/qt/qml/communityAppClient/resources/icons/close.svg"
                        width: 18; height: 18
                        fillMode: Image.PreserveAspectFit
                    }

                    MouseArea {
                        id: closeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.close()
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.divider
            }
        }

        // 内容滚动区
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: parent.width
                spacing: Theme.spacingLg

                // 加载中
                LoadingIndicator {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Theme.spacingXxl
                    visible: root.detail === null
                }

                // 帖子内容
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: Theme.spacingXl
                    Layout.rightMargin: Theme.spacingXl
                    Layout.topMargin: Theme.spacingXl
                    spacing: Theme.spacingMd
                    visible: root.detail !== null

                    Text {
                        text: root.detail ? root.detail.title || "" : ""
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeHeader
                        font.bold: true
                        font.family: Theme.fontFamily
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        spacing: Theme.spacingSm

                        Avatar {
                            name: root.detail ? root.detail.username || "" : ""
                            size: 28
                        }
                        Text {
                            text: root.detail ? root.detail.username || "" : ""
                            color: Theme.primary
                            font.pixelSize: Theme.fontSizeCaption
                            font.bold: true
                            font.family: Theme.fontFamily
                        }
                        Text {
                            text: root.detail ? Theme.formatTime(root.detail.createdAt || root.detail.created_at || "") : ""
                            color: Theme.textDisabled
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                        }
                    }

                    Text {
                        text: root.detail ? root.detail.content || "" : ""
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeBody
                        font.family: Theme.fontFamily
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }

                    // 图片网格
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 3
                        rowSpacing: Theme.spacingSm
                        columnSpacing: Theme.spacingSm
                        visible: root.imagePathsValue !== ""

                        Repeater {
                            model: root.imagePathsValue !== ""
                                     ? root.imagePathsValue.split(",") : []

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 160
                                color: Theme.surfacePressed
                                radius: Theme.radiusSmall
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: modelData !== ""
                                            ? root.serverHost + modelData : ""
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData !== "") {
                                            imageZoomPopup.zoomSource = root.serverHost + modelData
                                            imageZoomPopup.open()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 分隔线
                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: Theme.spacingXl
                    Layout.rightMargin: Theme.spacingXl
                    height: 1
                    color: Theme.divider
                }

                // 评论区
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: Theme.spacingXl
                    Layout.rightMargin: Theme.spacingXl
                    spacing: Theme.spacingSm

                    Text {
                        text: "评论 (" + commentModel.rowCount + ")"
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeSubtitle
                        font.bold: true
                        font.family: Theme.fontFamily
                    }

                    // 评论列表
                    Repeater {
                        model: commentModel

                        CommentItem {
                            Layout.fillWidth: true
                            commentId: model.id
                            content: model.content
                            username: model.username
                            userId: model.userId
                            createdAt: model.createdAt
                            canDelete: model.userId === authManager.currentUserId
                                       || authManager.currentUserRole === "admin"

                            onDeleteRequested: function(commentId) {
                                apiClient.deleteComment(commentId)
                            }
                            onAuthorClicked: function(userId) {
                                userInfoPopup.openUser(userId)
                            }
                        }
                    }

                    EmptyState {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 120
                        title: "暂无评论"
                        subtitle: "快来抢沙发"
                        visible: commentModel.rowCount === 0
                    }
                }
            }
        }

        // 底部发评论输入区
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 72
            color: Theme.background

            Rectangle {
                anchors.top: parent.top
                width: parent.width
                height: 1
                color: Theme.divider
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingMd
                spacing: Theme.spacingSm

                TextField {
                    id: commentInput
                    Layout.fillWidth: true
                    placeholderText: "写下你的评论..."
                    color: Theme.textPrimary
                    placeholderTextColor: Theme.textDisabled
                    background: Rectangle {
                        color: Theme.surface
                        radius: Theme.radiusButton
                        border.width: 1
                        border.color: Theme.divider
                    }
                    font.pixelSize: Theme.fontSizeBody
                    font.family: Theme.fontFamily
                    leftPadding: Theme.spacingMd
                    onAccepted: root.sendComment()
                }

                AppButton {
                    text: "发送"
                    variant: "primary"
                    iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/send.svg"
                    onClicked: root.sendComment()
                }
            }
        }
    }

    function sendComment() {
        var txt = commentInput.text.trim()
        if (txt === "") return
        apiClient.createComment("post", root.currentPostId, txt)
        commentInput.text = ""
    }

    // 删除确认对话框
    Dialog {
        id: deleteConfirmDialog
        anchors.centerIn: parent
        width: 360
        title: "删除帖子"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        contentItem: Text {
            text: "确定删除此帖子？删除后不可恢复。"
            color: Theme.textPrimary
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            wrapMode: Text.WordWrap
        }

        background: Rectangle {
            color: Theme.surface
            radius: Theme.radiusPanel
        }

        onAccepted: {
            apiClient.deletePost(root.currentPostId)
            root.close()
        }
    }

    // 用户信息弹层
    UserInfoView {
        id: userInfoPopup
        anchors.centerIn: parent
        width: parent.width * 0.5
        height: parent.height * 0.6
        z: 300
    }

    // 图片放大弹窗
    Popup {
        id: imageZoomPopup
        anchors.centerIn: parent
        width: parent.width * 0.95
        height: parent.height * 0.95
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#EE000000" }

        property string zoomSource: ""

        Image {
            anchors.fill: parent
            anchors.margins: Theme.spacingLg
            source: imageZoomPopup.zoomSource
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: imageZoomPopup.close()
        }
    }

    // ---- 信号连接 ----
    Connections {
        target: apiClient
        function onPostDetailFinished(response) {
            if (response.code !== undefined && response.code >= 400) {
                root.detail = { title: "加载失败", content: response.msg || "", username: "", createdAt: "", imagePaths: "" }
                return
            }
            // 服务器返回 {code, msg, data:{帖子对象}}，详情对象直接在 data
            root.detail = response.data || response
            // 判断是否作者本人或 admin
            var authorId = root.detail.userId || root.detail.user_id || 0
            root.canDelete = authorId === authManager.currentUserId
                             || authManager.currentUserRole === "admin"
        }
        function onGetCommentsFinished(response) {
            if (response.code === undefined || response.code < 400) {
                var cdata = response.data || response
                var arr = cdata.list || cdata.comments || response.comments || response.list || []
                commentModel.setComments(arr)
            }
        }
        function onCreateCommentFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.refreshComments()
            }
        }
        function onDeleteCommentFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.refreshComments()
            }
        }
        function onCheckFavoriteFinished(response) {
            if (response.code === undefined || response.code < 400) {
                // 服务器返回 data:{is_favorited: bool}
                var fdata = response.data || response
                root.favorited = fdata.is_favorited === true || fdata.isFavorited === true
                                 || response.favorited === true || response.isFavorite === true
            }
        }
        function onAddFavoriteFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.favorited = true
            }
        }
        function onRemoveFavoriteFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.favorited = false
            }
        }
    }
}

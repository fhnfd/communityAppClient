import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import videoPlayer 1.0 as VP
import "../components"

/**
 * @brief 视频详情与播放弹层
 *
 * 嵌入 VideoPlayerArea（来自 qml/videoplayer/）播放服务器视频。
 * 传入 URL：playerCore.playFile(uploadsBaseUrl + "/" + videoPath)
 * 评论 + 收藏 + 删除（复用 CommentItem）。
 * 关闭弹层时 playerCore.stop()。
 */
Popup {
    id: root
    // 使用窗口 Overlay 作为父级，避免依赖页面宽度（页面在 StackView 中可能
    // 未填满，导致 Popup 过窄、视频区被评论列挤压至仅 6px）
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: root.isFullscreen ? parent.width : parent.width * 0.8
    height: root.isFullscreen ? parent.height : parent.height * 0.9
    modal: true
    focus: true
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property string uploadsBaseUrl: ""
    /// 服务器主机（scheme://host:port），videoPath 已含 /uploads 前缀，只需拼 host
    readonly property string serverHost: {
        var base = root.uploadsBaseUrl
        var idx = base.indexOf("/uploads")
        return idx >= 0 ? base.substring(0, idx) : base
    }
    property int currentVideoId: 0
    property var video: null
    property bool favorited: false
    property bool canDelete: false

    /// 是否全屏（Popup 填满窗口、隐藏评论区，保留标题栏与控制条）。
    property bool isFullscreen: false

    /// 切换伪全屏。VideoPlayerArea 双击 / ControlBar 全屏按钮调用。
    function toggleFullscreen() {
        root.isFullscreen = !root.isFullscreen
    }

    /// 打开详情：videoId + 视频元数据（来自列表）
    function openDetail(videoId, videoMeta) {
        root.currentVideoId = videoId
        root.video = videoMeta || null
        root.favorited = false
        root.canDelete = (videoMeta && videoMeta.userId === authManager.currentUserId)
                         || authManager.currentUserRole === "admin"
        root.open()
        // 拉详情 + 评论 + 收藏状态
        apiClient.getVideoDetail(videoId)
        apiClient.getComments("video", videoId)
        apiClient.checkFavorite("video", videoId)
        // 开始播放
        if (videoMeta && videoMeta.videoPath && videoMeta.videoPath !== "") {
            playerCore.playFile(root.serverHost + videoMeta.videoPath)
        }
    }

    function refreshComments() {
        apiClient.getComments("video", root.currentVideoId)
    }

    onClosed: {
        // 关闭弹层时停止播放
        playerCore.stop()
        commentModel.clear()
    }

    background: Rectangle {
        color: Theme.surface
        radius: root.isFullscreen ? 0 : Theme.radiusPanel
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 顶部标题栏（始终可见，保留右上方的收藏/退出按钮）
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
                    text: root.video ? root.video.title || "视频详情" : "视频详情"
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeSubtitle
                    font.bold: true
                    font.family: Theme.fontFamily
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                // 收藏按钮
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: favMa.containsMouse ? Theme.surfaceHover : "transparent"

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
                                apiClient.removeFavorite("video", root.currentVideoId)
                            } else {
                                apiClient.addFavorite("video", root.currentVideoId)
                            }
                        }
                    }
                }

                // 删除按钮
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: delMa.containsMouse ? Theme.surfaceHover : "transparent"
                    visible: root.canDelete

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
                        onClicked: deleteConfirmDialog.open()
                    }
                }

                // 关闭按钮
                Rectangle {
                    width: 36; height: 36
                    radius: 6
                    color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"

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

        // 内容区：上视频 + 下评论。改用 anchors 固定评论区高度（height: 260），
        // 视频区 anchors 填满评论区以上空间。避免 ColumnLayout 的 Layout.minimumHeight
        // 默认取 implicitHeight 导致评论区最小高度膨胀、视频区被压缩至 2px 的问题。
        // height 是 Item 直接属性，不参与 Layout 的 minimum/preferred 高度计算。
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // ---- 评论区（底部，固定 260px，anchors 锚定不参与 Layout 高度分配）----
            // 全屏时隐藏（height:0 + visible:false），controlBar 锚定 commentsSection.top
            // 自动落到窗口底部，videoRect 填满标题栏与控制条之间。
            ColumnLayout {
                id: commentsSection
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: root.isFullscreen ? 0 : 260
                visible: !root.isFullscreen
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    color: Theme.background

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: Theme.spacingLg
                        anchors.verticalCenter: parent.verticalCenter
                        text: "评论 (" + commentModel.rowCount + ")"
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeBody
                        font.bold: true
                        font.family: Theme.fontFamily
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: Theme.divider
                    }
                }

                // 评论列表（ScrollView 最小高度设 0，由 clip+滚动处理溢出）
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    clip: true

                    ColumnLayout {
                        width: parent.width
                        spacing: Theme.spacingXs

                        Repeater {
                            model: commentModel

                            CommentItem {
                                Layout.fillWidth: true
                                Layout.leftMargin: Theme.spacingMd
                                Layout.rightMargin: Theme.spacingMd
                                Layout.topMargin: Theme.spacingXs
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
                            visible: commentModel.rowCount === 0
                        }
                    }
                }

                // 发评论输入
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 64
                    color: Theme.background

                    Rectangle {
                        anchors.top: parent.top
                        width: parent.width
                        height: 1
                        color: Theme.divider
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Theme.spacingSm
                        spacing: Theme.spacingXs

                        TextField {
                            id: commentInput
                            Layout.fillWidth: true
                            placeholderText: "写评论..."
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
                            leftPadding: Theme.spacingSm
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

            // ---- 播放控制条（视频下方独立行，全宽，不叠加在视频上）----
            // 用户偏好：控件区在视频显示区下方、评论区上方，作为独立行。
            VP.ControlBar {
                id: controlBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: commentsSection.top
            }

            // ---- 视频区（填满控制条以上的所有空间，全宽）----
            Rectangle {
                id: videoRect
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: controlBar.top
                color: "#000000"

                VP.VideoPlayerArea {
                    id: videoArea
                    anchors.fill: parent
                }
            }
        }
    }

    function sendComment() {
        var txt = commentInput.text.trim()
        if (txt === "") return
        apiClient.createComment("video", root.currentVideoId, txt)
        commentInput.text = ""
    }

    // 删除确认
    Dialog {
        id: deleteConfirmDialog
        anchors.centerIn: parent
        width: 360
        title: "删除视频"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel

        contentItem: Text {
            text: "确定删除此视频？删除后不可恢复。"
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
            apiClient.deleteVideo(root.currentVideoId)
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

    // ---- 信号连接 ----
    Connections {
        target: apiClient
        function onVideoDetailFinished(response) {
            if (response.code === undefined || response.code < 400) {
                // 服务器返回 {code, msg, data:{视频对象}}，详情对象直接在 data
                var d = response.data || response
                // 合并详情到 video
                var v = root.video || {}
                v.title = d.title || v.title
                v.videoPath = d.videoPath || d.video_path || v.videoPath
                v.coverPath = d.coverPath || d.cover_path || v.coverPath
                v.username = d.username || v.username
                v.userId = d.userId || d.user_id || v.userId
                v.createdAt = d.createdAt || d.created_at || v.createdAt
                root.video = v
                root.canDelete = v.userId === authManager.currentUserId
                                 || authManager.currentUserRole === "admin"
                // 如果之前没传 videoPath，详情回来后再开始播放
                if (playerCore.playState === 0 && v.videoPath !== "") {
                    playerCore.playFile(root.serverHost + v.videoPath)
                }
            }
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

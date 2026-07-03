import QtQuick
import "../"

/**
 * @brief 帖子卡片
 *
 * 显示标题、内容预览（最多 2 行）、作者、时间、首张图片缩略图。
 * 点击 emit clicked(postId)。
 */
Card {
    id: card

    /// 帖子 ID
    property int postId: 0
    property string title: ""
    property string content: ""
    property string imagePaths: ""
    property string username: ""
    property int userId: 0
    property string createdAt: ""
    /// 服务器上传基础 URL（用于拼接图片完整 URL）
    property string uploadsBaseUrl: ""
    /// 服务器主机（scheme://host:port），image_paths 项已含 /uploads 前缀，只需拼 host
    readonly property string serverHost: {
        var base = card.uploadsBaseUrl
        var idx = base.indexOf("/uploads")
        return idx >= 0 ? base.substring(0, idx) : base
    }

    /// 点击信号（重命名为 postClicked 以避免与父类 Card.clicked() 信号冲突）
    signal postClicked(int postId)
    /// 点击作者信号
    signal authorClicked(int userId)

    implicitHeight: 132
    implicitWidth: 540

    onClicked: card.postClicked(card.postId)

    Row {
        anchors.fill: parent
        anchors.margins: Theme.spacingLg
        spacing: Theme.spacingLg

        // 首张图片缩略图
        Rectangle {
            id: thumb
            width: card.imagePaths !== "" ? 96 : 0
            height: 96
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.surfacePressed
            radius: Theme.radiusSmall
            clip: true
            visible: card.imagePaths !== ""

            Image {
                anchors.fill: parent
                source: card.imagePaths !== ""
                        ? card.serverHost + card.imagePaths.split(",")[0] : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        // 文本区
        Column {
            width: parent.width - thumb.width - Theme.spacingLg * 3
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacingXs

            Text {
                text: card.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeSubtitle
                font.bold: true
                font.family: Theme.fontFamily
                width: parent.width
                elide: Text.ElideRight
            }

            Text {
                text: card.content
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSizeBody
                font.family: Theme.fontFamily
                width: parent.width
                maximumLineCount: 2
                wrapMode: Text.WordWrap
                elide: Text.ElideRight
            }

            Item { width: 1; height: Theme.spacingXs }

            Row {
                spacing: Theme.spacingSm

                Avatar {
                    name: card.username
                    size: 22
                }

                Text {
                    text: card.username
                    color: Theme.primary
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.authorClicked(card.userId)
                    }
                }

                Text {
                    text: Theme.formatTime(card.createdAt)
                    color: Theme.textDisabled
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}

import QtQuick
import "../"

/**
 * @brief 视频卡片
 *
 * 显示封面、标题、作者、时间。
 */
Card {
    id: card

    property int videoId: 0
    property string title: ""
    property string videoPath: ""
    property string coverPath: ""
    property string username: ""
    property int userId: 0
    property string createdAt: ""
    property string uploadsBaseUrl: ""
    /// 服务器主机（scheme://host:port），coverPath 已含 /uploads 前缀，只需拼 host
    readonly property string serverHost: {
        var base = card.uploadsBaseUrl
        var idx = base.indexOf("/uploads")
        return idx >= 0 ? base.substring(0, idx) : base
    }

    signal videoClicked(int videoId)
    signal authorClicked(int userId)

    implicitHeight: 220
    implicitWidth: 280

    onClicked: card.videoClicked(card.videoId)

    Column {
        anchors.fill: parent
        spacing: 0

        // 封面
        Rectangle {
            width: parent.width
            height: 150
            color: "#000000"
            clip: true

            Image {
                anchors.fill: parent
                source: card.coverPath !== ""
                        ? card.serverHost + card.coverPath : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                // 无封面时显示占位
                Rectangle {
                    anchors.fill: parent
                    color: Theme.surfacePressed
                    visible: card.coverPath === ""

                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/qt/qml/communityAppClient/resources/icons/video.svg"
                        width: 40; height: 40
                        fillMode: Image.PreserveAspectFit
                        opacity: 0.4
                    }
                }
            }

            // 播放图标遮罩
            Rectangle {
                anchors.centerIn: parent
                width: 48; height: 48
                radius: 24
                color: "#80000000"
                visible: card.hovered

                Image {
                    anchors.centerIn: parent
                    source: "qrc:/qt/qml/communityAppClient/resources/icons/play.svg"
                    width: 24; height: 24
                    fillMode: Image.PreserveAspectFit
                }
            }
        }

        // 标题 + 元信息
        Column {
            width: parent.width
            spacing: Theme.spacingXs
            topPadding: Theme.spacingSm
            leftPadding: Theme.spacingMd
            rightPadding: Theme.spacingMd
            bottomPadding: Theme.spacingSm

            Text {
                text: card.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeBody
                font.bold: true
                font.family: Theme.fontFamily
                width: parent.width
                elide: Text.ElideRight
            }

            Row {
                spacing: Theme.spacingSm
                width: parent.width

                Avatar {
                    name: card.username
                    size: 20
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

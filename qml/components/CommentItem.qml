import QtQuick
import "../"

/**
 * @brief 评论项
 *
 * 显示头像、用户名、时间、内容，作者本人或 admin 可见删除按钮。
 */
Item {
    id: root

    property int commentId: 0
    property string content: ""
    property string username: ""
    property int userId: 0
    property string createdAt: ""
    /// 是否可删除（作者本人或 admin）
    property bool canDelete: false

    signal deleteRequested(int commentId)
    signal authorClicked(int userId)

    implicitHeight: column.implicitHeight + Theme.spacingMd * 2
    implicitWidth: 480

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 0

        Column {
            id: column
            anchors.fill: parent
            anchors.margins: Theme.spacingMd
            spacing: Theme.spacingXs

            Row {
                spacing: Theme.spacingSm
                width: parent.width

                Avatar {
                    name: root.username
                    size: 28
                }

                Column {
                    spacing: 2
                    width: parent.width - 28 - Theme.spacingSm

                    Row {
                        spacing: Theme.spacingSm

                        Text {
                            text: root.username
                            color: Theme.primary
                            font.pixelSize: Theme.fontSizeCaption
                            font.bold: true
                            font.family: Theme.fontFamily

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.authorClicked(root.userId)
                            }
                        }

                        Text {
                            text: Theme.formatTime(root.createdAt)
                            color: Theme.textDisabled
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                        }

                        // 删除按钮
                        Image {
                            source: "qrc:/qt/qml/communityAppClient/resources/icons/delete.svg"
                            width: 14; height: 14
                            visible: root.canDelete
                            anchors.verticalCenter: parent.verticalCenter
                            fillMode: Image.PreserveAspectFit
                            opacity: deleteMa.containsMouse ? 1.0 : 0.6

                            MouseArea {
                                id: deleteMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.deleteRequested(root.commentId)
                            }
                        }
                    }

                    Text {
                        text: root.content
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeBody
                        font.family: Theme.fontFamily
                        width: parent.width
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}

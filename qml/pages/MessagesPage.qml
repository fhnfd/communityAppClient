import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"

/**
 * @brief 消息中心页
 *
 * 调 apiClient.getMessages + 列表 + 全部已读按钮。
 */
Item {
    id: root
    objectName: "messagesPage"

    property bool loading: false
    property bool needsReload: true
    property int unreadCount: 0

    function activate() {
        if (messageModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }

    function reload() {
        root.loading = true
        apiClient.getMessages()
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
        var messages = payload.list || response.messages || response.list || []
        messageModel.setMessages(messages)
        // 统计未读
        var cnt = 0
        for (var i = 0; i < messages.length; ++i) {
            if (!messages[i].isRead && !messages[i].is_read) cnt++
        }
        root.unreadCount = cnt
    }

    function markAllRead() {
        apiClient.markMessagesRead()
    }

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    Component.onCompleted: activate()

    Connections {
        target: apiClient
        function onGetMessagesFinished(response) { root.handleResponse(response) }
        function onMarkMessagesReadFinished(response) {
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
                text: "消息中心"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeHeader
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            // 未读数徽章
            Rectangle {
                visible: root.unreadCount > 0
                width: unreadText.implicitWidth + 16
                height: 22
                radius: 11
                color: Theme.error
                Layout.alignment: Qt.AlignVCenter

                Text {
                    id: unreadText
                    anchors.centerIn: parent
                    text: root.unreadCount + " 未读"
                    color: "#FFFFFF"
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                }
            }

            AppButton {
                text: "全部已读"
                variant: "secondary"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/message.svg"
                enabled: root.unreadCount > 0
                onClicked: root.markAllRead()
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
                visible: root.loading && messageModel.rowCount === 0
            }

            EmptyState {
                anchors.fill: parent
                title: "暂无消息"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/message.svg"
                visible: !root.loading && messageModel.rowCount === 0
            }

            ScrollView {
                anchors.fill: parent
                visible: messageModel.rowCount > 0
                clip: true

                ListView {
                    id: msgList
                    width: parent.width
                    spacing: Theme.spacingXs
                    model: messageModel

                    delegate: Rectangle {
                        width: msgList.width
                        height: 72
                        color: itemMa.containsMouse ? Theme.surfaceHover : Theme.surface
                        radius: Theme.radiusButton
                        border.width: 1
                        border.color: Theme.divider

                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.spacingLg
                            spacing: Theme.spacingMd

                            // 未读圆点
                            Rectangle {
                                width: 8; height: 8
                                radius: 4
                                color: Theme.primary
                                visible: !model.isRead
                                Layout.alignment: Qt.AlignTop
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingXs

                                Text {
                                    text: model.content
                                    color: model.isRead ? Theme.textSecondary : Theme.textPrimary
                                    font.pixelSize: Theme.fontSizeBody
                                    font.bold: !model.isRead
                                    font.family: Theme.fontFamily
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: Theme.formatTime(model.createdAt)
                                    color: Theme.textDisabled
                                    font.pixelSize: Theme.fontSizeCaption
                                    font.family: Theme.fontFamily
                                }
                            }

                            // 已读标记
                            Text {
                                text: model.isRead ? "已读" : "未读"
                                color: model.isRead ? Theme.textDisabled : Theme.primary
                                font.pixelSize: Theme.fontSizeCaption
                                font.family: Theme.fontFamily
                                Layout.alignment: Qt.AlignVCenter
                            }
                        }

                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }
            }
        }
    }
}

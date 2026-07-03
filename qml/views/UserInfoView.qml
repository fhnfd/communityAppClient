import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"

/**
 * @brief 用户信息弹层
 *
 * 点击作者名弹出，调 apiClient.getUserInfo(userId) 拉用户公开信息。
 */
Popup {
    id: root
    anchors.centerIn: parent
    width: 400
    height: 360
    modal: true
    focus: true
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    /// 当前查看的用户 ID
    property int currentUserId: -1
    /// 用户信息
    property var userInfo: null

    /// 打开用户信息
    function openUser(userId) {
        if (userId <= 0) return
        root.currentUserId = userId
        root.userInfo = null
        root.open()
        apiClient.getUserInfo(userId)
    }

    background: Rectangle {
        color: Theme.surface
        radius: Theme.radiusPanel
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 顶部
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: Theme.background
            radius: Theme.radiusPanel

            // 仅顶部圆角，底部直角
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height / 2
                color: parent.color
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.spacingLg
                anchors.rightMargin: Theme.spacingMd
                spacing: Theme.spacingMd

                Text {
                    text: "用户信息"
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeSubtitle
                    font.bold: true
                    font.family: Theme.fontFamily
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 32; height: 32
                    radius: 6
                    color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"

                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/qt/qml/communityAppClient/resources/icons/close.svg"
                        width: 16; height: 16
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

        // 内容
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: Theme.spacingXl
            spacing: Theme.spacingLg

            LoadingIndicator {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Theme.spacingXxl
                visible: root.userInfo === null
            }

            // 头像 + 用户名
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Theme.spacingMd
                visible: root.userInfo !== null

                Avatar {
                    name: root.userInfo ? root.userInfo.username || "" : ""
                    size: 72
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: root.userInfo ? root.userInfo.username || "" : ""
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeTitle
                    font.bold: true
                    font.family: Theme.fontFamily
                    Layout.alignment: Qt.AlignHCenter
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: roleText.implicitWidth + 16
                    height: 22
                    radius: 11
                    color: root.userInfo && root.userInfo.role === "admin"
                           ? Theme.warning : Theme.primary
                    visible: root.userInfo

                    Text {
                        id: roleText
                        anchors.centerIn: parent
                        text: root.userInfo && root.userInfo.role === "admin" ? "管理员" : "普通用户"
                        color: "#FFFFFF"
                        font.pixelSize: Theme.fontSizeCaption
                        font.family: Theme.fontFamily
                    }
                }
            }

            // 用户 ID
            RowLayout {
                Layout.fillWidth: true
                visible: root.userInfo !== null

                Text {
                    text: "用户 ID"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: root.userInfo ? (root.userInfo.userId || root.userInfo.user_id || "").toString() : ""
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                }
            }

            // 签名
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXs
                visible: root.userInfo !== null

                Text {
                    text: "个性签名"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    color: Theme.background
                    radius: Theme.radiusButton

                    Text {
                        anchors.fill: parent
                        anchors.margins: Theme.spacingSm
                        text: root.userInfo ? root.userInfo.signature || "这个人很懒，什么都没留下" : ""
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeBody
                        font.family: Theme.fontFamily
                        wrapMode: Text.WordWrap
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    Connections {
        target: apiClient
        function onUserInfoFinished(response) {
            if (response.code !== undefined && response.code >= 400) {
                root.userInfo = { username: "加载失败", userId: -1, role: "user", signature: response.msg || "" }
                return
            }
            // 服务器返回 {code, msg, data:{用户对象}}，用户对象直接在 data
            root.userInfo = response.data || response
        }
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"

/**
 * @brief 个人资料页
 *
 * 修改用户名/密码/签名，调 apiClient.updateProfile。
 */
Item {
    id: root
    objectName: "profilePage"

    property bool updating: false
    property var userInfo: null

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    function showSuccess(msg) {
        successText.text = msg
        successText.visible = true
        successTimer.restart()
    }

    Timer {
        id: successTimer
        interval: 2000
        onTriggered: successText.visible = false
    }

    Component.onCompleted: {
        // 预填当前用户名
        usernameField.text = authManager.currentUsername
        // 拉取最新用户信息（含签名）
        if (authManager.currentUserId > 0) {
            apiClient.getUserInfo(authManager.currentUserId)
        }
    }

    function save() {
        var username = usernameField.text.trim()
        var password = passwordField.text
        var signature = signatureArea.text.trim()

        if (username === "") {
            usernameField.errorText = "用户名不能为空"
            return
        }
        usernameField.errorText = ""

        if (password !== "" && password.length < 6) {
            passwordField.errorText = "密码至少 6 位"
            return
        }
        passwordField.errorText = ""

        root.updating = true
        apiClient.updateProfile(authManager.currentUserId, username, password, signature)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            Text {
                text: "个人资料"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeHeader
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            Text {
                id: successText
                visible: false
                text: ""
                color: Theme.success
                font.pixelSize: Theme.fontSizeBody
                font.family: Theme.fontFamily
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            radius: Theme.radiusCard

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingXxl
                spacing: Theme.spacingLg

                // 头像 + 用户名预览
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingLg

                    Avatar {
                        name: usernameField.text
                        size: 64
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: usernameField.text
                            color: Theme.textPrimary
                            font.pixelSize: Theme.fontSizeTitle
                            font.bold: true
                            font.family: Theme.fontFamily
                        }
                        Text {
                            text: authManager.currentUserRole === "admin" ? "管理员" : "普通用户"
                            color: Theme.textSecondary
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.divider
                }

                // 表单
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 480
                    spacing: Theme.spacingLg

                    AppTextField {
                        id: usernameField
                        Layout.fillWidth: true
                        label: "用户名"
                        placeholderText: "请输入新用户名"
                    }

                    AppTextField {
                        id: passwordField
                        Layout.fillWidth: true
                        label: "新密码（留空表示不修改）"
                        placeholderText: "至少 6 位"
                        echoMode: TextInput.Password
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingXs

                        AppTextArea {
                            id: signatureArea
                            Layout.fillWidth: true
                            label: "个性签名"
                            placeholderText: "请输入个性签名..."
                            minimumHeight: 80
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingMd

                        Item { Layout.fillWidth: true }

                        AppButton {
                            text: root.updating ? "保存中..." : "保存"
                            variant: "primary"
                            enabled: !root.updating
                            onClicked: root.save()
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    Connections {
        target: apiClient
        function onUserInfoFinished(response) {
            if (response.code === undefined || response.code < 400) {
                // 服务器返回 {code, msg, data:{用户对象}}，用户对象直接在 data
                var udata = response.data || response
                root.userInfo = udata
                if (udata.username) usernameField.text = udata.username
                if (udata.signature !== undefined) signatureArea.text = udata.signature || ""
            }
        }
        function onUpdateProfileFinished(response) {
            root.updating = false
            if (response.code === undefined || response.code < 400) {
                root.showSuccess("保存成功")
                // 更新本地登录态用户名
                if (usernameField.text.trim() !== authManager.currentUsername) {
                    authManager.setLoginInfo(authManager.currentUserId,
                                             usernameField.text.trim(),
                                             authManager.currentUserRole,
                                             authManager.token)
                }
                passwordField.text = ""
            } else {
                root.showError(response.msg || "保存失败")
            }
        }
    }
}

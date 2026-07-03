import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"

/**
 * @brief 登录/注册页
 *
 * 居中卡片布局，登录/注册切换。登录成功调用 authManager.setLoginInfo。
 */
Item {
    id: root
    objectName: "loginPage"

    /// 当前模式："login" 或 "register"
    property string mode: "login"
    /// 是否正在请求
    property bool busy: false

    Rectangle {
        anchors.fill: parent
        color: Theme.background

        // 顶部品牌区
        Column {
            id: brand
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 80
            spacing: Theme.spacingSm

            Image {
                source: "qrc:/qt/qml/communityAppClient/resources/icons/home.svg"
                width: 56; height: 56
                anchors.horizontalCenter: parent.horizontalCenter
                fillMode: Image.PreserveAspectFit
            }

            Text {
                text: "社区"
                color: Theme.textPrimary
                font.pixelSize: 28
                font.bold: true
                font.family: Theme.fontFamily
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        // 登录/注册卡片
        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            width: 380
            height: mode === "login" ? 380 : 460
            color: Theme.surface
            radius: Theme.radiusPanel

            Behavior on height { NumberAnimation { duration: Theme.durationNormal; easing.type: Easing.OutCubic } }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingXl
                spacing: Theme.spacingLg

                // 标题 + 模式切换 Tab
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "登录"
                            color: root.mode === "login" ? Theme.primary : Theme.textSecondary
                            font.pixelSize: Theme.fontSizeSubtitle
                            font.bold: root.mode === "login"
                            font.family: Theme.fontFamily
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 2
                            color: Theme.primary
                            visible: root.mode === "login"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.mode = "login"; root.clearErrors() }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "注册"
                            color: root.mode === "register" ? Theme.primary : Theme.textSecondary
                            font.pixelSize: Theme.fontSizeSubtitle
                            font.bold: root.mode === "register"
                            font.family: Theme.fontFamily
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 2
                            color: Theme.primary
                            visible: root.mode === "register"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.mode = "register"; root.clearErrors() }
                        }
                    }
                }

                // 用户名
                AppTextField {
                    id: usernameField
                    Layout.fillWidth: true
                    label: "用户名"
                    placeholderText: "请输入用户名"
                    errorText: usernameError
                    onSubmitted: root.submit()
                }

                // 密码
                AppTextField {
                    id: passwordField
                    Layout.fillWidth: true
                    label: "密码"
                    placeholderText: "请输入密码（至少 6 位）"
                    echoMode: TextInput.Password
                    errorText: passwordError
                    onSubmitted: root.submit()
                }

                // 确认密码（仅注册）
                AppTextField {
                    id: confirmPasswordField
                    Layout.fillWidth: true
                    label: "确认密码"
                    placeholderText: "请再次输入密码"
                    echoMode: TextInput.Password
                    errorText: confirmError
                    visible: root.mode === "register"
                    onSubmitted: root.submit()
                }

                Item { Layout.fillHeight: true }

                // 提交按钮
                AppButton {
                    id: submitBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.controlHeight
                    text: root.mode === "login" ? "登录" : "注册"
                    variant: "primary"
                    enabled: !root.busy

                    onClicked: root.submit()
                }

                // 错误提示
                Text {
                    id: formError
                    Layout.fillWidth: true
                    color: Theme.error
                    font.pixelSize: Theme.fontSizeCaption
                    font.family: Theme.fontFamily
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    visible: text !== ""
                }
            }
        }
    }

    // ---- 状态属性 ----
    property string usernameError: ""
    property string passwordError: ""
    property string confirmError: ""
    property string formErrorText: ""

    function clearErrors() {
        root.usernameError = ""
        root.passwordError = ""
        root.confirmError = ""
        formError.text = ""
    }

    function validate() {
        clearErrors()
        var ok = true
        if (usernameField.text.trim() === "") {
            root.usernameError = "用户名不能为空"
            ok = false
        }
        if (passwordField.text.length < 6) {
            root.passwordError = "密码至少 6 位"
            ok = false
        }
        if (root.mode === "register") {
            if (confirmPasswordField.text !== passwordField.text) {
                root.confirmError = "两次输入的密码不一致"
                ok = false
            }
        }
        return ok
    }

    function submit() {
        if (!validate()) return
        root.busy = true
        formError.text = ""

        if (root.mode === "login") {
            apiClient.login(usernameField.text.trim(), passwordField.text)
        } else {
            apiClient.registerUser(usernameField.text.trim(), passwordField.text)
        }
    }

    // ---- 信号连接 ----
    Connections {
        target: apiClient
        function onLoginFinished(response) {
            root.busy = false
            if (response.code !== undefined && response.code !== 200 && response.code >= 400) {
                formError.text = response.msg || "登录失败"
                return
            }
            // 服务器返回 {code, msg, data:{token, user:{id, username, role, signature}}}
            var data = response.data || {}
            var userObj = data.user || {}
            var token = data.token || ""
            var userId = userObj.id || 0
            var username = userObj.username || usernameField.text.trim()
            var role = userObj.role || "user"
            if (token === "" || userId === 0) {
                formError.text = "登录响应异常"
                return
            }
            apiClient.setToken(token)
            authManager.setLoginInfo(userId, username, role, token)
        }
        function onRegisterFinished(response) {
            root.busy = false
            if (response.code !== undefined && response.code >= 400) {
                formError.text = response.msg || "注册失败"
                return
            }
            formError.color = Theme.success
            formError.text = "注册成功，请登录"
            // 切换到登录并预填用户名
            root.mode = "login"
            passwordField.text = ""
            confirmPasswordField.text = ""
        }
        function onRequestError(endpoint, errorString) {
            root.busy = false
            formError.color = Theme.error
            formError.text = errorString
        }
    }
}

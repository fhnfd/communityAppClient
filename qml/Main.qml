import QtQuick
import QtQuick.Controls.Basic
import "./pages"

/**
 * @brief 应用根窗口
 *
 * 根据 authManager.isLoggedIn 决定显示 LoginPage 或 AppWindow。
 * 登录成功后 LoginPage 调用 authManager.setLoginInfo，触发 isLoggedIn 变化自动切换。
 */
ApplicationWindow {
    id: root
    width: 1200
    height: 800
    minimumWidth: 1024
    minimumHeight: 680
    visible: true
    title: "社区"
    color: Theme.background

    /// 全局错误提示
    function showError(msg) {
        errorToast.text = msg
        errorToast.open()
    }

    // 登录页 / 主界面切换
    Loader {
        id: mainLoader
        anchors.fill: parent
        sourceComponent: authManager.isLoggedIn ? appWindowComp : loginPageComp
    }

    Component {
        id: loginPageComp
        LoginPage {}
    }

    Component {
        id: appWindowComp
        AppWindow {}
    }

    // 通用错误 Toast
    Popup {
        id: errorToast
        anchors.centerIn: parent
        width: 360
        height: 60
        modal: false
        padding: Theme.spacingLg
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: Theme.error
            radius: Theme.radiusButton
            opacity: 0.95
        }

        contentItem: Text {
            text: errorToast.text || ""
            color: "#FFFFFF"
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }

        onOpened: closeTimer.start()
        Timer {
            id: closeTimer
            interval: 2500
            onTriggered: errorToast.close()
        }

        property string text: ""
    }
}

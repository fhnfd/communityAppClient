import QtQuick

/**
 * @brief 圆形首字母头像
 *
 * 根据用户名首字母生成圆形头像，背景色由 Theme.avatarColor 决定。
 */
Item {
    id: avatar

    /// 用户名
    property string name: ""
    /// 头像直径
    property int size: Theme.avatarSize

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.avatarColor(avatar.name && avatar.name.length > 0
                                 ? avatar.name.charAt(0).toUpperCase() : "?")

        Text {
            anchors.centerIn: parent
            text: avatar.name && avatar.name.length > 0
                  ? avatar.name.charAt(0).toUpperCase() : "?"
            color: "#FFFFFF"
            font.pixelSize: avatar.size * 0.45
            font.bold: true
            font.family: Theme.fontFamily
        }
    }
}

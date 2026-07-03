import QtQuick

/**
 * @brief 空状态占位
 *
 * 居中显示图标 + 标题 + 副标题，用于列表为空时。
 */
Item {
    id: root

    /// 标题
    property string title: "暂无数据"
    /// 副标题
    property string subtitle: ""
    /// 图标路径（可选）
    property string iconSource: ""

    implicitHeight: 240
    implicitWidth: 400

    Column {
        anchors.centerIn: parent
        spacing: Theme.spacingMd

        Image {
            source: root.iconSource
            visible: root.iconSource !== ""
            width: 64; height: 64
            anchors.horizontalCenter: parent.horizontalCenter
            fillMode: Image.PreserveAspectFit
            opacity: 0.5
        }

        Text {
            text: root.title
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSizeSubtitle
            font.family: Theme.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: root.subtitle
            color: Theme.textDisabled
            font.pixelSize: Theme.fontSizeCaption
            font.family: Theme.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.subtitle !== ""
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            width: 320
        }
    }
}

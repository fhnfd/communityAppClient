import QtQuick
import QtQuick.Controls.Basic

/**
 * @brief 分页控件
 *
 * 显示上一页 / 下一页按钮，当前页 / 总页数。
 */
Item {
    id: root

    /// 当前页（1-based）
    property int currentPage: 1
    /// 总页数
    property int totalPages: 1
    /// 切换页信号
    signal pageRequested(int page)

    implicitHeight: 36
    implicitWidth: row.implicitWidth

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.spacingSm

        Button {
            text: "上一页"
            enabled: root.currentPage > 1
            height: 32
            width: 72
            font.pixelSize: Theme.fontSizeCaption
            font.family: Theme.fontFamily
            palette.buttonText: enabled ? Theme.textPrimary : Theme.textDisabled
            background: Rectangle {
                color: parent.enabled ? (parent.hovered ? Theme.surfaceHover : Theme.surface)
                                       : "transparent"
                border.width: 1
                border.color: Theme.divider
                radius: Theme.radiusButton
                Behavior on color { ColorAnimation { duration: Theme.durationFast } }
            }
            onClicked: if (root.currentPage > 1) root.pageRequested(root.currentPage - 1)
        }

        Text {
            text: root.currentPage + " / " + Math.max(1, root.totalPages)
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            width: 80
        }

        Button {
            text: "下一页"
            enabled: root.currentPage < root.totalPages
            height: 32
            width: 72
            font.pixelSize: Theme.fontSizeCaption
            font.family: Theme.fontFamily
            palette.buttonText: enabled ? Theme.textPrimary : Theme.textDisabled
            background: Rectangle {
                color: parent.enabled ? (parent.hovered ? Theme.surfaceHover : Theme.surface)
                                       : "transparent"
                border.width: 1
                border.color: Theme.divider
                radius: Theme.radiusButton
                Behavior on color { ColorAnimation { duration: Theme.durationFast } }
            }
            onClicked: if (root.currentPage < root.totalPages)
                          root.pageRequested(root.currentPage + 1)
        }
    }
}

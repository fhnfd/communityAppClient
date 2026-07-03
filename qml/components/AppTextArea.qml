import QtQuick
import QtQuick.Controls.Basic

/**
 * @brief 带标签的多行文本输入框
 */
FocusScope {
    id: root

    property string label: ""
    property string placeholderText: ""
    property alias text: area.text
    property int minimumHeight: 120

    implicitHeight: column.implicitHeight
    implicitWidth: 480

    Column {
        id: column
        anchors.fill: parent
        spacing: Theme.spacingXs

        Text {
            visible: root.label !== ""
            text: root.label
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSizeCaption
            font.family: Theme.fontFamily
        }

        TextArea {
            id: area
            width: parent.width
            height: Math.max(root.minimumHeight, contentHeight + 16)
            placeholderText: root.placeholderText
            color: Theme.textPrimary
            placeholderTextColor: Theme.textDisabled
            selectedTextColor: "#FFFFFF"
            selectionColor: Theme.primary
            wrapMode: TextArea.Wrap
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            topPadding: Theme.spacingSm
            bottomPadding: Theme.spacingSm
            leftPadding: Theme.spacingMd
            rightPadding: Theme.spacingMd

            background: Rectangle {
                radius: Theme.radiusButton
                color: Theme.surface
                border.width: area.activeFocus ? 2 : 1
                border.color: area.activeFocus ? Theme.primary : Theme.divider
                Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }
            }
        }
    }
}

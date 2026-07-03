import QtQuick
import QtQuick.Controls.Basic

/**
 * @brief 带标签与错误提示的文本输入框
 *
 * 上方显示 label（可选），下方显示 errorText（非空时红色）。
 * focus 时边框变蓝，支持 placeholder。
 */
FocusScope {
    id: root

    /// 标签文本（可空）
    property string label: ""
    /// 错误提示文本（非空时显示且输入框边框变红）
    property string errorText: ""
    /// placeholder
    property string placeholderText: ""
    /// 文本
    property alias text: input.text
    /// 回显模式（密码用 Password）
    property alias echoMode: input.echoMode
    /// 是否禁用
    property bool readOnly: false
    /// 提交信号
    signal submitted()

    implicitHeight: column.implicitHeight
    implicitWidth: 280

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

        TextField {
            id: input
            width: parent.width
            height: Theme.controlHeight
            placeholderText: root.placeholderText
            readOnly: root.readOnly
            color: Theme.textPrimary
            placeholderTextColor: Theme.textDisabled
            selectedTextColor: "#FFFFFF"
            selectionColor: Theme.primary
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            leftPadding: Theme.spacingMd
            rightPadding: Theme.spacingMd

            background: Rectangle {
                radius: Theme.radiusButton
                color: Theme.surface
                border.width: input.activeFocus ? 2 : 1
                border.color: root.errorText !== "" ? Theme.error
                              : input.activeFocus ? Theme.primary : Theme.divider
                Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }
            }

            onAccepted: root.submitted()
            Keys.onEnterPressed: root.submitted()
        }

        Text {
            visible: root.errorText !== ""
            text: root.errorText
            color: Theme.error
            font.pixelSize: Theme.fontSizeCaption
            font.family: Theme.fontFamily
            wrapMode: Text.WordWrap
            width: parent.width
        }
    }
}

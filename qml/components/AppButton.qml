import QtQuick
import QtQuick.Controls.Basic

/**
 * @brief 通用按钮组件
 *
 * 支持四种 variant：primary（主按钮，蓝色填充）、secondary（次按钮，灰色描边）、
 * danger（危险按钮，红色填充）、ghost（幽灵按钮，透明背景）。
 * 内置 hover/press 动画。
 */
Button {
    id: control

    /// 按钮变体：primary / secondary / danger / ghost
    property string variant: "primary"
    /// 是否带图标（可选，留空则不显示）
    property string iconSource: ""

    implicitHeight: Theme.controlHeight
    implicitWidth: Math.max(96, content.implicitWidth + leftPadding + rightPadding)
    padding: Theme.spacingLg
    hoverEnabled: true

    Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }

    contentItem: Row {
        id: content
        spacing: Theme.spacingSm
        anchors.centerIn: parent

        Image {
            source: control.iconSource !== "" ? control.iconSource : ""
            visible: control.iconSource !== ""
            width: 16; height: 16
            anchors.verticalCenter: parent.verticalCenter
            fillMode: Image.PreserveAspectFit
        }

        Text {
            text: control.text
            color: textColor
            font.pixelSize: Theme.fontSizeBody
            font.family: Theme.fontFamily
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    background: Rectangle {
        implicitHeight: Theme.controlHeight
        radius: Theme.radiusButton
        color: bgColor
        border.width: control.variant === "secondary" ? 1 : 0
        border.color: Theme.primary

        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

        // 按下缩放动画
        scale: control.pressed ? 0.97 : 1.0
        Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
    }

    /// 当前文本颜色
    readonly property color textColor: {
        if (control.variant === "primary") {
            return control.hovered ? Theme.textPrimary : "#FFFFFF"
        }
        if (control.variant === "danger") {
            return control.hovered ? Theme.textPrimary : "#FFFFFF"
        }
        if (control.variant === "secondary") return Theme.primary
        // ghost
        return Theme.textPrimary
    }

    /// 当前背景颜色
    readonly property color bgColor: {
        if (control.variant === "primary") {
            if (!control.enabled) return Theme.surfacePressed
            return control.pressed ? Theme.primaryPressed
                 : control.hovered ? Theme.primaryHover : Theme.primary
        }
        if (control.variant === "danger") {
            if (!control.enabled) return Theme.surfacePressed
            return control.pressed ? "#DC2626"
                 : control.hovered ? "#F87171" : Theme.danger
        }
        if (control.variant === "secondary") {
            return control.pressed ? Theme.surfacePressed
                 : control.hovered ? Theme.surfaceHover : "transparent"
        }
        // ghost
        return control.pressed ? Theme.surfacePressed
             : control.hovered ? Theme.surfaceHover : "transparent"
    }
}

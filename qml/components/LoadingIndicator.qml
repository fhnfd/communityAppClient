import QtQuick

/**
 * @brief 加载指示器（旋转动画）
 */
Item {
    id: root

    /// 旋转速度（毫秒一圈）
    property int duration: 900
    /// 是否可见
    property bool running: true
    /// 圆圈半径
    property int radius: 14
    /// 线宽
    property int lineWidth: 3
    /// 颜色
    property color color: Theme.primary

    implicitWidth: radius * 2 + lineWidth * 2
    implicitHeight: implicitWidth
    visible: running

    Rectangle {
        id: spinner
        anchors.fill: parent
        color: "transparent"
        radius: width / 2

        // 用一个圆弧段模拟 spinner：用一个 Rectangle + 旋转，再用一个不透明遮罩
        // 简化方案：旋转一个"半圆"虚线圆
        Canvas {
            id: canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.lineWidth = root.lineWidth
                ctx.strokeStyle = root.color
                ctx.beginPath()
                var cx = width / 2
                var cy = height / 2
                var r = root.radius
                ctx.arc(cx, cy, r, 0, Math.PI * 1.4)
                ctx.stroke()
            }
            Component.onCompleted: requestPaint()
        }

        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: root.duration
            loops: Animation.Infinite
            running: root.running
        }
    }
}

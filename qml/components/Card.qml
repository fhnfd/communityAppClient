import QtQuick

/**
 * @brief 卡片容器
 *
 * 圆角矩形，深色表面色，hover 时微微抬升 + 边框高亮。
 * 用于 PostCard / VideoCard 等内容容器。
 */
Rectangle {
    id: card

    /// 是否响应 hover 抬升效果
    property bool interactive: true
    /// 暴露给子类（如 VideoCard）的 hover 状态。
    /// 子类不能直接访问 cardMouse id（QML id 仅组件内可见）。
    readonly property bool hovered: cardMouse.containsMouse
    /// 点击信号
    signal clicked()

    radius: Theme.radiusCard
    color: cardMouse.containsMouse ? Theme.surfaceHover : Theme.surface
    border.width: 1
    border.color: cardMouse.containsMouse ? Theme.primary : Theme.divider

    Behavior on color { ColorAnimation { duration: Theme.durationFast } }
    scale: cardMouse.containsPress ? 0.99 : 1.0
    Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

    MouseArea {
        id: cardMouse
        anchors.fill: parent
        hoverEnabled: card.interactive
        enabled: card.interactive
        cursorShape: card.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: card.clicked()
    }
}

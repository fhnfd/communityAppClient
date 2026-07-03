import QtQuick

/**
 * @brief 图片缩略图（120x90）+ 移除按钮
 *
 * 用于发帖/发布视频页预览选中的本地图片。
 * source 通常为 FileDialog 返回的 fileUrl（本地预览）。
 */
Item {
    id: root

    /// 本地图片 URL（file:///...）
    property url source: ""
    /// 是否正在上传（true 时显示半透明遮罩 + Loading）
    property bool uploading: false
    /// 移除信号
    signal removeRequested()

    width: Theme.thumbnailWidth
    height: Theme.thumbnailHeight

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSmall
        color: Theme.surface
        border.width: 1
        border.color: Theme.divider
        clip: true

        Image {
            anchors.fill: parent
            source: root.source
            fillMode: Image.PreserveAspectCrop
            visible: !root.uploading
        }

        // 上传中遮罩
        Rectangle {
            anchors.fill: parent
            color: "#80000000"
            visible: root.uploading

            LoadingIndicator {
                anchors.centerIn: parent
                radius: 10
            }
        }
    }

    // 右上角移除按钮
    Rectangle {
        width: 20; height: 20
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: -6
        anchors.rightMargin: -6
        radius: 10
        color: removeMa.containsMouse ? Theme.error : Theme.surfacePressed
        border.width: 1
        border.color: Theme.divider
        visible: !root.uploading

        Text {
            anchors.centerIn: parent
            text: "×"
            color: "#FFFFFF"
            font.pixelSize: 14
            font.bold: true
        }

        MouseArea {
            id: removeMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeRequested()
        }
    }
}

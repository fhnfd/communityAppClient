import QtQuick
import QtQuick.Controls.Basic

/**
 * @brief 搜索栏
 *
 * 左侧搜索图标，输入框，右侧清除按钮（有文本时显示）。
 * 回车或失焦时 emit searchRequested(text)。
 */
FocusScope {
    id: root

    property string placeholderText: "搜索..."
    property alias text: input.text
    signal searchRequested(string keyword)
    signal cleared()

    implicitHeight: Theme.controlHeight
    implicitWidth: 320

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusButton
        color: Theme.surface
        border.width: input.activeFocus ? 2 : 1
        border.color: input.activeFocus ? Theme.primary : Theme.divider

        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.spacingSm
            anchors.rightMargin: Theme.spacingSm
            spacing: Theme.spacingXs

            Image {
                source: "qrc:/qt/qml/communityAppClient/resources/icons/search.svg"
                width: 16; height: 16
                anchors.verticalCenter: parent.verticalCenter
                fillMode: Image.PreserveAspectFit
            }

            TextField {
                id: input
                width: parent.width - 16 - (clearBtn.visible ? 24 : 0) - 8
                height: parent.height
                placeholderText: root.placeholderText
                color: Theme.textPrimary
                placeholderTextColor: Theme.textDisabled
                background: Rectangle { color: "transparent" }
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Theme.fontSizeBody
                font.family: Theme.fontFamily
                leftPadding: 0
                onAccepted: root.searchRequested(input.text)
                onTextEdited: {
                    if (input.text === "") root.cleared()
                }
            }

            Image {
                id: clearBtn
                source: "qrc:/qt/qml/communityAppClient/resources/icons/search_clear.svg"
                width: 16; height: 16
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text !== ""
                fillMode: Image.PreserveAspectFit

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        input.text = ""
                        root.cleared()
                        root.searchRequested("")
                    }
                }
            }
        }
    }
}

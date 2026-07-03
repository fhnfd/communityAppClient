import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "../components"
import "../views"

/**
 * @brief 我的收藏帖子页
 *
 * 调 apiClient.getFavorites("post") + 取消收藏。
 */
Item {
    id: root
    objectName: "myFavPostsPage"

    property string keyword: ""
    property bool loading: false
    property bool needsReload: true
    readonly property string uploadsBaseUrl: "http://localhost:8080/uploads"

    function activate() {
        if (favoriteModel.rowCount === 0 || root.needsReload) {
            root.reload()
        }
    }

    function reload() {
        root.loading = true
        apiClient.getFavorites("post", root.keyword)
    }

    function handleResponse(response) {
        root.loading = false
        root.needsReload = false
        if (response.code !== undefined && response.code >= 400) {
            root.showError(response.msg || "加载失败")
            return
        }
        // 服务器统一返回 {code, msg, data:{list}} 信封格式
        var payload = response.data || response
        var favorites = payload.list || response.favorites || response.list || []
        favoriteModel.setFavorites(favorites)
    }

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    Component.onCompleted: activate()

    Connections {
        target: apiClient
        function onGetFavoritesFinished(response) {
            // 仅处理 post 类型（此页只关心帖子收藏）
            root.handleResponse(response)
        }
        function onRemoveFavoriteFinished(response) {
            if (response.code === undefined || response.code < 400) {
                root.reload()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            Text {
                text: "我的收藏帖子"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeSubtitle
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            AppButton {
                text: "刷新"
                variant: "secondary"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/upload.svg"
                onClicked: root.reload()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            LoadingIndicator {
                anchors.centerIn: parent
                visible: root.loading && favoriteModel.rowCount === 0
            }

            EmptyState {
                anchors.fill: parent
                title: "还没有收藏帖子"
                subtitle: "去社区发现感兴趣的内容"
                iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/star.svg"
                visible: !root.loading && favoriteModel.rowCount === 0
            }

            ScrollView {
                anchors.fill: parent
                visible: favoriteModel.rowCount > 0
                clip: true

                ListView {
                    id: favList
                    width: parent.width
                    spacing: Theme.spacingMd
                    model: favoriteModel

                    delegate: Card {
                        width: favList.width
                        implicitHeight: 100

                        // 点击卡片打开帖子详情
                        onClicked: detailPopup.openDetail(model.targetId)

                        property int favTargetId: model.targetId
                        property string favTitle: model.title
                        property string favContent: model.content
                        property string favCreatedAt: model.createdAt

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.spacingLg
                            spacing: Theme.spacingLg

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingXs

                                Text {
                                    text: model.title
                                    color: Theme.textPrimary
                                    font.pixelSize: Theme.fontSizeSubtitle
                                    font.bold: true
                                    font.family: Theme.fontFamily
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: model.content
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.fontSizeCaption
                                    font.family: Theme.fontFamily
                                    Layout.fillWidth: true
                                    maximumLineCount: 2
                                    wrapMode: Text.WordWrap
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: "收藏于 " + Theme.formatTime(model.createdAt)
                                    color: Theme.textDisabled
                                    font.pixelSize: Theme.fontSizeCaption
                                    font.family: Theme.fontFamily
                                }
                            }

                            // 取消收藏按钮
                            Rectangle {
                                width: 76
                                height: 32
                                radius: Theme.radiusButton
                                color: unfavMa.containsMouse ? Theme.surfaceHover : "transparent"
                                border.width: 1
                                border.color: Theme.primary

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Image {
                                        source: "qrc:/qt/qml/communityAppClient/resources/icons/star_filled.svg"
                                        width: 14; height: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        fillMode: Image.PreserveAspectFit
                                    }
                                    Text {
                                        text: "取消"
                                        color: Theme.warning
                                        font.pixelSize: Theme.fontSizeCaption
                                        font.family: Theme.fontFamily
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    id: unfavMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        apiClient.removeFavorite("post", model.targetId)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // 帖子详情弹层（Popup 仅支持 anchors.centerIn）
    PostDetailView {
        id: detailPopup
        uploadsBaseUrl: root.uploadsBaseUrl
        z: 200
    }
}

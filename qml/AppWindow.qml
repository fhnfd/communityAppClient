import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import "./components"
import "./pages"

/**
 * @brief 主应用窗口（登录后）
 *
 * 左侧导航栏（10 项）+ 顶部用户信息 + 底部退出按钮。
 * 右侧 StackView 页面切换，横向滑动动画 250ms。
 */
Item {
    id: root
    objectName: "appWindow"

    /// 当前激活的导航项 key
    property string activeNav: "communityPosts"

    /// 导航项配置：key -> { title, icon, page }
    readonly property var navItems: [
        { key: "communityPosts",   title: "社区帖子",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/home.svg",       page: "CommunityPostsPage" },
        { key: "communityVideos",  title: "社区视频",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/video.svg",      page: "CommunityVideosPage" },
        { key: "profile",          title: "个人资料",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/user.svg",       page: "ProfilePage" },
        { key: "publishPost",      title: "发布帖子",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/edit.svg",       page: "PublishPostPage" },
        { key: "publishVideo",     title: "发布视频",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/upload.svg",     page: "PublishVideoPage" },
        { key: "myPosts",          title: "我的帖子",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/edit.svg",       page: "MyPostsPage" },
        { key: "myVideos",         title: "我的视频",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/video.svg",      page: "MyVideosPage" },
        { key: "myFavPosts",       title: "我的收藏帖子", icon: "qrc:/qt/qml/communityAppClient/resources/icons/star.svg",       page: "MyFavPostsPage" },
        { key: "myFavVideos",      title: "我的收藏视频", icon: "qrc:/qt/qml/communityAppClient/resources/icons/star.svg",       page: "MyFavVideosPage" },
        { key: "messages",         title: "消息中心",     icon: "qrc:/qt/qml/communityAppClient/resources/icons/message.svg",    page: "MessagesPage" }
    ]

    /// 切换页面
    function switchTo(navKey) {
        root.activeNav = navKey
        var item = findNavItem(navKey)
        if (item) {
            // 替换 StackView 顶层（横向滑动）
            pageStack.replace(pageMap[item.page], StackView.ReplaceTransition)
        }
    }

    function findNavItem(key) {
        for (var i = 0; i < navItems.length; ++i) {
            if (navItems[i].key === key) return navItems[i]
        }
        return null
    }

    /// 页面组件映射
    readonly property var pageMap: ({
        "CommunityPostsPage":   communityPostsComp,
        "CommunityVideosPage": communityVideosComp,
        "ProfilePage":          profileComp,
        "PublishPostPage":      publishPostComp,
        "PublishVideoPage":     publishVideoComp,
        "MyPostsPage":          myPostsComp,
        "MyVideosPage":         myVideosComp,
        "MyFavPostsPage":       myFavPostsComp,
        "MyFavVideosPage":      myFavVideosComp,
        "MessagesPage":         messagesComp
    })

    Component { id: communityPostsComp;   CommunityPostsPage {} }
    Component { id: communityVideosComp; CommunityVideosPage {} }
    Component { id: profileComp;          ProfilePage {} }
    Component { id: publishPostComp;      PublishPostPage {} }
    Component { id: publishVideoComp;     PublishVideoPage {} }
    Component { id: myPostsComp;           MyPostsPage {} }
    Component { id: myVideosComp;          MyVideosPage {} }
    Component { id: myFavPostsComp;        MyFavPostsPage {} }
    Component { id: myFavVideosComp;       MyFavVideosPage {} }
    Component { id: messagesComp;          MessagesPage {} }

    // 弹层容器（帖子/视频详情、用户信息）
    property var detailPopupContainer: detailContainer

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ---- 左侧导航栏 ----
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.sidebarWidth
            color: Theme.surface

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // 顶部用户信息
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                    color: "transparent"

                    Row {
                        anchors.centerIn: parent
                        spacing: Theme.spacingSm

                        Avatar {
                            name: authManager.currentUsername
                            size: 40
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Column {
                            spacing: 2
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                text: authManager.currentUsername || "未登录"
                                color: Theme.textPrimary
                                font.pixelSize: Theme.fontSizeBody
                                font.bold: true
                                font.family: Theme.fontFamily
                            }
                            Text {
                                text: authManager.currentUserRole === "admin" ? "管理员" : "普通用户"
                                color: Theme.textSecondary
                                font.pixelSize: Theme.fontSizeCaption
                                font.family: Theme.fontFamily
                            }
                        }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: Theme.divider
                    }
                }

                // 导航项列表
                ListView {
                    id: navList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: root.navItems
                    spacing: 2
                    interactive: false

                    delegate: Rectangle {
                        width: navList.width
                        height: 44
                        color: modelData.key === root.activeNav
                               ? Theme.primary
                               : (navItemMa.containsMouse ? Theme.surfaceHover : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.spacingLg
                            spacing: Theme.spacingMd

                            Image {
                                source: modelData.icon
                                width: 18; height: 18
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                            }
                            Text {
                                text: modelData.title
                                color: modelData.key === root.activeNav ? "#FFFFFF" : Theme.textPrimary
                                font.pixelSize: Theme.fontSizeBody
                                font.family: Theme.fontFamily
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: navItemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.switchTo(modelData.key)
                        }
                    }
                }

                // 底部退出按钮
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 56
                    color: "transparent"

                    Rectangle {
                        anchors.top: parent.top
                        width: parent.width
                        height: 1
                        color: Theme.divider
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: Theme.spacingSm

                        Image {
                            source: "qrc:/qt/qml/communityAppClient/resources/icons/logout.svg"
                            width: 18; height: 18
                            anchors.verticalCenter: parent.verticalCenter
                            fillMode: Image.PreserveAspectFit
                        }
                        Text {
                            text: "退出登录"
                            color: Theme.error
                            font.pixelSize: Theme.fontSizeBody
                            font.family: Theme.fontFamily
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: parent.parent.color = Theme.surfaceHover
                        onExited: parent.parent.color = "transparent"
                        onClicked: {
                            authManager.logout()
                        }
                    }
                }
            }
        }

        // 分隔线
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.divider
        }

        // ---- 右侧主内容区 ----
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // 顶部标题栏
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                color: Theme.background

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.spacingXl
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        var item = root.findNavItem(root.activeNav)
                        return item ? item.title : ""
                    }
                    color: Theme.textPrimary
                    font.pixelSize: Theme.fontSizeSubtitle
                    font.bold: true
                    font.family: Theme.fontFamily
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Theme.divider
                }
            }

            // 页面 StackView（横向滑动动画）
            StackView {
                id: pageStack
                Layout.fillWidth: true
                Layout.fillHeight: true
                initialItem: communityPostsComp

                // 横向滑动过渡
                replaceEnter: Transition {
                    PropertyAnimation {
                        property: "x"
                        from: pageStack.width
                        to: 0
                        duration: Theme.durationNormal
                        easing.type: Easing.OutCubic
                    }
                    PropertyAnimation {
                        property: "opacity"
                        from: 0.0
                        to: 1.0
                        duration: Theme.durationNormal
                    }
                }
                replaceExit: Transition {
                    PropertyAnimation {
                        property: "x"
                        from: 0
                        to: -pageStack.width
                        duration: Theme.durationNormal
                        easing.type: Easing.OutCubic
                    }
                    PropertyAnimation {
                        property: "opacity"
                        from: 1.0
                        to: 0.0
                        duration: Theme.durationNormal
                    }
                }
            }
        }
    }

    // 详情弹层容器（PostDetailView / VideoDetailView / UserInfoView 作为弹层挂在这里）
    Item {
        id: detailContainer
        anchors.fill: parent
        z: 100
    }
}

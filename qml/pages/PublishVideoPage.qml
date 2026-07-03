import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import "../components"

/**
 * @brief 发布视频页
 *
 * 流程：
 *   1. 标题 + "选择视频"按钮（FileDialog 过滤视频文件）
 *   2. 显示选中本地路径
 *   3. 上传视频（apiClient.uploadVideo(filePath)）→ 服务器返回 video_path
 *   4. 发布按钮：调 apiClient.createVideo(title, serverVideoPath)
 *
 * 视频文件同样仅通过 FileDialog 选择，禁止文本框输入文件路径。
 */
Item {
    id: root
    objectName: "publishVideoPage"

    /// 选中视频本地路径
    property url selectedVideoUrl: ""
    property string selectedVideoName: ""
    /// 是否正在上传视频
    property bool uploading: false
    /// 上传进度 0..1
    property real uploadProgress: 0
    /// 服务器返回的视频路径
    property string serverVideoPath: ""
    /// 是否正在发布
    property bool publishing: false

    function showError(msg) {
        var p = root.parent
        while (p && !p.showError) p = p.parent
        if (p && p.showError) p.showError(msg)
    }

    function showSuccess(msg) {
        successText.text = msg
        successText.visible = true
        successTimer.restart()
    }

    Timer {
        id: successTimer
        interval: 2000
        onTriggered: successText.visible = false
    }

    function pickVideo() {
        videoFileDialog.open()
    }

    function onVideoSelected(fileUrl) {
        root.selectedVideoUrl = fileUrl
        // 提取文件名
        var str = fileUrl.toString()
        var idx = Math.max(str.lastIndexOf("/"), str.lastIndexOf("\\"))
        root.selectedVideoName = idx >= 0 ? str.substring(idx + 1) : str
        root.serverVideoPath = ""
        root.uploadProgress = 0
        // 立即上传
        root.uploading = true
        apiClient.uploadVideo(fileUrl.toString().replace("file:///", ""))
    }

    function publish() {
        var title = titleField.text.trim()
        if (title === "") {
            titleField.errorText = "请输入标题"
            return
        }
        titleField.errorText = ""

        if (root.selectedVideoUrl === "") {
            root.showError("请先选择视频")
            return
        }
        if (root.uploading) {
            root.showError("视频正在上传，请稍候")
            return
        }
        if (root.serverVideoPath === "") {
            root.showError("视频尚未上传成功")
            return
        }

        root.publishing = true
        apiClient.createVideo(title, root.serverVideoPath)
    }

    function resetForm() {
        titleField.text = ""
        root.selectedVideoUrl = ""
        root.selectedVideoName = ""
        root.serverVideoPath = ""
        root.uploading = false
        root.uploadProgress = 0
        root.publishing = false
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            Text {
                text: "发布视频"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeHeader
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            Text {
                id: successText
                visible: false
                text: ""
                color: Theme.success
                font.pixelSize: Theme.fontSizeBody
                font.family: Theme.fontFamily
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            radius: Theme.radiusCard

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingXl
                spacing: Theme.spacingLg

                AppTextField {
                    id: titleField
                    Layout.fillWidth: true
                    label: "标题"
                    placeholderText: "请输入视频标题"
                }

                // 视频选择区
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingSm

                    Text {
                        text: "视频文件"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.fontSizeCaption
                        font.family: Theme.fontFamily
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingMd

                        // 选择视频按钮
                        AppButton {
                            text: "选择视频"
                            variant: "secondary"
                            iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/video.svg"
                            enabled: !root.uploading
                            onClicked: root.pickVideo()

                            ToolTip.visible: hovered
                            ToolTip.text: "通过文件对话框选择视频文件"
                            ToolTip.delay: 500
                        }

                        Text {
                            text: root.selectedVideoName !== ""
                                  ? root.selectedVideoName
                                  : "未选择视频"
                            color: root.selectedVideoName !== ""
                                   ? Theme.textPrimary : Theme.textDisabled
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                            Layout.fillWidth: true
                            elide: Text.ElideMiddle
                        }

                        // 状态
                        Text {
                            text: root.uploading ? "上传中... " + Math.round(root.uploadProgress * 100) + "%"
                                  : root.serverVideoPath !== "" ? "已上传" : ""
                            color: root.uploading ? Theme.warning : Theme.success
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                            visible: text !== ""
                        }
                    }

                    // 上传进度条
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4
                        color: Theme.divider
                        radius: 2
                        visible: root.uploading

                        Rectangle {
                            width: parent.width * root.uploadProgress
                            height: parent.height
                            radius: 2
                            color: Theme.primary
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingMd

                    Item { Layout.fillWidth: true }

                    AppButton {
                        text: "清空"
                        variant: "primary"
                        enabled: !root.publishing && !root.uploading
                        onClicked: root.resetForm()
                    }

                    AppButton {
                        id: publishBtn
                        text: root.publishing ? "发布中..." : "发布"
                        variant: "primary"
                        enabled: !root.publishing && !root.uploading
                        onClicked: root.publish()
                    }
                }
            }
        }
    }

    // 视频选择对话框
    FileDialog {
        id: videoFileDialog
        title: "请选择视频"
        fileMode: FileDialog.OpenFile
        nameFilters: ["视频文件 (*.mp4 *.avi *.mkv *.mov *.flv *.wmv *.webm)"]
        onAccepted: {
            root.onVideoSelected(videoFileDialog.currentFile)
        }
    }

    // ---- 信号连接 ----
    Connections {
        target: apiClient
        function onUploadVideoFinished(response) {
            root.uploading = false
            if (response.code === undefined || response.code < 400) {
                // 服务器返回 {code, msg, data:{path, filename}}，路径在 data
                var vdata = response.data || response
                root.serverVideoPath = vdata.path || vdata.video_path || vdata.url
                                      || response.path || response.video_path || response.url || ""
                if (root.serverVideoPath === "") {
                    root.showError("视频上传成功，但未收到服务器路径")
                }
            } else {
                root.serverVideoPath = ""
                root.showError(response.msg || "视频上传失败")
            }
        }
        function onCreateVideoFinished(response) {
            root.publishing = false
            if (response.code === undefined || response.code < 400) {
                root.showSuccess("发布成功！")
                root.resetForm()
            } else {
                root.showError(response.msg || "发布失败")
            }
        }
        function onRequestError(endpoint, errorString) {
            if (endpoint.indexOf("upload") >= 0) {
                root.uploading = false
            }
            root.showError(errorString)
        }
    }
}

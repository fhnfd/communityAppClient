import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import "../components"

/**
 * @brief 发布帖子页
 *
 * 关键设计：图片上传严格通过 FileDialog 按钮选择，禁止任何文本框粘贴图片。
 * 流程：
 *   1. 用户点击"选择图片"按钮 → FileDialog 打开，多选过滤图片
 *   2. 选中后逐张调 apiClient.uploadImageFromFile(fileUrl)，QML 仅传文件路径
 *   3. 上传中显示 ImageThumbnail 预览（本地 fileUrl）+ 移除按钮
 *   4. 发布按钮：校验 pendingUploads==0，拼接 image_paths，调 apiClient.createPost
 *
 * 代码中不存在任何接受图片数据的 TextField/TextArea。
 */
Item {
    id: root
    objectName: "publishPostPage"

    /// 待上传图片列表：[{ fileUrl, serverPath, uploading, error }]
    property var pendingImages: []
    /// 已选未上传完的图片数
    property int pendingUploads: 0
    /// 是否正在发布
    property bool publishing: false
    /// 服务器返回的图片路径数组（已上传成功）
    property var uploadedPaths: []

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

    /// 选择图片
    function pickImages() {
        imageFileDialog.open()
    }

    /// FileDialog 选中文件后调用：逐张上传
    function addImages(fileUrls) {
        if (!fileUrls || !fileUrls.length) return
        for (var i = 0; i < fileUrls.length; ++i) {
            var fileUrl = fileUrls[i]
            var entry = {
                fileUrl: fileUrl,
                serverPath: "",
                uploading: true,
                error: false
            }
            root.pendingImages.push(entry)
            root.pendingUploads++
            // 触发列表刷新
            root.pendingImages = root.pendingImages
            // 立即上传
            apiClient.uploadImageFromFile(fileUrl)
        }
        thumbList.model = root.pendingImages
    }

    /// 移除一张图片
    function removeImage(index) {
        if (index < 0 || index >= root.pendingImages.length) return
        var entry = root.pendingImages[index]
        if (entry.uploading) {
            // 上传中不能移除
            return
        }
        root.pendingImages.splice(index, 1)
        root.pendingImages = root.pendingImages
        thumbList.model = root.pendingImages
    }

    /// 发布
    function publish() {
        // 校验
        var title = titleField.text.trim()
        var content = contentArea.text.trim()
        if (title === "") {
            titleField.errorText = "请输入标题"
            return
        }
        titleField.errorText = ""
        if (content === "") {
            contentError.text = "请输入内容"
            return
        }
        contentError.text = ""

        if (root.pendingUploads > 0) {
            root.showError("还有 " + root.pendingUploads + " 张图片正在上传，请稍候")
            return
        }

        // 拼接 image_paths（逗号分隔服务器返回的 path）
        var imagePaths = ""
        for (var i = 0; i < root.pendingImages.length; ++i) {
            var entry = root.pendingImages[i]
            if (entry.serverPath && entry.serverPath !== "") {
                imagePaths += (imagePaths === "" ? "" : ",") + entry.serverPath
            }
        }

        root.publishing = true
        apiClient.createPost(title, content, imagePaths)
    }

    /// 重置表单
    function resetForm() {
        titleField.text = ""
        contentArea.text = ""
        root.pendingImages = []
        root.pendingUploads = 0
        root.uploadedPaths = []
        thumbList.model = []
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        spacing: Theme.spacingLg

        // 页面标题
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMd

            Text {
                text: "发布帖子"
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeHeader
                font.bold: true
                font.family: Theme.fontFamily
                Layout.fillWidth: true
            }

            // 成功提示
            Text {
                id: successText
                visible: false
                text: ""
                color: Theme.success
                font.pixelSize: Theme.fontSizeBody
                font.family: Theme.fontFamily
            }
        }

        // 表单卡片
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            radius: Theme.radiusCard

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spacingXl
                spacing: Theme.spacingLg

                // 可滚动表单区（内容过长时上下滑动，按钮始终可见）
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: availableWidth

                    ColumnLayout {
                        width: parent.width
                        spacing: Theme.spacingLg

                    // 标题
                    AppTextField {
                        id: titleField
                        Layout.fillWidth: true
                        label: "标题"
                        placeholderText: "请输入帖子标题"
                    }

                    // 内容
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingXs

                        AppTextArea {
                            id: contentArea
                            Layout.fillWidth: true
                            label: "内容"
                            placeholderText: "请输入帖子内容..."
                            minimumHeight: 180
                        }

                        Text {
                            id: contentError
                            color: Theme.error
                            font.pixelSize: Theme.fontSizeCaption
                            font.family: Theme.fontFamily
                            visible: text !== ""
                        }
                    }

                    // 图片选择区
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSm

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSm

                            Text {
                                text: "图片（可选）"
                                color: Theme.textSecondary
                                font.pixelSize: Theme.fontSizeCaption
                                font.family: Theme.fontFamily
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: root.pendingUploads > 0
                                      ? "上传中... (" + root.pendingUploads + ")"
                                      : ""
                                color: Theme.warning
                                font.pixelSize: Theme.fontSizeCaption
                                font.family: Theme.fontFamily
                            }
                        }

                        // 选择图片按钮
                        AppButton {
                            text: "选择图片"
                            variant: "secondary"
                            iconSource: "qrc:/qt/qml/communityAppClient/resources/icons/image.svg"
                            enabled: root.pendingUploads === 0
                            onClicked: root.pickImages()

                            ToolTip.visible: hovered
                            ToolTip.text: "通过文件对话框选择图片，不支持粘贴"
                            ToolTip.delay: 500
                        }

                        // 图片预览区
                        ScrollView {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 110
                            clip: true

                            Row {
                                id: thumbList
                                spacing: Theme.spacingSm
                                property var model: []

                                Repeater {
                                    model: thumbList.model
                                    delegate: ImageThumbnail {
                                        source: modelData.fileUrl
                                        uploading: modelData.uploading
                                        onRemoveRequested: root.removeImage(index)
                                    }
                                }
                            }
                        }
                    }
                    }   // 关闭可滚动 ColumnLayout
                }       // 关闭 ScrollView

                // 操作按钮
                RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingMd

                        Item { Layout.fillWidth: true }

                        AppButton {
                            text: "清空"
                            variant: "primary"
                            enabled: !root.publishing
                            onClicked: root.resetForm()
                        }

                        AppButton {
                            id: publishBtn
                            text: root.publishing ? "发布中..." : "发布"
                            variant: "primary"
                            enabled: !root.publishing && root.pendingUploads === 0
                            onClicked: root.publish()
                        }
                    }
            }
        }
    }

    // 图片选择对话框（多选）
    FileDialog {
        id: imageFileDialog
        title: "请选择图片"
        fileMode: FileDialog.OpenFiles
        nameFilters: ["图片文件 (*.png *.jpg *.jpeg *.bmp *.gif)"]
        onAccepted: {
            // Qt 6.8 FileDialog: 兼容 selectedFiles / currentFiles / files
            var files = imageFileDialog.selectedFiles || imageFileDialog.currentFiles || imageFileDialog.files || []
            root.addImages(files)
        }
    }

    // ---- 信号连接 ----
    Connections {
        target: apiClient
        function onUploadImageFinished(response) {
            // 找到第一张 uploading 的图片更新状态
            for (var i = 0; i < root.pendingImages.length; ++i) {
                if (root.pendingImages[i].uploading) {
                    if (response.code === undefined || response.code < 400) {
                        // 成功：保存服务器返回的 path（{code, msg, data:{path, filename}}）
                        var idata = response.data || response
                        root.pendingImages[i].serverPath = idata.path || idata.url
                                                         || response.path || response.url || ""
                        root.pendingImages[i].uploading = false
                        root.pendingImages[i].error = false
                    } else {
                        root.pendingImages[i].uploading = false
                        root.pendingImages[i].error = true
                        root.showError("图片上传失败：" + (response.msg || "未知错误"))
                    }
                    root.pendingUploads--
                    root.pendingImages = root.pendingImages
                    thumbList.model = root.pendingImages
                    break
                }
            }
        }
        function onCreatePostFinished(response) {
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
                // 上传错误：标记当前 uploading 项
                for (var i = 0; i < root.pendingImages.length; ++i) {
                    if (root.pendingImages[i].uploading) {
                        root.pendingImages[i].uploading = false
                        root.pendingImages[i].error = true
                        root.pendingUploads--
                        root.pendingImages = root.pendingImages
                        thumbList.model = root.pendingImages
                        break
                    }
                }
            }
            root.showError(errorString)
        }
    }
}

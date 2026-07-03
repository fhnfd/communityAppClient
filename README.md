# communityAppClient

社区应用客户端 —— 基于 Qt 6.8 Quick + FFmpeg 的桌面社区客户端，
集成本地视频播放管线（移植自 `videoPlayer` 项目，支持硬解/seek/倍速/缩略图预览）。

## 项目简介

`communityAppClient` 是社区软件的客户端应用，特性：

- **登录态管理**：基于 `AuthManager` 单例 + `QSettings` 持久化，重启保留登录态
- **HTTP 客户端**：`ApiClient` 单例封装全部 40+ 后端端点，自动附加 `Authorization: Bearer <token>`
- **本地视频播放**：移植自 `videoPlayer` 的完整 FFmpeg 解码管线，支持
  - 硬件解码（D3D11VA / DXVA2），失败自动回退软解
  - 播放/暂停/seek/倍速（0.5×~2×）/音量/静音
  - 进度条拖动时显示缩略图预览（`ThumbnailImageProvider`）
  - 全屏播放 + Esc 退出
  - FFmpeg 日志经 `av_log_set_callback` 重定向到 Qt 日志
- **流式播放**：直接对 `http://localhost:8080/uploads/videos/<uuid>.mp4` 流式播放，
  无需下载临时文件
- **双 QML 模块**：业务 QML（`communityAppClient` URI，31 个 QML 类型）
  + 视频组件 QML（`videoPlayer` URI，7 个组件，由独立 STATIC 库 `videoPlayerQml` 承载）
- **响应式 UI**：800×600 → 1920×1080 自适应；深色主题统一

## 技术栈

| 层次 | 技术 |
| --- | --- |
| 构建 | CMake ≥ 3.16 + Qt 6.8.3 + MinGW 13.1.0 (mingw1310_64) |
| 语言 | C++17 |
| UI 框架 | Qt Quick + Quick Controls2（Basic 风格）+ Quick Layouts + Quick Dialogs2 |
| 网络 | Qt Network（`QNetworkAccessManager` / `QHttpMultiPart`） |
| 视频 | FFmpeg 7.x（avformat / avcodec / swscale / avutil），自实现解码渲染管线 |
| 音频 | Qt Multimedia（`QAudioSink` + `QAudioFormat`） |
| 状态持久化 | QSettings（org=`CommunityAppClient`, app=`communityAppClient`） |

## 目录结构

```
communityAppClient/
├── CMakeLists.txt              双 QML 模块构建脚本
├── README.md                   本文件
├── main.cpp                    入口：注册 C++ 类型 → 加载 QML 模块
├── src/
│   ├── config.h                客户端常量（API base URL / 组织名）
│   ├── core/
│   │   ├── apiclient.{h,cpp}   HTTP 单例，封装 40+ 端点
│   │   ├── authmanager.{h,cpp}  登录态单例 + QSettings 持久化
│   │   └── models/             5 个 QAbstractListModel（post/video/comment/message/favorite）
│   └── videoplayer/            FFmpeg 视频管线（移植自 videoPlayer）
│       ├── FFmpegDecoder.{h,cpp}        解码线程
│       ├── MediaPlayerCore.{h,cpp}     播放器核心（contextProperty 暴露给 QML）
│       ├── VideoRenderer.{h,cpp}        QML 渲染节点（qmlRegisterType）
│       ├── AudioOutput.{h,cpp}          音频输出
│       ├── ThumbnailGenerator.{h,cpp}   seek 缩略图预览生成
│       ├── ThumbnailImageProvider.{h,cpp}  QQuickImageProvider
│       ├── HWAccelHelper.{h,cpp}       硬件解码检测与回退
│       ├── FFmpegLog.{h,cpp}            av_log_set_callback 重定向
│       ├── FormatHelper.{h,cpp}         格式/编码工具
│       ├── FileScanner.{h,cpp}          本地文件扫描（保留未启用）
│       ├── Theme.{h,cpp}                videoPlayer 模块的 C++ Theme 单例
│       ├── PlaylistModel.{h,cpp}        播放列表
│       └── VideoInfo.h                  视频元数据
├── qml/
│   ├── Main.qml                入口：未登录显示 LoginPage，已登录显示 AppWindow
│   ├── AppWindow.qml           左侧 10 项导航 + 右侧 StackView + 顶部用户栏
│   ├── Theme.qml               业务层主题单例（深色）
│   ├── components/             13 个通用组件（AppButton/AppTextField/Card/PostCard/...）
│   ├── pages/                  11 个业务页面
│   │   ├── LoginPage.qml              登录/注册切换
│   │   ├── CommunityPostsPage.qml     社区帖子（ListView + 搜索 + 分页）
│   │   ├── CommunityVideosPage.qml    社区视频（GridView 280px cellWidth + 搜索）
│   │   ├── ProfilePage.qml            个人资料修改
│   │   ├── PublishPostPage.qml        发布帖子（FileDialog 选图，仅按钮触发）
│   │   ├── PublishVideoPage.qml       发布视频
│   │   ├── MyPostsPage.qml            我的帖子（搜索 + 删除）
│   │   ├── MyVideosPage.qml           我的视频
│   │   ├── MyFavPostsPage.qml         我收藏的帖子
│   │   ├── MyFavVideosPage.qml        我收藏的视频
│   │   └── MessagesPage.qml           消息中心（全部已读）
│   ├── views/                  3 个详情弹层
│   │   ├── PostDetailView.qml         帖子详情 + 评论 + 收藏 + 删除
│   │   ├── VideoDetailView.qml        视频详情 + VideoPlayerArea + 全屏
│   │   └── UserInfoView.qml           用户信息弹层
│   └── videoplayer/            7 个视频播放 QML 组件（import videoPlayer 1.0）
│       ├── VideoPlayerArea.qml        播放区域容器
│       ├── ControlBar.qml             底部控制条
│       ├── ProgressBar.qml            进度条（含缩略图预览）
│       ├── VolumeSlider.qml           音量滑块
│       ├── RateMenu.qml                倍速菜单
│       ├── QualityMenu.qml             画质菜单
│       └── EncodeMenu.qml              编码菜单
└── resources/icons/            26 个 SVG 图标
```

## 构建步骤

### 前置依赖

1. **Qt 6.8.3 MinGW 64-bit** 安装在 `D:/qt/6.8.3/mingw_64`
2. **MinGW 13.1.0** 工具链位于 `D:/qt/Tools/mingw1310_64`（**必须加入 PATH**，
   否则 AutoMoc 子进程找不到 `cc1plus.exe` 会静默失败）
3. **CMake ≥ 3.16**（`D:/qt/Tools/CMake_64/bin/cmake.exe`）
4. **FFmpeg 7.x GPL shared** 解压到 `D:/ffmpeg/ffmpeg-master-latest-win64-gpl-shared`

### CMake 构建命令

```bash
# 1. 把 MinGW 与 CMake 加入 PATH（PowerShell 示例，关键步骤）
$env:Path = "D:/qt/Tools/mingw1310_64/bin;D:/qt/Tools/CMake_64/bin;" + $env:Path

# 2. 配置（首次或 clean 后）
cmake -B build/Desktop_Qt_6_8_3_MinGW_64_bit_Debug -S . ^
      -G "MinGW Makefiles" ^
      -DCMAKE_PREFIX_PATH=D:/qt/6.8.3/mingw_64 ^
      -DCMAKE_C_COMPILER=D:/qt/Tools/mingw1310_64/bin/gcc.exe ^
      -DCMAKE_CXX_COMPILER=D:/qt/Tools/mingw1310_64/bin/g++.exe ^
      -DFFMPEG_ROOT=D:/ffmpeg/ffmpeg-master-latest-win64-gpl-shared

# 3. 编译
cmake --build build/Desktop_Qt_6_8_3_MinGW_64_bit_Debug

# 4. 产物：build/Desktop_Qt_6_8_3_MinGW_64_bit_Debug/appcommunityAppClient.exe（约 45MB）
```

> **重要**：MinGW 必须在 PATH 中。仅指定 `-DCMAKE_CXX_COMPILER` 不够，
> 因为 AutoMoc 会直接调 `g++.exe -dM -E -c CMakeCXXCompilerABI.cpp` 来生成 `moc_predefs.h`，
> 该子进程依赖 PATH 中的 `cc1plus.exe`，缺 PATH 会返回 exit 1 但无 stderr 输出，
> 导致 `videoPlayerQml_autogen` 失败。

> `FFMPEG_ROOT` 可通过 `-DFFMPEG_ROOT=<path>` 覆盖，便于跨机器移植。
> 构建时 `add_custom_command(POST_BUILD ... copy_if_different)` 会自动复制 7 个 FFmpeg DLL。

### FFmpeg 依赖说明

客户端 FFmpeg 用于视频解码播放，依赖全部 7 个库：

| 库 | 用途 |
| --- | --- |
| avformat | `avformat_open_input` 直接打开 HTTP URL（`http://localhost:8080/uploads/videos/<uuid>.mp4`） |
| avcodec | `avcodec_send_packet` / `avcodec_receive_frame` 解码 |
| swscale | `sws_scale` 转 RGB24 给 VideoRenderer 上屏 |
| avfilter | 滤镜（保留链接，运行时按需启用） |
| avdevice | 设备捕获（保留，未使用） |
| swresample | 音频重采样到 `QAudioFormat` |
| avutil | 通用工具 |

链接顺序：`avcodec avformat avfilter avdevice swscale swresample avutil`。
运行时 DLL：`avcodec-62.dll / avformat-62.dll / avutil-60.dll / swscale-9.dll /
swresample-6.dll / avfilter-11.dll / avdevice-62.dll`（构建时自动复制到 exe 同目录）。

## 运行说明

### 必须先启动服务器

客户端假设服务器运行在 `http://localhost:8080`。请先启动 `appcommunityAppServer.exe`
（参见服务器项目 README），再运行客户端：

```bash
./appcommunityAppClient.exe
```

### 默认配置（见 `src/config.h`）

| 项 | 默认值 |
| --- | --- |
| API Base URL | `http://localhost:8080` |
| 上传 Base URL | `http://localhost:8080/uploads` |
| 分页大小 | 20 |
| 组织名 | `CommunityAppClient` |
| 应用名 | `communityAppClient` |

### 登录

- 默认管理员：`admin` / `admin123`（role=admin）
- 普通用户：通过注册页面创建

### 视频播放管线说明（移植自 videoPlayer）

客户端的视频播放完全移植自 `D:/communityApp/videoPlayer` 项目，核心架构：

```
QML VideoPlayerArea
  └── VideoRenderer (qmlRegisterType<VideoRenderer>("videoPlayer", 1, 0, "VideoRenderer"))
        │  ← 通过 setSource 接收 FFmpeg 解码后的 QImage 帧
        ▼
MediaPlayerCore (contextProperty: playerCore)
  ├── FFmpegDecoder           后台解码线程
  │     ├── avformat_open_input(url)   直接接受 http:// URL，无需下载
  │     ├── avcodec_send_packet / receive_frame
  │     └── sws_scale → RGB24
  ├── AudioOutput             QAudioSink 推流
  ├── ThumbnailGenerator      QThreadPool 异步生成 strip 预览
  ├── HWAccelHelper           D3D11VA / DXVA2 检测，失败回退软解
  └── ThumbnailImageProvider  QQuickImageProvider，供 QML Image source: "image://thumbnail/..."
```

#### 流式播放

`VideoDetailView.qml` 直接调用 `playerCore.playFile(uploadsBaseUrl + "/" + videoPath)`，
URL 形如 `http://localhost:8080/uploads/videos/<uuid>.mp4`。FFmpeg 的 `avformat_open_input`
原生支持 HTTP 协议（第 3/4 参数为 `nullptr` 时启用默认 IO context），无需客户端额外配置。

#### 双 QML 模块方案

Qt 6.8 不允许在同一 target 上多次调用 `qt_add_qml_module`，因此客户端采用：

- **主模块 `communityAppClient`**：业务 QML（Main / AppWindow / Theme + 13 组件 + 11 页面 + 3 弹层）
- **静态库模块 `videoPlayer`**：7 个视频组件，由独立 STATIC 库 `videoPlayerQml` 承载，
  通过 `target_link_libraries(appcommunityAppClient PRIVATE videoPlayerQml)` 链入
- `import videoPlayer 1.0` 即可在业务 QML 中使用 `VideoPlayerArea` / `ControlBar` 等组件
- C++ 类型 `VideoRenderer` / `Theme` 在 `main.cpp` 通过 `qmlRegisterType` /
  `qmlRegisterSingletonInstance` 注册到 `videoPlayer` URI，与该 QML 模块合并

#### 硬件解码

`HWAccelHelper` 在 Windows 上优先尝试 `D3D11VA`，回退到 `DXVA2`，再回退到软解。
`MediaPlayerCore.hwDecodeAvailable` Q_PROPERTY 暴露硬解是否可用给 QML，
QML 据此决定是否禁用"硬件编码"菜单项。

#### FFmpeg 日志

`main.cpp` 调用 `FFmpegLog::installCallback()`，将 FFmpeg 内部日志通过
`av_log_set_callback` 重定向到 Qt 日志系统（当前以 `qInfo() << "[FFmpeg]"` 形式输出）。

## 文档与注释

- 关键类（`ApiClient` / `AuthManager` / `Database` / `HttpServer` / `VideoThumbnailer` /
  `AdminService`）均有 Doxygen 风格注释
- **`MediaPlayerCore.h` 暂缺类级 Doxygen 注释**（移植自 videoPlayer，原文件风格简省）；
  其属性与方法有内联注释，行为可通过 Q_PROPERTY 与信号推断。后续可在
  `class MediaPlayerCore` 上方补 `/** @brief 播放器核心，协调解码/渲染/音频/缩略图 */`
- `CMakeLists.txt` 关键配置处（FFMPEG_ROOT / Qt 模块 / 双 QML 模块方案 / DLL 复制）均有注释

## 已知限制

1. **`ThumbnailGenerator` 中 `QtConcurrent::run` nodiscard 警告**：移植代码保留原写法，
   编译产生 `[-Wunused-result]` 警告（非错误），不影响功能。修复方式为改用
   `QThreadPool::start(Callable)`（已在服务器端 `VideoThumbnailer` 中采用）。

## 近期修复项（已闭环）

- ✅ **客户端日志分类**：新增 `src/core/logging.h/.cpp` 定义 `Q_LOGGING_CATEGORY(communityClient, "community.client")` 与 `Q_LOGGING_CATEGORY(communityFfmpeg, "community.ffmpeg")`；`FFmpegLog.cpp` 改用 `qCInfo(communityFfmpeg)` 等替代 `qInfo()<< "[FFmpeg]"` 字符串前缀；`main.cpp` 调 `setFilterRules` 开启两个分类。
- ✅ **token 过期自动跳登录页**：`ApiClient` 新增 `handleAuthFailure(path)`，5 个 `sendXxx` helper 在成功分支（body `code==401`）与错误分支（HTTP 401）均触发；调用 `AuthManager::instance().logout()` 并 `emit authExpired()`。`login`/`register` 端点（path 后缀判断）与未登录请求（`m_token` 为空）双重排除，凭据错误 401 不会误触发登出。

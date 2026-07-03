pragma Singleton
import QtQuick

/**
 * @brief 社区客户端深色主题单例
 *
 * 提供颜色、字体、圆角、间距常量。QML 文件通过 Theme.xxx 引用。
 * 独立于视频播放器的 videoPlayer.Theme（C++ 单例），用于业务层 UI。
 */
QtObject {
    // ---- 颜色 ----
    readonly property color background: "#1E1E1E"
    readonly property color surface: "#2D2D2D"
    readonly property color surfaceHover: "#363636"
    readonly property color surfacePressed: "#3D3D3D"
    readonly property color primary: "#0078D4"
    readonly property color primaryHover: "#1A86D9"
    readonly property color primaryPressed: "#006ABC"
    readonly property color textPrimary: "#E7E7E7"
    readonly property color textSecondary: "#9CA3AF"
    readonly property color textDisabled: "#6B7280"
    readonly property color divider: "#3A3A3A"
    readonly property color success: "#10B981"
    readonly property color error: "#EF4444"
    readonly property color warning: "#F59E0B"
    readonly property color danger: "#EF4444"

    // ---- 字体 ----
    readonly property int fontSizeCaption: 11
    readonly property int fontSizeBody: 13
    readonly property int fontSizeSubtitle: 15
    readonly property int fontSizeTitle: 18
    readonly property int fontSizeHeader: 22
    readonly property string fontFamily: "Segoe UI"

    // ---- 圆角 ----
    readonly property int radiusSmall: 4
    readonly property int radiusButton: 6
    readonly property int radiusCard: 8
    readonly property int radiusPanel: 10

    // ---- 间距 ----
    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 12
    readonly property int spacingLg: 16
    readonly property int spacingXl: 24
    readonly property int spacingXxl: 32

    // ---- 尺寸 ----
    readonly property int sidebarWidth: 220
    readonly property int controlHeight: 36
    readonly property int controlHeightSm: 28
    readonly property int avatarSize: 36
    readonly property int thumbnailWidth: 120
    readonly property int thumbnailHeight: 90

    // ---- 动画 ----
    readonly property int durationFast: 150
    readonly property int durationNormal: 250

    /**
     * @brief 根据首字母生成头像背景色
     * @param ch 首字符
     * @return 头像背景色
     */
    function avatarColor(ch) {
        var colors = ["#0078D4", "#10B981", "#F59E0B", "#EF4444",
                      "#8B5CF6", "#EC4899", "#06B6D4", "#84CC16"];
        var code = ch ? ch.charCodeAt(0) : 0;
        return colors[code % colors.length];
    }

    /**
     * @brief 截断字符串到指定长度并加省略号
     */
    function truncate(str, maxLen) {
        if (!str) return "";
        if (str.length <= maxLen) return str;
        return str.substring(0, maxLen) + "...";
    }

    /**
     * @brief 格式化时间戳为可读时间字符串
     * @param isoStr ISO 格式时间字符串
     * @return "YYYY-MM-DD HH:mm"
     */
    function formatTime(isoStr) {
        if (!isoStr || isoStr === "") return "";
        var dt = new Date(isoStr);
        if (isNaN(dt.getTime())) return isoStr;
        var yyyy = dt.getFullYear();
        var MM = (dt.getMonth() + 1 < 10 ? "0" : "") + (dt.getMonth() + 1);
        var dd = (dt.getDate() < 10 ? "0" : "") + dt.getDate();
        var HH = (dt.getHours() < 10 ? "0" : "") + dt.getHours();
        var mm = (dt.getMinutes() < 10 ? "0" : "") + dt.getMinutes();
        return yyyy + "-" + MM + "-" + dd + " " + HH + ":" + mm;
    }
}

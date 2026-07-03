#include "FFmpegLog.h"
#include "core/logging.h"
extern "C" {
#include <libavutil/log.h>
}

void FFmpegLog::installCallback()
{
    av_log_set_callback(FFmpegLog::ffmpegLogCallback);
}

void FFmpegLog::log(const char* message, LogLevel level)
{
    switch (level) {
    case Debug:
        qCDebug(communityFfmpeg) << message;
        break;
    case Info:
        qCInfo(communityFfmpeg) << message;
        break;
    case Warning:
        qCWarning(communityFfmpeg) << message;
        break;
    case Error:
        qCCritical(communityFfmpeg) << message;
        break;
    }
}

void FFmpegLog::log(const QString& message, LogLevel level)
{
    log(message.toUtf8().constData(), level);
}

void FFmpegLog::ffmpegLogCallback(void* ptr, int level, const char* fmt, va_list vl)
{
    if (level > AV_LOG_INFO) {
        return; // 过滤掉太啰嗦的日志
    }

    char buffer[1024];
    vsnprintf(buffer, sizeof(buffer), fmt, vl);

    LogLevel mappedLevel;
    if (level <= AV_LOG_ERROR) {
        mappedLevel = Error;
    } else if (level <= AV_LOG_WARNING) {
        mappedLevel = Warning;
    } else if (level <= AV_LOG_INFO) {
        mappedLevel = Info;
    } else {
        mappedLevel = Debug;
    }

    log(buffer, mappedLevel);
}

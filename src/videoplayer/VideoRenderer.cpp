#include "VideoRenderer.h"
#include <QSGSimpleTextureNode>
#include <QSGTexture>
#include <QQuickWindow>
#include <QDebug>

VideoRenderer::VideoRenderer(QQuickItem* parent)
    : QQuickItem(parent)
{
    setFlag(ItemHasContents, true);
    setAcceptedMouseButtons(Qt::AllButtons);
    setAcceptHoverEvents(true);
}

VideoRenderer::~VideoRenderer()
{
    // 必须持锁：防止 render thread 的 updatePaintNode 仍在访问 m_texture
    // （Popup 关闭时 GUI 线程释放资源与 render thread 更新纹理竞争 → 0xC0000005）
    QMutexLocker locker(&m_mutex);
    delete m_texture;
    m_texture = nullptr;
}

QImage VideoRenderer::frame() const
{
    QMutexLocker locker(&m_mutex);
    return m_frame;
}

void VideoRenderer::setFrame(const QImage& frame)
{
    {
        QMutexLocker locker(&m_mutex);
        m_frame = frame;
    }
    emit frameChanged();
    update();
}

void VideoRenderer::releaseResources()
{
    // 必须持锁：与 ~VideoRenderer() 同理，防止 render thread 竞争
    QMutexLocker locker(&m_mutex);
    delete m_texture;
    m_texture = nullptr;
}

QSGNode* VideoRenderer::updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData*)
{
    QMutexLocker locker(&m_mutex);
    QRectF rect = boundingRect();

    if (m_frame.isNull()) {
        delete oldNode;
        return nullptr;
    }

    QSGSimpleTextureNode* node = static_cast<QSGSimpleTextureNode*>(oldNode);
    if (!node) {
        node = new QSGSimpleTextureNode();
        node->setOwnsTexture(false);
    }

    QQuickWindow* win = window();
    if (!win) {
        // 无窗口（item 正在销毁）：保留旧纹理指针，避免删除后 node 引用悬空纹理
        node->setRect(rect);
        return node;
    }

    // 仅在帧变化时重建纹理（win 有效时才删除旧纹理）
    delete m_texture;
    m_texture = nullptr;

    m_texture = win->createTextureFromImage(m_frame, QQuickWindow::TextureHasAlphaChannel);
    if (m_texture) {
        node->setTexture(m_texture);
    }
    node->setRect(rect);

    return node;
}
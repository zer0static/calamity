#pragma once

#include <qquickitem.h>

namespace calamity::shell::components {

class ButtonRow : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(qreal spacing READ spacing WRITE setSpacing NOTIFY spacingChanged)

public:
    explicit ButtonRow(QQuickItem* parent = nullptr);

    [[nodiscard]] qreal spacing() const;
    void setSpacing(qreal spacing);

signals:
    void spacingChanged();

protected:
    void itemChange(QQuickItem::ItemChange change, const QQuickItem::ItemChangeData& data) override;
    void updatePolish() override;

private slots:
    void invalidate();

private:
    void relayout();
    static qreal fillWeight(const QQuickItem* item);
    void connectOptionalSignal(const QQuickItem* child, const char* signature);
    static qreal getMorphExpansion(const QQuickItem* item);

    bool m_dirty;
    qreal m_spacing;
};

} // namespace calamity::shell::components

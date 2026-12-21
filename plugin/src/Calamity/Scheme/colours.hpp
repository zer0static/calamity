#pragma once

#include <qcolor.h>
#include <qfuture.h>
#include <qobject.h>
#include <qqmlintegration.h>
#include <qstring.h>
#include <qstringlist.h>
#include <qvector3d.h>

#include <caelestia/config/scheme.hpp>
#include <caelestia/scheme/scheme.hpp>
#include <caelestia/utils/filewatcher.hpp>

// X(colour name, transparency layer)
#define CALAMITY_PALETTE_COLOURS(X)                                                                                   \
    X(primaryPaletteKeyColour, 1)                                                                                      \
    X(secondaryPaletteKeyColour, 1)                                                                                    \
    X(tertiaryPaletteKeyColour, 1)                                                                                     \
    X(neutralPaletteKeyColour, 1)                                                                                      \
    X(neutralVariantPaletteKeyColour, 1)                                                                               \
    X(errorPaletteKeyColour, 1)                                                                                        \
    X(background, 0)                                                                                                   \
    X(onBackground, 1)                                                                                                 \
    X(surface, 0)                                                                                                      \
    X(surfaceDim, 0)                                                                                                   \
    X(surfaceBright, 0)                                                                                                \
    X(surfaceContainerLowest, 1)                                                                                       \
    X(surfaceContainerLow, 1)                                                                                          \
    X(surfaceContainer, 1)                                                                                             \
    X(surfaceContainerHigh, 1)                                                                                         \
    X(surfaceContainerHighest, 1)                                                                                      \
    X(onSurface, 1)                                                                                                    \
    X(onSurfaceVariant, 1)                                                                                             \
    X(outline, 1)                                                                                                      \
    X(outlineVariant, 1)                                                                                               \
    X(inverseSurface, 0)                                                                                               \
    X(inverseOnSurface, 1)                                                                                             \
    X(primary, 1)                                                                                                      \
    X(onPrimary, 1)                                                                                                    \
    X(primaryContainer, 1)                                                                                             \
    X(onPrimaryContainer, 1)                                                                                           \
    X(primaryFixed, 1)                                                                                                 \
    X(primaryFixedDim, 1)                                                                                              \
    X(onPrimaryFixed, 1)                                                                                               \
    X(onPrimaryFixedVariant, 1)                                                                                        \
    X(inversePrimary, 1)                                                                                               \
    X(secondary, 1)                                                                                                    \
    X(onSecondary, 1)                                                                                                  \
    X(secondaryContainer, 1)                                                                                           \
    X(onSecondaryContainer, 1)                                                                                         \
    X(secondaryFixed, 1)                                                                                               \
    X(secondaryFixedDim, 1)                                                                                            \
    X(onSecondaryFixed, 1)                                                                                             \
    X(onSecondaryFixedVariant, 1)                                                                                      \
    X(tertiary, 1)                                                                                                     \
    X(onTertiary, 1)                                                                                                   \
    X(tertiaryContainer, 1)                                                                                            \
    X(onTertiaryContainer, 1)                                                                                          \
    X(tertiaryFixed, 1)                                                                                                \
    X(tertiaryFixedDim, 1)                                                                                             \
    X(onTertiaryFixed, 1)                                                                                              \
    X(onTertiaryFixedVariant, 1)                                                                                       \
    X(error, 1)                                                                                                        \
    X(onError, 1)                                                                                                      \
    X(errorContainer, 1)                                                                                               \
    X(onErrorContainer, 1)                                                                                             \
    X(success, 1)                                                                                                      \
    X(onSuccess, 1)                                                                                                    \
    X(successContainer, 1)                                                                                             \
    X(onSuccessContainer, 1)                                                                                           \
    X(term0, 1)                                                                                                        \
    X(term1, 1)                                                                                                        \
    X(term2, 1)                                                                                                        \
    X(term3, 1)                                                                                                        \
    X(term4, 1)                                                                                                        \
    X(term5, 1)                                                                                                        \
    X(term6, 1)                                                                                                        \
    X(term7, 1)                                                                                                        \
    X(term8, 1)                                                                                                        \
    X(term9, 1)                                                                                                        \
    X(term10, 1)                                                                                                       \
    X(term11, 1)                                                                                                       \
    X(term12, 1)                                                                                                       \
    X(term13, 1)                                                                                                       \
    X(term14, 1)                                                                                                       \
    X(term15, 1)

namespace calamity::shell::scheme {

namespace lib = ::caelestia::scheme;
using ::caelestia::config::SmartSchemeOpts;

void connectResolveSchemeUpdates(const QObject* receiver, const std::function<void(bool)>& fn);
/// Fails for unknown schemes, or for a dynamic scheme when the current wallpaper has no colours.
QFuture<lib::SchemeData> resolveScheme(
    const QString& scheme, const QString& flavour, lib::Mode mode, SmartSchemeOpts smart);

class ColourPalette : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ColourPalette instances can only be retrieved from Colours")

#define PROP(name, layer) Q_PROPERTY(QColor name READ name NOTIFY changed)
    CALAMITY_PALETTE_COLOURS(PROP)
#undef PROP

public:
    explicit ColourPalette(QObject* parent = nullptr);

    [[nodiscard]] const lib::SchemeColours& colours() const;
    void setColours(const lib::SchemeColours& colours);

#define GETTER(name, layer) [[nodiscard]] QColor name() const;
    CALAMITY_PALETTE_COLOURS(GETTER)
#undef GETTER

signals:
    void changed();

private:
    lib::SchemeColours m_colours;
};

// NOTE(fork): the transparency the shell actually draws with, as opposed to what the config asks for. It is
// off while blur is unavailable (a battery profile or game mode turned it off), since panels left translucent
// over a sharp desktop let the widgets behind read straight through them as ghost text. In light mode the
// opacities are also taken most of the way to opaque: whatever is behind is usually darker than a light surface
// and shows through it as grey smudges, so what reads as glass on a dark surface reads as dirt on a light one
class ColourTransparency : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ColourTransparency instances can only be retrieved from Colours")

    Q_PROPERTY(bool enabled READ enabled NOTIFY enabledChanged)
    Q_PROPERTY(qreal base READ base NOTIFY baseChanged)
    Q_PROPERTY(qreal layers READ layers NOTIFY layersChanged)

public:
    explicit ColourTransparency(QObject* parent = nullptr);

    [[nodiscard]] bool enabled() const;
    [[nodiscard]] qreal base() const;
    [[nodiscard]] qreal layers() const;

    void set(bool enabled, qreal base, qreal layers);

signals:
    void enabledChanged();
    void baseChanged();
    void layersChanged();

private:
    bool m_enabled = false;
    qreal m_base = 1;
    qreal m_layers = 1;
};

struct SchemeHandle;
Q_MOC_INCLUDE("schemehandles.hpp")

class Colours : public QObject {
    Q_OBJECT
    QML_NAMED_ELEMENT(ColoursImpl)

    /// All scheme/colour properties are previews that are applied to only the shell until committed.
    /// When a scheme property is changed, it will not be committed until `commit()` is called.
    /// Properties can be reset via `reset()`.
    Q_PROPERTY(bool committed READ committed NOTIFY committedChanged)

    Q_PROPERTY(QString scheme READ scheme NOTIFY schemeChanged)
    Q_PROPERTY(QString flavour READ flavour NOTIFY schemeChanged)
    Q_PROPERTY(calamity::shell::scheme::Colours::Mode mode READ mode NOTIFY schemeChanged)

    Q_PROPERTY(QList<calamity::shell::scheme::SchemeHandle> schemes READ schemes NOTIFY schemesChanged)

    Q_PROPERTY(calamity::shell::scheme::ColourPalette* palette READ palette CONSTANT)
    Q_PROPERTY(calamity::shell::scheme::ColourPalette* tPalette READ tPalette CONSTANT)

    Q_PROPERTY(bool __layerNeedsUpdate READ layerNeedsUpdate NOTIFY layerNeedsUpdateChanged)

    // NOTE(fork): whether the current scheme is one of the dynamic (wallpaper derived) schemes, and their names
    Q_PROPERTY(bool dynamic READ dynamic NOTIFY schemeChanged)
    Q_PROPERTY(QStringList dynamicSchemes READ dynamicSchemes CONSTANT)

    // NOTE(fork): the effective transparency (see ColourTransparency). Blur availability is set from the shell
    // side, which knows about power saving and game mode
    Q_PROPERTY(calamity::shell::scheme::ColourTransparency* transparency READ transparency CONSTANT)
    Q_PROPERTY(bool blurAvailable READ blurAvailable WRITE setBlurAvailable NOTIFY blurAvailableChanged)

    // NOTE(fork): the current wallpaper's luminance, for desktop widgets that adapt to how bright it is
    Q_PROPERTY(qreal wallLuminance READ wallLuminance NOTIFY wallLuminanceChanged)

    // NOTE(fork): the playing album's colours, laid over the scheme's in the shell only. They are never
    // committed, so apps and the saved scheme keep the real scheme, and clearing them brings it back
    Q_PROPERTY(bool albumActive READ albumActive NOTIFY albumActiveChanged)

public:
    enum class Mode : quint8 {
        Light = static_cast<quint8>(lib::Mode::Light),
        Dark = static_cast<quint8>(lib::Mode::Dark),
    };
    Q_ENUM(Mode)

    explicit Colours(QObject* parent = nullptr);

    [[nodiscard]] bool committed() const;

    [[nodiscard]] QString scheme() const;
    [[nodiscard]] QString flavour() const;
    [[nodiscard]] Mode mode() const;

    [[nodiscard]] QList<SchemeHandle> schemes() const;

    [[nodiscard]] ColourPalette* palette() const;
    [[nodiscard]] ColourPalette* tPalette() const;

    [[nodiscard]] static bool layerNeedsUpdate();

    [[nodiscard]] bool dynamic() const;
    [[nodiscard]] static QStringList dynamicSchemes();

    [[nodiscard]] ColourTransparency* transparency() const;
    [[nodiscard]] bool blurAvailable() const;
    void setBlurAvailable(bool blurAvailable);

    [[nodiscard]] static qreal wallLuminance();

    [[nodiscard]] bool albumActive() const;
    /// Generates a scheme from the image at `path` and shows it in place of the current one until cleared.
    Q_INVOKABLE void loadAlbum(const QString& path);
    Q_INVOKABLE void clearAlbum();

    Q_INVOKABLE void commit();
    Q_INVOKABLE void reset();

    Q_INVOKABLE void setScheme(const QString& scheme, const QString& flavour, bool commit = true);
    Q_INVOKABLE void setFlavour(const QString& flavour, bool commit = true);
    Q_INVOKABLE void setMode(Mode mode, bool commit = true);

    // NOLINTNEXTLINE(readability-identifier-naming)
    [[nodiscard]] Q_INVOKABLE QColor _layer(const QColor& colour, int layer) const;
    [[nodiscard]] QColor layer(const QColor& colour, int layer = 1) const;

    [[nodiscard]] Q_INVOKABLE static QColor oklch(qreal l, qreal c, qreal h);
    [[nodiscard]] Q_INVOKABLE static QVector3D toOklch(const QColor& colour);
    [[nodiscard]] Q_INVOKABLE static qreal maxChroma(qreal l, qreal h);

signals:
    void committedChanged();
    void schemeChanged();
    void schemesChanged();

    void layerNeedsUpdateChanged();

    void blurAvailableChanged();
    void wallLuminanceChanged();
    void albumActiveChanged();

private:
    bool m_committed = true;

    ColourPalette* const m_palette;
    ColourPalette* const m_tPalette;

    lib::SchemeData m_state;
    QList<SchemeHandle> m_schemes;
    caelestia::utils::FileWatcher m_watcher;

    ColourTransparency* const m_transparency;
    bool m_blurAvailable = true;

    bool m_albumActive = false;
    QString m_albumPath;
    lib::SchemeColours m_albumColours;
    quint64 m_albumGeneration = 0;

    [[nodiscard]] bool light() const;
    [[nodiscard]] bool transparencyEnabled() const;
    [[nodiscard]] qreal transparencyBase() const;
    [[nodiscard]] qreal transparencyLayers() const;
    [[nodiscard]] qreal toLightOpacity(qreal alpha) const;

    void resolveAlbum();
    void syncPalette();

    [[nodiscard]] QColor alter(const QColor& colour, qreal alpha, int layer) const;

    void updateLayer();

    void loadState();
    void loadSchemes();
    void setState(const QString& scheme, const QString& flavour, lib::Mode mode, bool commit, SmartSchemeOpts smart);
    QFuture<void> applyState(
        const QString& scheme, const QString& flavour, lib::Mode mode, bool committed, SmartSchemeOpts smart);
    void applyState(const lib::SchemeData& data, bool committed = false);
    void syncTPalette();
};

} // namespace calamity::shell::scheme

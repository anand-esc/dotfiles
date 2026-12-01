import Quickshell
import QtQuick

// One small window per widget that's switched on.
Scope {
    Variants {
        model: WidgetState.enabled
        WidgetWindow {}
    }
}

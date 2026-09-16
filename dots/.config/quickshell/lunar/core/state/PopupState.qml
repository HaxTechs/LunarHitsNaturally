pragma Singleton
import QtQuick

QtObject {
    id: root

    property string activeShape: ""

    property real anchorX: 0

    property real activeExtraHeight: 0

    signal shapeRequested(string shape)

    function isOpen(shape) {
        return activeShape === shape
    }

    function request(shape) {
        if (activeShape === shape) {
            close()
        } else {
            shapeRequested(shape)
        }
    }

    function open(shape, x, extraHeight) {
        if (activeShape === shape) {
            close()
            return
        }
        anchorX = x || 0
        activeExtraHeight = extraHeight || 0
        activeShape = shape
    }

    function close() {
        activeShape = ""
        activeExtraHeight = 0
    }
}
